
const multer = require('multer');
const path = require('path');

const allowedMimeTypes = [
  'application/pdf',
  'image/png',
  'image/jpeg',
];

const storage = multer.memoryStorage();

const fileFilter = (req, file, callback) => {
  const extension = path.extname(file.originalname).toLowerCase();

  const allowedExtensions = ['.pdf', '.png', '.jpg', '.jpeg'];

  if (
    allowedMimeTypes.includes(file.mimetype) &&
    allowedExtensions.includes(extension)
  ) {
    return callback(null, true);
  }

  callback(
    new Error('Format file tidak didukung. Gunakan PDF, PNG, JPG, atau JPEG.')
  );
};

const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: 10 * 1024 * 1024,
    files: 10,
  },
});

module.exports = upload;
