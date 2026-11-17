
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middleware/authMiddleware');

const {
  registerDevice,
  getDevices,
  deleteDevice,
} = require('../controllers/deviceController');

router.use(authMiddleware);

router.post('/', registerDevice);
router.get('/', getDevices);
router.delete('/:id', deleteDevice);

module.exports = router;
