const db = require('../config/xmlforge');
const { str, int, nowTs } = db.sql;

const SELECT = `SELECT a.id_avis AS id_avis, a.note AS note, a.commentaire AS commentaire, a.date_publication AS date_publication, a.id_site AS id_site, a.id_evenement AS id_evenement, u.nom AS nom_utilisateur FROM Avis a INNER JOIN Utilisateurs u ON a.id_utilisateur = u.id_utilisateur`;

exports.getAvisBySite = async (req, res) => {
  try {
    const rows = await db.rows(`${SELECT} WHERE a.id_site = ${int(req.params.id_site)} ORDER BY a.date_publication DESC LIMIT 200`);
    res.status(200).json({ success: true, data: rows });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

exports.getAvisByEvenement = async (req, res) => {
  try {
    const rows = await db.rows(`${SELECT} WHERE a.id_evenement = ${int(req.params.id_evenement)} ORDER BY a.date_publication DESC LIMIT 200`);
    res.status(200).json({ success: true, data: rows });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// L'auteur est l'utilisateur identifié par le jeton (jamais une valeur envoyée par le client)
exports.ajouterAvis = async (req, res) => {
  try {
    const { id_site, id_evenement, note, commentaire } = req.body;
    const hasSite = id_site !== undefined && id_site !== null;
    const hasEvent = id_evenement !== undefined && id_evenement !== null;
    if (hasSite === hasEvent) {
      return res.status(400).json({ success: false, message: 'Un avis porte sur un site OU sur un événement' });
    }
    const n = Number(note);
    if (!Number.isInteger(n) || n < 1 || n > 5) {
      return res.status(400).json({ success: false, message: 'La note doit être un entier de 1 à 5' });
    }
    if (!commentaire || !String(commentaire).trim()) {
      return res.status(400).json({ success: false, message: 'Commentaire requis' });
    }
    const r = await db.query(
      `INSERT INTO Avis (note, commentaire, date_publication, id_utilisateur, id_site, id_evenement) VALUES (${n}, ${str(String(commentaire).trim())}, ${nowTs()}, ${int(req.user.id)}, ${hasSite ? int(id_site) : 'NULL'}, ${hasEvent ? int(id_evenement) : 'NULL'})`
    );
    res.status(201).json({ success: true, message: 'Avis ajouté avec succès', id_avis: r.row?.id_avis });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};
