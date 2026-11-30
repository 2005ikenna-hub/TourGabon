const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { requireAuth } = require('../middleware/auth');

router.post('/register', authController.inscrireUtilisateur);
router.post('/login', authController.connecterUtilisateur);
router.get('/me', requireAuth, authController.obtenirProfil);
router.put('/me', requireAuth, authController.modifierProfil);

module.exports = router;