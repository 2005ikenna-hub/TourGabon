const db = require('../config/xmlforge');
const { int, str } = db.sql;

function positiveId(value) {
  return /^\d+$/.test(String(value)) && Number(value) > 0;
}

exports.getAvisBySite = async (req, res) => {
  if (!positiveId(req.params.id_site)) {
    return res.status(400).json({ success: false, message: 'Identifiant de site invalide' });
  }
  try {
    const rows = await db.rows(
      `SELECT * FROM Avis WHERE id_site = ${int(req.params.id_site)} ORDER BY id_avis DESC LIMIT 500`,
    );
    return res.status(200).json({ success: true, data: rows });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};

exports.getAvisByEvenement = async (req, res) => {
  if (!positiveId(req.params.id_evenement)) {
    return res.status(400).json({ success: false, message: 'Identifiant d’événement invalide' });
  }
  try {
    const rows = await db.rows(
      `SELECT * FROM Avis WHERE id_evenement = ${int(req.params.id_evenement)} ORDER BY id_avis DESC LIMIT 500`,
    );
    return res.status(200).json({ success: true, data: rows });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};

exports.ajouterAvis = async (req, res) => {
  const { id_site, id_evenement, note, commentaire = '' } = req.body;
  const hasSite = id_site !== undefined && id_site !== null;
  const hasEvent = id_evenement !== undefined && id_evenement !== null;
  const rating = Number(note);

  if (hasSite === hasEvent || !positiveId(hasSite ? id_site : id_evenement)) {
    return res.status(400).json({
      success: false,
      message: 'Un identifiant de site ou d’événement valide est requis',
    });
  }
  if (!Number.isInteger(rating) || rating < 1 || rating > 5) {
    return res.status(400).json({
      success: false,
      message: 'La note doit être comprise entre 1 et 5',
    });
  }
  if (typeof commentaire !== 'string') {
    return res.status(400).json({ success: false, message: 'Le commentaire doit être un texte' });
  }

  try {
    const values = hasSite
      ? `${int(id_site)}, NULL, ${int(req.user.id)}, ${int(rating)}, ${str(commentaire)}`
      : `NULL, ${int(id_evenement)}, ${int(req.user.id)}, ${int(rating)}, ${str(commentaire)}`;
    const result = await db.query(
      `INSERT INTO Avis (id_site, id_evenement, id_utilisateur, note, commentaire) VALUES (${values})`,
    );
    return res.status(201).json({
      success: true,
      data: result.row ?? result,
    });
  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};
