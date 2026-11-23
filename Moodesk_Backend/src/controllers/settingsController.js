const pool = require('../config/database');

// =========================================
// GET SETTINGS
// =========================================

const getSettings = async (req, res) => {
  try {
    // Membuat pengaturan awal jika belum tersedia.
    await pool.query(
      `INSERT INTO user_settings (
        user_id,
        reminder_enabled,
        reminder_before_minutes,
        theme_mode
      )
      VALUES ($1, TRUE, 15, 'system')
      ON CONFLICT (user_id) DO NOTHING`,
      [req.user.userId]
    );

    // Memastikan semua pengaturan memiliki nilai.
    const result = await pool.query(
      `UPDATE user_settings
       SET
         reminder_enabled = COALESCE(reminder_enabled, TRUE),
         reminder_before_minutes = COALESCE(
           reminder_before_minutes, 15
         ),
         theme_mode = COALESCE(theme_mode, 'system')
       WHERE user_id = $1
       RETURNING *`,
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

// =========================================
// UPDATE SETTINGS
// =========================================

const updateSettings = async (req, res) => {
  const {
    reminder_enabled,
    reminder_before_minutes,
    theme_mode,
  } = req.body;

  try {
    // Memastikan setidaknya ada satu pengaturan yang dikirim.
    if (
      reminder_enabled === undefined &&
      reminder_before_minutes === undefined &&
      theme_mode === undefined
    ) {
      return res.status(400).json({
        success: false,
        message: 'Tidak ada pengaturan yang dikirim.',
      });
    }

    // Validasi pengingat aktif/nonaktif.
    if (
      reminder_enabled !== undefined &&
      typeof reminder_enabled !== 'boolean'
    ) {
      return res.status(400).json({
        success: false,
        message: 'reminder_enabled harus berupa true atau false.',
      });
    }

    // Validasi waktu pengingat.
    const allowedMinutes = [5, 10, 15, 30, 60, 1440];

    if (
      reminder_before_minutes !== undefined &&
      !allowedMinutes.includes(reminder_before_minutes)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Waktu pengingat tidak valid.',
      });
    }

    // Validasi mode tampilan.
    const allowedThemes = ['light', 'dark', 'system'];

    if (
      theme_mode !== undefined &&
      !allowedThemes.includes(theme_mode)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Mode tampilan harus light, dark, atau system.',
      });
    }

    // Pastikan pengaturan pengguna sudah tersedia.
    await pool.query(
      `INSERT INTO user_settings (
        user_id,
        reminder_enabled,
        reminder_before_minutes,
        theme_mode
      )
      VALUES ($1, TRUE, 15, 'system')
      ON CONFLICT (user_id) DO NOTHING`,
      [req.user.userId]
    );

    // Perbarui hanya pengaturan yang dikirim.
    const result = await pool.query(
      `UPDATE user_settings
       SET
         reminder_enabled = COALESCE(
           $2, reminder_enabled
         ),
         reminder_before_minutes = COALESCE(
           $3, reminder_before_minutes
         ),
         theme_mode = COALESCE(
           $4, theme_mode
         ),
         updated_at = NOW()
       WHERE user_id = $1
       RETURNING *`,
      [
        req.user.userId,
        reminder_enabled ?? null,
        reminder_before_minutes ?? null,
        theme_mode ?? null,
      ]
    );

    return res.status(200).json({
      success: true,
      message: 'Pengaturan berhasil diperbarui.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Update settings error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui pengaturan pengguna.',
    });
  }
};

module.exports = {
  getSettings,
  updateSettings,
};