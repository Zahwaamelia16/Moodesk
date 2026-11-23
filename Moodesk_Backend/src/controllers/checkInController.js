const pool = require('../config/database');

const validMoods = ['Semangat', 'Biasa Aja', 'Kesal'];
const validEnergyLevels = ['Rendah', 'Sedang', 'Tinggi'];

const timezone = 'Asia/Jakarta';

// =========================================
// CREATE OR UPDATE CHECK-IN
// =========================================

const createCheckIn = async (req, res) => {
  const { mood, energy_level } = req.body;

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

  let client;
  let transactionStarted = false;

  try {
    client = await pool.connect();

    await client.query('BEGIN');
    transactionStarted = true;

    // Mencegah dua permintaan check-in bersamaan
    // dari pengguna yang sama membuat data ganda.
    await client.query(
      `SELECT pg_advisory_xact_lock(
        hashtextextended($1::text, 0)
      )`,
      [req.user.userId]
    );

    // Periksa apakah pengguna sudah check-in hari ini.
    const existing = await client.query(
      `SELECT checkin_id
       FROM mood_check_ins
       WHERE user_id = $1
         AND (
           checkin_at AT TIME ZONE 'Asia/Jakarta'
         )::date = (
           NOW() AT TIME ZONE 'Asia/Jakarta'
         )::date
       ORDER BY checkin_at DESC
       LIMIT 1
       FOR UPDATE`,
      [req.user.userId]
    );

    let result;
    let isUpdated = existing.rows.length > 0;

    if (isUpdated) {
      // Jika sudah ada, perbarui check-in terakhir hari ini.
      result = await client.query(
        `UPDATE mood_check_ins
         SET
           mood = $2,
           energy_level = $3,
           checkin_at = NOW()
         WHERE checkin_id = $1
         RETURNING *`,
        [
          existing.rows[0].checkin_id,
          mood,
          energy_level,
        ]
      );
    } else {
      // Jika belum ada, buat check-in baru.
      result = await client.query(
        `INSERT INTO mood_check_ins (
          user_id,
          mood,
          energy_level
        )
        VALUES ($1, $2, $3)
        RETURNING *`,
        [
          req.user.userId,
          mood,
          energy_level,
        ]
      );
    }

    await client.query('COMMIT');
    transactionStarted = false;

    return res.status(isUpdated ? 200 : 201).json({
      success: true,
      message: isUpdated
        ? 'Check-in hari ini berhasil diperbarui.'
        : 'Mood check-in berhasil disimpan.',
      data: result.rows[0],
    });
  } catch (error) {
    if (client && transactionStarted) {
      await client.query('ROLLBACK').catch(() => {});
    }

    console.error('Create check-in error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menyimpan mood check-in.',
    });
  } finally {
    if (client) {
      client.release();
    }
  }
};

// =========================================
// GET CHECK-IN HISTORY
// =========================================

const getCheckIns = async (req, res) => {
  try {
    // Tampilkan satu check-in terbaru untuk setiap tanggal.
    const result = await pool.query(
      `SELECT DISTINCT ON (
         (checkin_at AT TIME ZONE 'Asia/Jakarta')::date
       ) *
       FROM mood_check_ins
       WHERE user_id = $1
       ORDER BY
         (checkin_at AT TIME ZONE 'Asia/Jakarta')::date DESC,
         checkin_at DESC`,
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