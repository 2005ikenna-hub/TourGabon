// Client TCP XMLForge (protocole décrit dans docs/XMLForge_Guide_Utilisateur.md, section 6).
// Trame : [type: 1 octet][longueur: uint32 big-endian][JSON UTF-8]
const net = require('net');

const MSG_AUTH = 1, MSG_QUERY = 2, MSG_RESPONSE = 3, MSG_ERROR = 4, MSG_PING = 5, MSG_PONG = 6, MSG_SELECT_DATABASE = 7;

const cfg = () => ({
  host: process.env.XMLFORGE_HOST || '127.0.0.1',
  port: Number(process.env.XMLFORGE_PORT || 3307),
  username: process.env.XMLFORGE_USER,
  password: process.env.XMLFORGE_PASSWORD,
  database: process.env.XMLFORGE_DATABASE || 'tourGabon_db',
});

class XmlForgeError extends Error {
  constructor(message, code) {
    super(message);
    this.name = 'XmlForgeError';
    this.errorCode = code;
  }
}

function frame(type, payload) {
  const body = Buffer.from(JSON.stringify(payload), 'utf8');
  const header = Buffer.alloc(5);
  header.writeUInt8(type, 0);
  header.writeUInt32BE(body.length, 1);
  return Buffer.concat([header, body]);
}

class XmlForgeClient {
  constructor() {
    this.socket = null;
    this.token = null;
    this.buffer = Buffer.alloc(0);
    this.waiting = null; // { resolve, reject }
    this.chain = Promise.resolve(); // les requêtes sont envoyées une par une
  }

  _onData(chunk) {
    this.buffer = Buffer.concat([this.buffer, chunk]);
    while (this.buffer.length >= 5) {
      const length = this.buffer.readUInt32BE(1);
      if (this.buffer.length < 5 + length) return;
      const type = this.buffer.readUInt8(0);
      const payload = JSON.parse(this.buffer.subarray(5, 5 + length).toString('utf8'));
      this.buffer = this.buffer.subarray(5 + length);
      if (type === MSG_PONG) continue;
      if (this.waiting) {
        const { resolve, reject } = this.waiting;
        this.waiting = null;
        if (type === MSG_ERROR) {
          reject(new XmlForgeError(payload.message || 'Erreur XMLForge', payload.error_code));
        } else {
          resolve(payload);
        }
      }
    }
  }

  _reset(error) {
    if (this.socket) this.socket.destroy();
    this.socket = null;
    this.token = null;
    this.buffer = Buffer.alloc(0);
    if (this.waiting) {
      this.waiting.reject(error || new XmlForgeError('Connexion XMLForge fermée', 'CONNECTION_CLOSED'));
      this.waiting = null;
    }
  }

  _send(type, payload, timeoutMs = 15000) {
    return new Promise((resolve, reject) => {
      if (!this.socket) return reject(new XmlForgeError('Pas de connexion XMLForge', 'CONNECTION_CLOSED'));
      const timer = setTimeout(() => {
        this.waiting = null;
        this._reset();
        reject(new XmlForgeError('Délai dépassé en attendant XMLForge', 'TIMEOUT'));
      }, timeoutMs);
      this.waiting = {
        resolve: (v) => { clearTimeout(timer); resolve(v); },
        reject: (e) => { clearTimeout(timer); reject(e); },
      };
      this.socket.write(frame(type, payload));
    });
  }

  async _connect() {
    const c = cfg();
    if (!c.username || !c.password) {
      throw new XmlForgeError('XMLFORGE_USER / XMLFORGE_PASSWORD manquants dans le fichier .env', 'AUTH_FAILED');
    }
    await new Promise((resolve, reject) => {
      const socket = net.createConnection({ host: c.host, port: c.port }, resolve);
      socket.once('error', (e) => {
        if (!this.socket) reject(new XmlForgeError(`Impossible de joindre XMLForge (${c.host}:${c.port}) : ${e.message}`, 'CONNECTION_FAILED'));
        else this._reset(e);
      });
      socket.on('close', () => this._reset());
      socket.on('data', (d) => this._onData(d));
      this.socket = socket;
    });

    const auth = await this._send(MSG_AUTH, { username: c.username, password: c.password });
    if (auth.status !== 0 || !auth.session_token) {
      this._reset();
      throw new XmlForgeError('Authentification XMLForge refusée', 'AUTH_FAILED');
    }
    this.token = auth.session_token;
    await this._selectionnerOuCreerBase(c.database);
  }

