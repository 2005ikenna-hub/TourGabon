const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const { requireAuth, requireType } = require('../middleware/auth');

router.get('/', requireAuth, requireType('Admin'), userController.getAllUsers);
router.post('/', requireAuth, requireType('Admin'), userController.createUser);
router.put('/:id', requireAuth, requireType('Admin'), userController.updateUser);
router.delete('/:id', requireAuth, requireType('Admin'), userController.deleteUser);

module.exports = router;
