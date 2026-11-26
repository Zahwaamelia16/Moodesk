
const express = require('express');
const router = express.Router();

const {
  createTask,
  getTasks,
  getTaskById,
  updateTask,
  deleteTask,
  completeTask,
} = require('../controllers/taskController');

const authMiddleware = require('../middleware/authMiddleware');
const upload = require('../middleware/uploadMiddleware');

const {
  uploadTaskAttachments,
  getTaskAttachments,
  downloadTaskAttachment,
  deleteTaskAttachment,
} = require('../controllers/taskAttachmentController');

// Semua endpoint task wajib login
router.use(authMiddleware);

// Middleware upload dan validasi file
const uploadAttachments = (req, res, next) => {
  upload.array('attachments', 10)(req, res, (error) => {
    if (error) {
      return res.status(400).json({
        success: false,
        message: error.message,
      });
    }

    next();
  });
};

// Endpoint lampiran tugas
router.post(
  '/:id/attachments',
  uploadAttachments,
  uploadTaskAttachments
);

router.get(
  '/:id/attachments',
  getTaskAttachments
);

router.get(
  '/:id/attachments/:attachmentId/download',
  downloadTaskAttachment
);

router.delete(
  '/:id/attachments/:attachmentId',
  deleteTaskAttachment
);

// Menambahkan dan mengambil daftar tugas
router.post('/', createTask);
router.get('/', getTasks);

// Mengambil, mengubah, dan menghapus tugas berdasarkan ID
router.get('/:id', getTaskById);
router.put('/:id', updateTask);
router.delete('/:id', deleteTask);

// Menyelesaikan tugas
router.patch('/:id/complete', completeTask);

module.exports = router;
