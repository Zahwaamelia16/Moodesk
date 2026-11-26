
const pool = require('../config/database');

const validComplexity = ['Rendah', 'Sedang', 'Tinggi'];
const validEnergy = ['Rendah', 'Sedang', 'Tinggi'];

// 1. Menambahkan tugas
const createTask = async (req, res) => {
  const {
    title, subject, description, deadline,
    is_important, complexity, energy_needed,
  } = req.body;

  try {
    if (!title || !title.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Judul tugas wajib diisi.',
      });
    }

    if (complexity && !validComplexity.includes(complexity)) {
      return res.status(400).json({
        success: false,
        message: 'Tingkat kompleksitas tidak valid.',
      });
    }

    if (energy_needed && !validEnergy.includes(energy_needed)) {
      return res.status(400).json({
        success: false,
        message: 'Kebutuhan energi tidak valid.',
      });
    }

    if (is_important !== undefined && typeof is_important !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'Nilai is_important harus berupa true atau false.',
      });
    }

    const client = await pool.connect();

    try {
      await client.query('BEGIN');

      const result = await client.query(
        `INSERT INTO tasks (
          user_id, title, subject, description, deadline,
          is_important, complexity, energy_needed
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        RETURNING *`,
        [
          req.user.userId,
          title.trim(),
          subject || null,
          description || null,
          deadline || null,
          is_important ?? false,
          complexity || 'Sedang',
          energy_needed || 'Sedang',
        ]
      );

      const newTask = result.rows[0];

      await client.query(
        `INSERT INTO task_activities (
          task_id, activity_type, description
        )
        VALUES ($1, $2, $3)`,
        [newTask.task_id, 'Created', 'Tugas berhasil dibuat.']
      );

      await client.query('COMMIT');

      return res.status(201).json({
        success: true,
        message: 'Tugas berhasil ditambahkan.',
        data: newTask,
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    console.error('Create task error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan tugas.',
    });
  }
};

// 2. Mengambil semua tugas milik pengguna
const getTasks = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT *
       FROM tasks
       WHERE user_id = $1
       ORDER BY
         CASE WHEN status = 'Belum Selesai' THEN 0 ELSE 1 END,
         deadline ASC NULLS LAST,
         created_at DESC`,
      [req.user.userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Daftar tugas berhasil ditemukan.',
      total: result.rows.length,
      data: result.rows,
    });
  } catch (error) {
    console.error('Get tasks error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil daftar tugas.',
    });
  }
};

// 3. Mengambil detail tugas berdasarkan ID
const getTaskById = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT *
       FROM tasks
       WHERE task_id = $1 AND user_id = $2`,
      [req.params.id, req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Tugas tidak ditemukan.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Detail tugas berhasil ditemukan.',
      data: result.rows[0],
    });
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID tugas tidak valid.',
      });
    }

    console.error('Get task detail error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil detail tugas.',
    });
  }
};

// 4. Mengubah data tugas
const updateTask = async (req, res) => {
  const {
    title, subject, description, deadline,
    is_important, complexity, energy_needed,
  } = req.body;

  try {
    if (title !== undefined && (!title || !title.trim())) {
      return res.status(400).json({
        success: false,
        message: 'Judul tugas tidak boleh kosong.',
      });
    }

    if (complexity !== undefined && !validComplexity.includes(complexity)) {
      return res.status(400).json({
        success: false,
        message: 'Tingkat kompleksitas tidak valid.',
      });
    }

    if (energy_needed !== undefined && !validEnergy.includes(energy_needed)) {
      return res.status(400).json({
        success: false,
        message: 'Kebutuhan energi tidak valid.',
      });
    }

    if (is_important !== undefined && typeof is_important !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'Nilai is_important harus berupa true atau false.',
      });
    }

    const fields = [];
    const values = [];

    const addField = (column, value) => {
      values.push(value);
      fields.push(`${column} = $${values.length}`);
    };

    if (title !== undefined) addField('title', title.trim());
    if (subject !== undefined) addField('subject', subject);
    if (description !== undefined) addField('description', description);
    if (deadline !== undefined) addField('deadline', deadline);
    if (is_important !== undefined) addField('is_important', is_important);
    if (complexity !== undefined) addField('complexity', complexity);
    if (energy_needed !== undefined) addField('energy_needed', energy_needed);

    if (fields.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Tidak ada data tugas yang diubah.',
      });
    }

    const client = await pool.connect();

    try {
      await client.query('BEGIN');

      values.push(req.params.id, req.user.userId);

      const result = await client.query(
        `UPDATE tasks
         SET ${fields.join(', ')}, updated_at = NOW()
         WHERE task_id = $${values.length - 1}
           AND user_id = $${values.length}
         RETURNING *`,
        values
      );

      if (result.rows.length === 0) {
        await client.query('ROLLBACK');

        return res.status(404).json({
          success: false,
          message: 'Tugas tidak ditemukan.',
        });
      }

      await client.query(
        `INSERT INTO task_activities (
          task_id, activity_type, description
        )
        VALUES ($1, $2, $3)`,
        [req.params.id, 'Updated', 'Data tugas berhasil diperbarui.']
      );

      await client.query('COMMIT');

      return res.status(200).json({
        success: true,
        message: 'Tugas berhasil diperbarui.',
        data: result.rows[0],
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID atau format data tidak valid.',
      });
    }

    console.error('Update task error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui tugas.',
    });
  }
};

