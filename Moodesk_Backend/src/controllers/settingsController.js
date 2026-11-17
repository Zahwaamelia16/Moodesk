
const pool = require('../config/database');

// 1. Mengambil pengaturan reminder pengguna
const getSettings = async (req, res) => {
  try {
    // Pastikan pengaturan pengguna tersedia
    await pool.query(
      `INSERT INTO user_settings (user_id)
       VALUES ($1)
       ON CONFLICT (user_id) DO NOTHING`,
      [req.user.userId]
    );

    const result = await pool.query(
      `SELECT *
       FROM user_settings
       WHERE user_id = $1`,
      [req.user.userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Pengaturan pengguna berhasil ditemukan.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Get settings error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil pengaturan pengguna.',
    });
  }
};

// 2. Mengubah pengaturan reminder pengguna
const updateSettings = async (req, res) => {
  const {
    reminder_enabled,
    reminder_before_minutes,
  } = req.body;

  try {
    // Validasi agar minimal ada satu pengaturan yang diubah
    if (
      reminder_enabled === undefined &&
      reminder_before_minutes === undefined
    ) {
      return res.status(400).json({
        success: false,
        message: 'Tidak ada pengaturan yang dikirim untuk diperbarui.',
      });
    }

    // Validasi reminder_enabled
    if (
      reminder_enabled !== undefined &&
      typeof reminder_enabled !== 'boolean'
    ) {
      return res.status(400).json({
        success: false,
        message: 'reminder_enabled harus berupa true atau false.',
      });
    }

    // Validasi reminder_before_minutes
    if (
      reminder_before_minutes !== undefined &&
      (
        !Number.isInteger(reminder_before_minutes) ||
        reminder_before_minutes < 0
      )
    ) {
      return res.status(400).json({
        success: false,
        message: 'Waktu pengingat harus berupa bilangan bulat minimal 0.',
      });
    }

    const result = await pool.query(
      `INSERT INTO user_settings (
        user_id,
        reminder_enabled,
        reminder_before_minutes
      )
      VALUES ($1, $2, $3)
      ON CONFLICT (user_id)
      DO UPDATE SET
        reminder_enabled = COALESCE(
          EXCLUDED.reminder_enabled,
          user_settings.reminder_enabled
        ),
        reminder_before_minutes = COALESCE(
          EXCLUDED.reminder_before_minutes,
          user_settings.reminder_before_minutes
        ),
        updated_at = NOW()
      RETURNING *`,
      [
        req.user.userId,
        reminder_enabled ?? null,
        reminder_before_minutes ?? null,
      ]
    );

    return res.status(200).json({
      success: true,
      message: 'Pengaturan reminder berhasil diperbarui.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Update settings error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui pengaturan reminder.',
    });
  }
};

module.exports = {
  getSettings,
  updateSettings,
};
