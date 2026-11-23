
const express = require('express');
const router = express.Router();

const {
  register,
  login,
  getMe,
  updateProfile,
  changePassword,
  uploadProfilePhoto,
} = require('../controllers/authController');

const authMiddleware = require('../middleware/authMiddleware');
const profileUpload = require('../middleware/profileUpload');

router.post('/register', register);
router.post('/login', login);

router.get('/me', authMiddleware, getMe);
router.put('/profile', authMiddleware, updateProfile);
router.put(
  '/profile/photo',
  authMiddleware,
  (req, res, next) => {
    profileUpload.single('photo')(req, res, (error) => {
      if (error) {
        return res.status(400).json({
          success: false,
          message: error.code === 'LIMIT_FILE_SIZE'
            ? 'Ukuran foto maksimal 5 MB.'
            : error.message,
        });
      }

      next();
    });
  },
  uploadProfilePhoto
);

router.put('/change-password', authMiddleware, changePassword);

module.exports = router;
