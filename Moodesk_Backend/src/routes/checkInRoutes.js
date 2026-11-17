
const express = require('express');
const router = express.Router();

const {
  createCheckIn,
  getCheckIns,
} = require('../controllers/checkInController');

const authMiddleware = require('../middleware/authMiddleware');

// Semua endpoint check-in wajib login
router.use(authMiddleware);

router.post('/', createCheckIn);
router.get('/', getCheckIns);

module.exports = router;
