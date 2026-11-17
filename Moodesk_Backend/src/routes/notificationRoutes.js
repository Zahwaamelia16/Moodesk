
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middleware/authMiddleware');
const {
  sendTestNotification,
} = require('../controllers/notificationController');

router.use(authMiddleware);

router.post('/test', sendTestNotification);

module.exports = router;