  async _selectionnerOuCreerBase(database) {
    const dbLower = database.toLowerCase();
    try {
      await this._send(MSG_SELECT_DATABASE, { session_token: this.token, database });
      return;
    } catch (_) {}

    try {
      await this._send(MSG_SELECT_DATABASE, { session_token: this.token, database: dbLower });
      return;
    } catch (_) {}

    try {
      await this._send(MSG_QUERY, { session_token: this.token, query: `CREATE DATABASE ${database}` });
      await this._send(MSG_SELECT_DATABASE, { session_token: this.token, database });
      await this._initialiserSchema();
    } catch (errInit) {
      console.error('Erreur lors de l’initialisation de la base XMLForge :', errInit.message);
    }
  }

  async _initialiserSchema() {
    const fs = require('fs');
    const path = require('path');
    const schemaPath = path.join(__dirname, '..', 'database', 'schema_et_donnees.sql');
    if (!fs.existsSync(schemaPath)) return;
    const sqlContent = fs.readFileSync(schemaPath, 'utf8');
    const statements = sqlContent
      .split(';')
      .map((s) => s.trim())
      .filter((s) => s.length > 0);
    for (const stmt of statements) {
      try {
        await this._send(MSG_QUERY, { session_token: this.token, query: stmt });
      } catch (e) {
        // Ignorer les erreurs mineures de doublon
      }
    }
  }

  async _run(sql) {
    if (!this.socket || !this.token) await this._connect();
    try {
      const res = await this._send(MSG_QUERY, { session_token: this.token, query: sql });
      return res.result !== undefined ? res.result : res;
    } catch (e) {
      if (e.message && (e.message.includes('Aucune base sélectionnée') || e.errorCode === 'DATABASE_NOT_SELECTED')) {
        const c = cfg();
        await this._selectionnerOuCreerBase(c.database);
        const retryRes = await this._send(MSG_QUERY, { session_token: this.token, query: sql });
        return retryRes.result !== undefined ? retryRes.result : retryRes;
      }
      throw e;
    }
  }

  /** Exécute une requête SQL (texte complet : XMLForge n'accepte pas les paramètres préparés). */
  query(sql) {
    const job = this.chain.then(async () => {
      try {
        return await this._run(sql);
      } catch (e) {
        // session expirée (30 min d'inactivité) ou connexion coupée : on se reconnecte une fois
        if (['CONNECTION_CLOSED', 'TIMEOUT'].includes(e.errorCode)) {
          this._reset();
          return await this._run(sql);
        }
        throw e;
      }
    });
    this.chain = job.catch(() => {});
    return job;
  }

  async rows(sql) {
    const r = await this.query(sql);
    return Array.isArray(r.rows) ? r.rows : [];
  }

  close() { this._reset(); }
}

// --- Échappement : XMLForge exige un SQL en texte brut, on protège donc chaque valeur ---
const str = (v) => (v === null || v === undefined ? 'NULL' : `'${String(v).replace(/'/g, "''")}'`);
const int = (v) => {
  const n = Number(v);
  if (!Number.isInteger(n)) throw new XmlForgeError(`Entier attendu, reçu : ${v}`, 'DATA_INVALID');
  return String(n);
};
const dec = (v) => {
  const n = Number(v);
  if (!Number.isFinite(n)) throw new XmlForgeError(`Nombre attendu, reçu : ${v}`, 'DATA_INVALID');
  return String(n);
};
const timestamp = (v) => {
  const s = String(v).trim().replace('T', ' ').replace(/\.\d+Z?$/, '').replace(/Z$/, '');
  if (!/^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$/.test(s)) throw new XmlForgeError(`Date invalide : ${v}`, 'DATA_INVALID');
  return `'${s.length === 10 ? s + ' 00:00:00' : s.length === 16 ? s + ':00' : s}'`;
};
const nowTs = () => `'${new Date().toISOString().replace('T', ' ').slice(0, 19)}'`;

module.exports = new XmlForgeClient();
module.exports.sql = { str, int, dec, timestamp, nowTs };
module.exports.XmlForgeError = XmlForgeError;
