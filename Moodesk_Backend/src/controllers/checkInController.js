
const pool = require('../config/database');

const validMoods = ['Semangat', 'Biasa Aja', 'Kesal'];
const validEnergyLevels = ['Rendah', 'Sedang', 'Tinggi'];

// 1. Menyimpan mood check-in
const createCheckIn = async (req, res) => {
  const { mood, energy_level } = req.body;

  try {
    // Validasi input
    if (!mood || !energy_level) {
      return res.status(400).json({
        success: false,
        message: 'Mood dan tingkat energi wajib diisi.',
      });
    }

    if (!validMoods.includes(mood)) {
      return res.status(400).json({
        success: false,
        message: 'Pilihan mood tidak valid.',
      });
    }

    if (!validEnergyLevels.includes(energy_level)) {
      return res.status(400).json({
        success: false,
        message: 'Tingkat energi tidak valid.',
      });
    }

    // Simpan check-in ke database
    const result = await pool.query(
      `INSERT INTO mood_check_ins (
        user_id, mood, energy_level
      )
      VALUES ($1, $2, $3)
      RETURNING *`,
      [req.user.userId, mood, energy_level]
    );

    return res.status(201).json({
      success: true,
      message: 'Mood check-in berhasil disimpan.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Create check-in error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menyimpan mood check-in.',
    });
  }
};

// 2. Mengambil riwayat mood check-in pengguna
const getCheckIns = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT *
       FROM mood_check_ins
       WHERE user_id = $1
       ORDER BY checkin_at DESC`,
      [req.user.userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Riwayat mood check-in berhasil ditemukan.',
      total: result.rows.length,
      data: result.rows,
    });
  } catch (error) {
    console.error('Get check-ins error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil riwayat mood check-in.',
    });
  }
};

module.exports = {
  createCheckIn,
  getCheckIns,
};
