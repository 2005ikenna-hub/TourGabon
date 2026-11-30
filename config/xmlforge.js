const net = require('node:net');

const HOST = process.env.XMLFORGE_HOST || '127.0.0.1';
const PORT = Number(process.env.XMLFORGE_PORT || 3307);
const USERNAME = process.env.XMLFORGE_USER || '';
const PASSWORD = process.env.XMLFORGE_PASSWORD || '';
const DATABASE =
  process.env.XMLFORGE_DATABASE_ID || process.env.XMLFORGE_DATABASE || '';
const MAX_FRAME_SIZE = 8 * 1024 * 1024;
const RESPONSE_TIMEOUT_MS = 15000;

function frame(type, payload) {
  const body = Buffer.from(JSON.stringify(payload), 'utf8');
  if (body.length > MAX_FRAME_SIZE) {
    throw new Error('Message XMLForge trop volumineux');
  }
  const header = Buffer.alloc(5);
  header.writeUInt8(type, 0);
  header.writeUInt32BE(body.length, 1);
  return Buffer.concat([header, body]);
}

function receiveOne(socket, timeoutMs = RESPONSE_TIMEOUT_MS) {
  return new Promise((resolve, reject) => {
    let buffer = Buffer.alloc(0);
    let settled = false;
    const timeout = setTimeout(
      () => finish(new Error('Délai dépassé lors de la réponse XMLForge')),
      timeoutMs,
    );

    function finish(error, message) {
      if (settled) return;
      settled = true;
      clearTimeout(timeout);
      socket.off('data', onData);
      socket.off('error', onError);
      socket.off('close', onClose);
      if (error) reject(error);
      else resolve(message);
    }

    function onError(error) {
      finish(error);
    }

    function onClose() {
      finish(new Error('Connexion XMLForge fermée'));
    }

    function onData(chunk) {
      buffer = Buffer.concat([buffer, chunk]);
      if (buffer.length >= 5) {
        const length = buffer.readUInt32BE(1);
        if (length > MAX_FRAME_SIZE) {
          finish(new Error('Réponse XMLForge trop volumineuse'));
          return;
        }
        if (buffer.length < 5 + length) return;

        try {
          const payload = JSON.parse(
            buffer.subarray(5, 5 + length).toString('utf8'),
          );
          finish(null, { type: buffer.readUInt8(0), payload });
        } catch (error) {
          finish(error);
        }
      }
    }

    socket.on('data', onData);
    socket.on('error', onError);
    socket.on('close', onClose);
  });
}

function connect() {
  const socket = net.createConnection({ host: HOST, port: PORT });
  return new Promise((resolve, reject) => {
    let settled = false;
    const timeout = setTimeout(
      () => finish(new Error('Connexion XMLForge en timeout')),
      RESPONSE_TIMEOUT_MS,
    );

    function finish(error) {
      if (settled) return;
      settled = true;
      clearTimeout(timeout);
      socket.off('connect', onConnect);
      socket.off('error', onError);
      if (error) {
        socket.destroy();
        reject(error);
      } else {
        resolve(socket);
      }
    }

    function onConnect() {
      finish();
    }

    function onError(error) {
      finish(error);
    }

    socket.once('connect', onConnect);
    socket.once('error', onError);
  });
}

async function exchange(socket, type, payload) {
  const response = receiveOne(socket);
  socket.write(frame(type, payload));
  return response;
}

function responseError(response, fallback) {
  const payload = response?.payload || {};
  return new Error(
    payload.message || payload.error || fallback,
  );
}

function escapeString(value) {
  if (value === null || value === undefined) return 'NULL';
  return `'${String(value).replaceAll("'", "''")}'`;
}

function integerLiteral(value) {
  const text = String(value).trim();
  if (!/^-?\d+$/.test(text)) {
    throw new TypeError('Une valeur entière valide est requise');
  }
  return text;
}

function decimalLiteral(value) {
  const text = String(value).trim();
  const number = Number(text);
  if (!text || !Number.isFinite(number)) {
    throw new TypeError('Une valeur numérique valide est requise');
  }
  return String(number);
}

async function query(sql) {
  if (!USERNAME || !PASSWORD) {
    throw new Error('Identifiants XMLFORGE_USER/XMLFORGE_PASSWORD non configurés');
  }
  if (!DATABASE) {
    throw new Error('Identifiant XMLFORGE_DATABASE_ID non configuré');
  }
  if (typeof sql !== 'string' || !sql.trim()) {
    throw new TypeError('Une requête SQL non vide est requise');
  }

  const socket = await connect();
  try {
    const auth = await exchange(socket, 1, {
      username: USERNAME,
      password: PASSWORD,
    });
    if (auth.type !== 3 || auth.payload.status !== 0) {
      throw responseError(auth, 'Authentification XMLForge refusée');
    }

    const token = auth.payload.session_token;
    if (!token) throw new Error('XMLForge n’a pas renvoyé de jeton de session');

    const database = await exchange(socket, 7, {
      session_token: token,
      database: DATABASE,
    });
    if (database.type !== 3 || database.payload.status !== 2) {
      throw responseError(
        database,
        `Impossible de sélectionner la base XMLForge ${DATABASE}`,
      );
    }

    const response = await exchange(socket, 2, {
      session_token: token,
      query: sql,
    });
    if (response.type !== 3 || response.payload.status !== 2) {
      throw responseError(response, 'Erreur XMLForge lors de la requête');
    }

    const closed = await exchange(
      socket,
      9,
      { session_token: token },
    );
    if (closed.type !== 3 || closed.payload.status !== 2) {
      throw responseError(closed, 'Fermeture de session XMLForge échouée');
    }

    return response.payload.result ?? response.payload;
  } finally {
    socket.destroy();
  }
}

async function rows(sql) {
  const result = await query(sql);
  if (Array.isArray(result)) return result;
  if (Array.isArray(result?.rows)) return result.rows;
  if (Array.isArray(result?.data)) return result.data;
  return [];
}

function isTcpReachable() {
  return new Promise((resolve) => {
    const socket = net.createConnection({ host: HOST, port: PORT });
    let settled = false;
    const timeout = setTimeout(() => finish(false), 2000);

    function finish(reachable) {
      if (settled) return;
      settled = true;
      clearTimeout(timeout);
      socket.off('connect', onConnect);
      socket.off('error', onError);
      socket.destroy();
      resolve(reachable);
    }

    function onConnect() {
      finish(true);
    }

    function onError() {
      finish(false);
    }

    socket.once('connect', onConnect);
    socket.once('error', onError);
  });
}

module.exports = {
  sql: {
    str: escapeString,
    dec: decimalLiteral,
    int: integerLiteral,
    timestamp: escapeString,
  },
  query,
  rows,
  isTcpReachable,
  close: async () => {},
};
