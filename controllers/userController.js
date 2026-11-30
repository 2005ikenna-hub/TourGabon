const bcrypt = require('bcryptjs');
const db = require('../config/xmlforge');
const { str, int } = db.sql;

const TYPES_AUTORISES = ['Admin', 'Influenceur', 'Local', 'Étranger'];
const LANGUES = ['fr', 'en'];

const profil = (u) => ({
  id: u.id_utilisateur,
  nom: u.nom,
  email: u.email,
  type: u.type,
  langue_preference: u.langue_preference,
});

// Récupérer tous les utilisateurs (Réservé aux Administrateurs)
exports.getAllUsers = async (req, res) => {
  try {
    const rows = await db.rows(
      `SELECT id_utilisateur, nom, email, type, langue_preference FROM Utilisateurs ORDER BY id_utilisateur ASC LIMIT 1000`
    );
    res.status(200).json({ success: true, data: rows.map(profil) });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// Créer un utilisateur avec n'importe quel rôle (Réservé aux Administrateurs)
exports.createUser = async (req, res) => {
  try {
    const { nom, email, mots_de_passe, type, langue_preference } = req.body;
    if (!nom || !email || !mots_de_passe || !email.includes('@') || mots_de_passe.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Nom, e-mail valide et mot de passe (6 caractères min.) requis',
      });
    }
    const typeFinal = TYPES_AUTORISES.includes(type) ? type : 'Local';
    const langue = LANGUES.includes(langue_preference) ? langue_preference : 'fr';

    const existant = await db.rows(
      `SELECT id_utilisateur FROM Utilisateurs WHERE email = ${str(email.trim().toLowerCase())}`
    );
    if (existant.length > 0) {
      return res.status(409).json({ success: false, message: 'Cet e-mail est déjà utilisé' });
    }

    const hash = await bcrypt.hash(mots_de_passe, 10);
    const r = await db.query(
      `INSERT INTO Utilisateurs (nom, email, mots_de_passe, type, langue_preference) VALUES (${str(
        nom.trim()
      )}, ${str(email.trim().toLowerCase())}, ${str(hash)}, ${str(typeFinal)}, ${str(langue)})`
    );
    res.status(201).json({
      success: true,
      message: 'Utilisateur créé avec succès',
      id_utilisateur: r.row?.id_utilisateur,
    });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// Modifier le profil ou rôle d'un utilisateur (Réservé aux Administrateurs)
exports.updateUser = async (req, res) => {
  try {
    const userId = req.params.id;
    const { nom, type, langue_preference } = req.body;
    const updates = [];

    if (nom && String(nom).trim()) {
      updates.push(`nom = ${str(String(nom).trim())}`);
    }
    if (type && TYPES_AUTORISES.includes(type)) {
      updates.push(`type = ${str(type)}`);
    }
    if (langue_preference && LANGUES.includes(langue_preference)) {
      updates.push(`langue_preference = ${str(langue_preference)}`);
    }

    if (updates.length === 0) {
      return res.status(400).json({ success: false, message: 'Aucun champ valide à mettre à jour' });
    }

    await db.query(
      `UPDATE Utilisateurs SET ${updates.join(', ')} WHERE id_utilisateur = ${int(userId)}`
    );
    const rows = await db.rows(
      `SELECT * FROM Utilisateurs WHERE id_utilisateur = ${int(userId)} LIMIT 1`
    );
    if (!rows[0]) {
      return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
    }
    res.status(200).json({ success: true, message: 'Utilisateur mis à jour', user: profil(rows[0]) });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};

// Supprimer un utilisateur (Réservé aux Administrateurs)
exports.deleteUser = async (req, res) => {
  try {
    const userId = req.params.id;
    if (parseInt(userId, 10) === req.user.id) {
      return res.status(400).json({
        success: false,
        message: 'Vous ne pouvez pas supprimer votre propre compte administrateur',
      });
    }
    await db.query(`DELETE FROM Utilisateurs WHERE id_utilisateur = ${int(userId)}`);
    res.status(200).json({ success: true, message: 'Utilisateur supprimé' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
};
