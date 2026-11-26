
const express = require('express');
const cors = require('cors');
const path = require('path');

require('dotenv').config();

// Firebase dapat dinonaktifkan sementara untuk pengujian lokal
const firebaseEnabled = process.env.ENABLE_FIREBASE !== 'false';

if (firebaseEnabled) {
  require('./config/firebase');
} else {
  console.log('Firebase dinonaktifkan untuk pengujian lokal.');
}

const app = express();
const PORT = process.env.PORT || 3000;
const pool = require('./config/database');
const authRoutes = require('./routes/authRoutes');
const taskRoutes = require('./routes/taskRoutes');
const checkInRoutes = require('./routes/checkInRoutes');
const settingsRoutes = require('./routes/settingsRoutes');
const deviceRoutes = require('./routes/deviceRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const priorityRoutes = require('./routes/priorityRoutes');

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
app.use('/api/priorities', priorityRoutes);


// Halaman penghubung reset password
app.get('/reset-password', (req, res) => {
  const token = req.query.token;

  if (!token || !/^[a-f0-9]{64}$/i.test(token)) {
    return res.status(400).send('Link reset password tidak valid.');
  }

  const appLink =
    `moodesk://reset-password?token=${encodeURIComponent(token)}`;

  res.send(`
    <!DOCTYPE html>
    <html lang="id">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Reset Password Moodesk</title>
        <style>
          body {
            font-family: Arial, sans-serif;
            background: #f5f6fb;
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            margin: 0;
            padding: 20px;
            box-sizing: border-box;
          }
          .card {
            background: white;
            padding: 32px 24px;
            border-radius: 20px;
            text-align: center;
            max-width: 380px;
            width: 100%;
          }
          h2 { color: #354A8C; }
          p { color: #666; line-height: 1.6; }
          a {
            display: block;
            background: #354A8C;
            color: white;
            padding: 15px;
            border-radius: 12px;
            text-decoration: none;
            font-weight: bold;
            margin-top: 24px;
          }
        </style>
      </head>
      <body>
        <div class="card">
          <h2>Reset Password Moodesk</h2>
          <p>Tekan tombol di bawah untuk membuka aplikasi Moodesk dan membuat kata sandi baru.</p>
          <a href="${appLink}">Buka Aplikasi Moodesk</a>
        </div>
      </body>
    </html>
  `);
});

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

  if (firebaseEnabled) {
    startReminderScheduler();
  } else {
    console.log('Reminder scheduler dinonaktifkan sementara.');
  }
});
