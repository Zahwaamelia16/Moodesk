
const pool = require('../config/database');

// 1. Mendaftarkan atau memperbarui FCM token perangkat
const registerDevice = async (req, res) => {
  const { fcm_token, platform } = req.body;

  try {
    if (!fcm_token || typeof fcm_token !== 'string' || !fcm_token.trim()) {
      return res.status(400).json({
        success: false,
        message: 'FCM token wajib diisi.',
      });
    }

    if (!['Android', 'iOS'].includes(platform)) {
      return res.status(400).json({
        success: false,
        message: 'Platform harus Android atau iOS.',
      });
    }

    const result = await pool.query(
      `INSERT INTO user_devices (
        user_id, fcm_token, platform, last_seen
      )
      VALUES ($1, $2, $3, NOW())
      ON CONFLICT (fcm_token)
      DO UPDATE SET
        user_id = EXCLUDED.user_id,
        platform = EXCLUDED.platform,
        last_seen = NOW(),
        updated_at = NOW()
      RETURNING device_id, user_id, platform, last_seen,
                created_at, updated_at`,
      [req.user.userId, fcm_token.trim(), platform]
    );

    return res.status(200).json({
      success: true,
      message: 'Perangkat berhasil didaftarkan.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Register device error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mendaftarkan perangkat.',
    });
  }
};

// 2. Melihat daftar perangkat pengguna
const getDevices = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT device_id, user_id, platform, last_seen,
              created_at, updated_at
       FROM user_devices
       WHERE user_id = $1
       ORDER BY last_seen DESC`,
      [req.user.userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Daftar perangkat berhasil ditemukan.',
      total: result.rowCount,
      data: result.rows,
    });
  } catch (error) {
    console.error('Get devices error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil daftar perangkat.',
    });
  }
};

// 3. Menghapus perangkat pengguna
const deleteDevice = async (req, res) => {
  try {
    const result = await pool.query(
      `DELETE FROM user_devices
       WHERE device_id = $1 AND user_id = $2
       RETURNING device_id`,
      [req.params.id, req.user.userId]
    );

    if (result.rowCount === 0) {
      return res.status(404).json({
        success: false,
        message: 'Perangkat tidak ditemukan.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Perangkat berhasil dihapus.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Delete device error:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal menghapus perangkat.',
    });
  }
};

module.exports = {
  registerDevice,
  getDevices,
  deleteDevice,
};
