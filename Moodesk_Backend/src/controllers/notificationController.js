
const pool = require('../config/database');
const { sendPushNotification } = require('../services/notificationService');

const sendTestNotification = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT fcm_token
       FROM user_devices
       WHERE user_id = $1
       ORDER BY last_seen DESC
       LIMIT 1`,
      [req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Perangkat belum terdaftar untuk menerima notifikasi.',
      });
    }

    const token = result.rows[0].fcm_token;

    const messageId = await sendPushNotification(
      token,
      'Moodesk',
      'Yeay! Notifikasi percobaan Moodesk berhasil dikirim.',
      { type: 'test' }
    );

    return res.status(200).json({
      success: true,
      message: 'Notifikasi berhasil dikirim.',
      data: { messageId },
    });
  } catch (error) {
    console.error('Gagal mengirim notifikasi:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengirim notifikasi.',
    });
  }
};

module.exports = {
  sendTestNotification,
};
