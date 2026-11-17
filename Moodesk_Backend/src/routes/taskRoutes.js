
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

// Semua endpoint task wajib login
router.use(authMiddleware);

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
