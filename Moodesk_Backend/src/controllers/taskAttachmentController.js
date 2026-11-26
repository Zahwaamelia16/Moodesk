
const { randomUUID } = require('crypto');
const pool = require('../config/database');

// 1. Upload beberapa lampiran untuk tugas
const uploadTaskAttachments = async (req, res) => {
  const taskId = req.params.id;
  const files = Array.isArray(req.files) ? req.files : [];

  if (files.length === 0) {
    return res.status(400).json({
      success: false,
      message: 'Pilih minimal satu file lampiran.',
    });
  }

  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Pastikan tugas benar-benar milik pengguna yang login
    const taskResult = await client.query(
      `SELECT task_id
       FROM tasks
       WHERE task_id = $1 AND user_id = $2
       FOR UPDATE`,
      [taskId, req.user.userId]
    );

    if (taskResult.rows.length === 0) {
      await client.query('ROLLBACK');

      return res.status(404).json({
        success: false,
        message: 'Tugas tidak ditemukan.',
      });
    }

    const attachments = [];

    for (const file of files) {
      const attachmentId = randomUUID();

      const fileName = file.originalname
        .split(/[\\/]/)
        .pop()
        .replace(/[\r\n\0]/g, '_');

      if (!fileName || fileName.length > 255) {
        throw new Error('Nama file tidak valid atau terlalu panjang.');
      }

      // Penanda lokasi penyimpanan di PostgreSQL
      const storagePath =
        `neon://task_attachment_contents/${attachmentId}`;

      // Simpan metadata lampiran
      const metadataResult = await client.query(
        `INSERT INTO task_attachments (
          attachment_id,
          task_id,
          file_name,
          file_url,
          storage_path,
          file_type,
          file_size
        )
        VALUES ($1, $2, $3, NULL, $4, $5, $6)
        RETURNING attachment_id, task_id, file_name,
                  file_type, file_size, created_at`,
        [
          attachmentId,
          taskId,
          fileName,
          storagePath,
          file.mimetype,
          file.size,
        ]
      );

      // Simpan isi file sebagai BYTEA
      await client.query(
        `INSERT INTO task_attachment_contents (
          attachment_id,
          file_data
        )
        VALUES ($1, $2)`,
        [attachmentId, file.buffer]
      );

      attachments.push(metadataResult.rows[0]);
    }

    await client.query('COMMIT');

    return res.status(201).json({
      success: true,
      message: 'Lampiran berhasil disimpan.',
      total: attachments.length,
      data: attachments,
    });
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});

    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID tugas tidak valid.',
      });
    }

    console.error('Upload attachment error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menyimpan lampiran.',
    });
  } finally {
    client.release();
  }
};

// 2. Mengambil daftar lampiran milik suatu tugas
const getTaskAttachments = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT
         a.attachment_id,
         a.task_id,
         a.file_name,
         a.file_type,
         a.file_size,
         a.created_at
       FROM task_attachments a
       JOIN tasks t ON t.task_id = a.task_id
       WHERE a.task_id = $1
         AND t.user_id = $2
       ORDER BY a.created_at DESC`,
      [req.params.id, req.user.userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Daftar lampiran berhasil ditemukan.',
      total: result.rows.length,
      data: result.rows,
    });
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID tugas tidak valid.',
      });
    }

    console.error('Get attachments error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil daftar lampiran.',
    });
  }
};

// 3. Mengunduh lampiran
const downloadTaskAttachment = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT
         a.file_name,
         a.file_type,
         a.file_size,
         c.file_data
       FROM task_attachments a
       JOIN tasks t ON t.task_id = a.task_id
       JOIN task_attachment_contents c
         ON c.attachment_id = a.attachment_id
       WHERE a.task_id = $1
         AND a.attachment_id = $2
         AND t.user_id = $3`,
      [
        req.params.id,
        req.params.attachmentId,
        req.user.userId,
      ]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Lampiran tidak ditemukan.',
      });
    }

    const attachment = result.rows[0];

    res.set({
      'Content-Type': attachment.file_type,
      'Content-Length': attachment.file_size.toString(),
      'Content-Disposition':
        `attachment; filename*=UTF-8''${encodeURIComponent(attachment.file_name)}`,
      'Cache-Control': 'private, no-store',
      'X-Content-Type-Options': 'nosniff',
    });

    return res.status(200).send(attachment.file_data);
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID lampiran atau tugas tidak valid.',
      });
    }

    console.error('Download attachment error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengunduh lampiran.',
    });
  }
};

// 4. Menghapus lampiran dari suatu tugas
const deleteTaskAttachment = async (req, res) => {
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Pastikan lampiran berasal dari tugas milik pengguna yang login.
    const attachmentResult = await client.query(
      `SELECT a.attachment_id
       FROM task_attachments a
       JOIN tasks t ON t.task_id = a.task_id
       WHERE a.task_id = $1
         AND a.attachment_id = $2
         AND t.user_id = $3
       FOR UPDATE OF a`,
      [
        req.params.id,
        req.params.attachmentId,
        req.user.userId,
      ]
    );

    if (attachmentResult.rows.length === 0) {
      await client.query('ROLLBACK');

      return res.status(404).json({
        success: false,
        message: 'Lampiran tidak ditemukan.',
      });
    }

    // Hapus isi file terlebih dahulu.
    await client.query(
      `DELETE FROM task_attachment_contents
       WHERE attachment_id = $1`,
      [req.params.attachmentId]
    );

    // Hapus metadata lampiran.
    await client.query(
      `DELETE FROM task_attachments
       WHERE task_id = $1 AND attachment_id = $2`,
      [req.params.id, req.params.attachmentId]
    );

    await client.query('COMMIT');

    return res.status(200).json({
      success: true,
      message: 'Lampiran berhasil dihapus.',
    });
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});

    if (error.code === '22P02') {
      return res.status(400).json({
        success: false,
        message: 'ID tugas atau lampiran tidak valid.',
      });
    }

    console.error('Delete attachment error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal menghapus lampiran.',
    });
  } finally {
    client.release();
  }
};

module.exports = {
  uploadTaskAttachments,
  getTaskAttachments,
  downloadTaskAttachment,
  deleteTaskAttachment,
};
