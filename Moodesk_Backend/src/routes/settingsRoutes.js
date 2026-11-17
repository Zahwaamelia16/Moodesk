
const express = require('express');
const router = express.Router();

const {
  getSettings,
  updateSettings,
} = require('../controllers/settingsController');

const authMiddleware = require('../middleware/authMiddleware');

// Semua endpoint settings wajib login
router.use(authMiddleware);

router.get('/', getSettings);
router.put('/', updateSettings);

module.exports = router;
