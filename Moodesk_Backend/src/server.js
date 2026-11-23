
const express = require('express');
const cors = require('cors');
const path = require('path');

require('dotenv').config();
require('./config/firebase');

const app = express();
const PORT = process.env.PORT || 3000;
const pool = require('./config/database');
const authRoutes = require('./routes/authRoutes');
const taskRoutes = require('./routes/taskRoutes');
const checkInRoutes = require('./routes/checkInRoutes');
const settingsRoutes = require('./routes/settingsRoutes');
const deviceRoutes = require('./routes/deviceRoutes');
const notificationRoutes = require('./routes/notificationRoutes');

const {
  startReminderScheduler,
} = require('./services/reminderScheduler');

// Middleware
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));
app.use('/api/auth', authRoutes);
app.use('/api/tasks', taskRoutes);
app.use('/api/check-ins', checkInRoutes);
app.use('/api/settings', settingsRoutes);
app.use('/api/devices', deviceRoutes);
app.use('/api/notifications', notificationRoutes);

// Route utama
app.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Moodesk Backend API is running!',
  });
});

app.get('/api/health/db', async (req, res) => {
  try {
    const result = await pool.query('SELECT NOW() AS current_time');

    res.status(200).json({
      success: true,
      message: 'Moodesk berhasil terhubung dengan PostgreSQL!',
      database: process.env.DB_NAME,
      time: result.rows[0].current_time,
    });
  } catch (error) {
    console.error('Database connection error:', error);

    res.status(500).json({
      success: false,
      message: 'Gagal menghubungkan ke database.',
    });
  }
});

// Menjalankan server
app.listen(PORT, () => {
  console.log(`Moodesk Backend berjalan di http://localhost:${PORT}`);

  startReminderScheduler();
});
