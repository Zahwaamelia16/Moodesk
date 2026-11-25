const express = require('express');
const router = express.Router();

const {
  getPriorities,
} = require('../controllers/priorityController');

const authMiddleware = require('../middleware/authMiddleware');

// Semua endpoint prioritas wajib login
router.use(authMiddleware);

// Mengambil rekomendasi prioritas pengguna
router.get('/', getPriorities);

module.exports = router;