// 5. Menghapus tugas
const deleteTask = async (req, res) => {
  try {
    const result = await pool.query(
      `DELETE FROM tasks
       WHERE task_id = $1 AND user_id = $2
       RETURNING task_id`,
      [req.params.id, req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Tugas tidak ditemukan.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Tugas berhasil dihapus.',
    });
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID tugas tidak valid.',
      });
    }

    console.error('Delete task error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menghapus tugas.',
    });
  }
};

// 6. Mengubah status tugas (selesai / belum selesai)
const completeTask = async (req, res) => {
  const targetStatus = req.body?.status ?? 'Selesai';

  // Validasi status
  if (!['Selesai', 'Belum Selesai'].includes(targetStatus)) {
    return res.status(400).json({
      success: false,
      message: 'Status tugas tidak valid.',
    });
  }

  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    const existingTask = await client.query(
      `SELECT *
       FROM tasks
       WHERE task_id = $1 AND user_id = $2
       FOR UPDATE`,
      [req.params.id, req.user.userId]
    );

    if (existingTask.rows.length === 0) {
      await client.query('ROLLBACK');

      return res.status(404).json({
        success: false,
        message: 'Tugas tidak ditemukan.',
      });
    }

    // Jika status sudah sesuai, tidak perlu diperbarui
    if (existingTask.rows[0].status === targetStatus) {
      await client.query('COMMIT');

      return res.status(200).json({
        success: true,
        message: 'Status tugas tidak berubah.',
        data: existingTask.rows[0],
      });
    }

    // Perbarui status di database
    const shouldComplete = targetStatus === 'Selesai';

    const result = await client.query(
      `UPDATE tasks
      SET status = $3,
          completed_at = CASE
            WHEN $4::boolean THEN NOW()
            ELSE NULL
          END,
          updated_at = NOW()
      WHERE task_id = $1 AND user_id = $2
      RETURNING *`,
      [
        req.params.id,
        req.user.userId,
        targetStatus,
        shouldComplete,
      ]
    );

    const task = result.rows[0];

    // Catat aktivitas saat tugas diselesaikan
    if (targetStatus === 'Selesai') {
      await client.query(
        `INSERT INTO task_activities (
          task_id, activity_type, description
        )
        VALUES ($1, $2, $3)`,
        [task.task_id, 'Completed', 'Tugas ditandai selesai.']
      );
    }

    await client.query('COMMIT');

    return res.status(200).json({
      success: true,
      message: targetStatus === 'Selesai'
        ? 'Tugas berhasil diselesaikan.'
        : 'Tugas dikembalikan ke status belum selesai.',
      data: task,
    });
  } catch (error) {
    await client.query('ROLLBACK');

    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID tugas tidak valid.',
      });
    }

    console.error('Update task status error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengubah status tugas.',
    });
  } finally {
    client.release();
  }
};


module.exports = {
  createTask,
  getTasks,
  getTaskById,
  updateTask,
  deleteTask,
  completeTask,
};
