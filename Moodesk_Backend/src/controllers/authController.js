
const pool = require('../config/database');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const fs = require('fs/promises');
const path = require('path');
const crypto = require('crypto');
const { sendResetPasswordEmail } = require('../services/email.service');

// Membuat token JWT
const generateToken = (user) => {
  return jwt.sign(
    {
      userId: user.user_id,
      email: user.email,
    },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '1d' }
  );
};

// REGISTER
const register = async (req, res) => {
  const { full_name, email, password } = req.body;

  try {
    if (!full_name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama lengkap, email, dan password wajib diisi.',
      });
    }

    if (password.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'Password minimal 8 karakter.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();

    const existingUser = await pool.query(
      'SELECT user_id FROM users WHERE email = $1',
      [normalizedEmail]
    );

    if (existingUser.rows.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Email sudah terdaftar.',
      });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const client = await pool.connect();

    try {
      await client.query('BEGIN');

      const result = await client.query(
        `INSERT INTO users (full_name, email, password_hash)
         VALUES ($1, $2, $3)
         RETURNING user_id, full_name, email, created_at`,
        [full_name.trim(), normalizedEmail, passwordHash]
      );

      const newUser = result.rows[0];

      await client.query(
        'INSERT INTO user_settings (user_id) VALUES ($1)',
        [newUser.user_id]
      );

      await client.query('COMMIT');

      const token = generateToken(newUser);

      return res.status(201).json({
        success: true,
        message: 'Registrasi berhasil.',
        data: {
          user: newUser,
          token,
        },
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    console.error('Register error:', error);

    if (error.code === '23505') {
      return res.status(409).json({
        success: false,
        message: 'Email sudah terdaftar.',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server.',
    });
  }
};

// LOGIN
const login = async (req, res) => {
  const { email, password } = req.body;

  try {
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan password wajib diisi.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();

    const result = await pool.query(
      `SELECT user_id, full_name, email, password_hash
       FROM users
       WHERE email = $1`,
      [normalizedEmail]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah.',
      });
    }

    const user = result.rows[0];

    const passwordMatch = await bcrypt.compare(
      password,
      user.password_hash
    );

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah.',
      });
    }

    const token = generateToken(user);

    return res.status(200).json({
      success: true,
      message: 'Login berhasil.',
      data: {
        user: {
          user_id: user.user_id,
          full_name: user.full_name,
          email: user.email,
        },
        token,
      },
    });
  } catch (error) {
    console.error('Login error:', error);

    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server.',
    });
  }
};

// GET PROFIL PENGGUNA
const getMe = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT user_id, full_name, email, avatar_url, created_at
       FROM users
       WHERE user_id = $1`,
      [req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Data pengguna berhasil ditemukan.',
      data: result.rows[0],
    });
  } catch (error) {
    console.error('Get profile error:', error);

    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server.',
    });
  }
};

// UPDATE PROFIL PENGGUNA
const updateProfile = async (req, res) => {
  const { full_name, email } = req.body;

  try {
    if (!full_name?.trim() || !email?.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Nama dan email wajib diisi.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

    if (!emailPattern.test(normalizedEmail)) {
      return res.status(400).json({
        success: false,
        message: 'Format email tidak valid.',
      });
    }

    const result = await pool.query(
      `UPDATE users
       SET full_name = $1, email = $2
       WHERE user_id = $3
       RETURNING user_id, full_name, email, avatar_url, created_at`,
      [full_name.trim(), normalizedEmail, req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan.',
      });
    }

    const user = result.rows[0];
    const token = generateToken(user);

    return res.status(200).json({
      success: true,
      message: 'Profil berhasil diperbarui.',
      data: {
        user,
        token,
      },
    });
  } catch (error) {
    console.error('Update profile error:', error);

    if (error.code === '23505') {
      return res.status(409).json({
        success: false,
        message: 'Email sudah digunakan akun lain.',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui profil.',
    });
  }
};

// GANTI PASSWORD PENGGUNA
const changePassword = async (req, res) => {
  const { current_password, new_password } = req.body;

  try {
    if (!current_password || !new_password) {
      return res.status(400).json({
        success: false,
        message: 'Password lama dan baru wajib diisi.',
      });
    }

    if (new_password.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'Password baru minimal 8 karakter.',
      });
    }

    const result = await pool.query(
      `SELECT password_hash
       FROM users
       WHERE user_id = $1`,
      [req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan.',
      });
    }

    const passwordMatch = await bcrypt.compare(
      current_password,
      result.rows[0].password_hash
    );

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message: 'Password lama tidak sesuai.',
      });
    }

    const passwordHash = await bcrypt.hash(new_password, 10);

    await pool.query(
      `UPDATE users
       SET password_hash = $1
       WHERE user_id = $2`,
      [passwordHash, req.user.userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Password berhasil diperbarui.',
    });
  } catch (error) {
    console.error('Change password error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui password.',
    });
  }
};

// UPLOAD FOTO PROFIL
// Menggunakan middleware profileUpload.js milik Moodesk
const uploadProfilePhoto = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Foto profil belum dipilih.',
      });
    }

    const extension = path.extname(
      req.file.originalname
    ).toLowerCase();

    const fileBuffer = await fs.readFile(req.file.path);

    const isPng = fileBuffer.subarray(0, 8).equals(
      Buffer.from([137, 80, 78, 71, 13, 10, 26, 10])
    );

    const isJpeg =
      fileBuffer[0] === 0xFF &&
      fileBuffer[1] === 0xD8 &&
      fileBuffer[2] === 0xFF;

    if (
      (extension === '.png' && !isPng) ||
      (
        (extension === '.jpg' || extension === '.jpeg') &&
        !isJpeg
      ) ||
      !['.jpg', '.jpeg', '.png'].includes(extension)
    ) {
      await fs.unlink(req.file.path);

      return res.status(400).json({
        success: false,
        message: 'File harus berupa gambar JPG atau PNG yang valid.',
      });
    }

    const avatarUrl =
      `/uploads/profiles/${path.basename(req.file.filename)}`;

    const result = await pool.query(
      `UPDATE users
       SET avatar_url = $1
       WHERE user_id = $2
       RETURNING user_id, full_name, email, avatar_url`,
      [avatarUrl, req.user.userId]
    );

    if (result.rows.length === 0) {
      await fs.unlink(req.file.path);

      return res.status(404).json({
        success: false,
        message: 'Pengguna tidak ditemukan.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Foto profil berhasil diperbarui.',
      data: {
        user: result.rows[0],
      },
    });
  } catch (error) {
    if (req.file?.path) {
      await fs.unlink(req.file.path).catch(() => {});
    }

    console.error('Upload profile photo error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengunggah foto profil.',
    });
  }
};

// FORGOT PASSWORD
const forgotPassword = async (req, res) => {
  const { email } = req.body;

  try {
    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email wajib diisi.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();

    const userResult = await pool.query(
      'SELECT user_id, email FROM users WHERE email = $1',
      [normalizedEmail]
    );

    if (userResult.rows.length === 0) {
      return res.status(200).json({
        success: true,
        message: 'Jika email terdaftar, link reset password akan dikirim.',
      });
    }

    const resetToken = crypto.randomBytes(32).toString('hex');

    const tokenHash = crypto
      .createHash('sha256')
      .update(resetToken)
      .digest('hex');

    const expiresAt = new Date(Date.now() + 30 * 60 * 1000);

    await pool.query(
      `DELETE FROM password_reset_tokens
       WHERE email = $1 AND used_at IS NULL`,
      [normalizedEmail]
    );

    await pool.query(
      `INSERT INTO password_reset_tokens
       (email, token_hash, expires_at)
       VALUES ($1, $2, $3)`,
      [normalizedEmail, tokenHash, expiresAt]
    );

    const frontendUrl = process.env.FRONTEND_URL;

    if (!frontendUrl) {
      await pool.query(
        'DELETE FROM password_reset_tokens WHERE token_hash = $1',
        [tokenHash]
      );

      throw new Error('FRONTEND_URL belum diatur di environment.');
    }

    const resetLink =
      `${frontendUrl}/reset-password?token=${resetToken}`;

    try {
      await sendResetPasswordEmail(normalizedEmail, resetLink);
    } catch (emailError) {
      console.error('Send reset email error:', emailError);

      await pool.query(
        'DELETE FROM password_reset_tokens WHERE token_hash = $1',
        [tokenHash]
      );

      return res.status(500).json({
        success: false,
        message: 'Email reset password gagal dikirim.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Jika email terdaftar, link reset password akan dikirim.',
    });
  } catch (error) {
    console.error('Forgot password error:', error);

    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server.',
    });
  }
};

// RESET PASSWORD DARI LINK EMAIL
const resetPassword = async (req, res) => {
  const { token, newPassword } = req.body;

  try {
    if (!token || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Token dan password baru wajib diisi.',
      });
    }

    if (newPassword.length < 8) {
      return res.status(400).json({
        success: false,
        message: 'Password minimal 8 karakter.',
      });
    }

    const tokenHash = crypto
      .createHash('sha256')
      .update(token)
      .digest('hex');

    const tokenResult = await pool.query(
      `SELECT id, email
       FROM password_reset_tokens
       WHERE token_hash = $1
         AND expires_at > NOW()
         AND used_at IS NULL`,
      [tokenHash]
    );

    if (tokenResult.rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Link reset password tidak valid atau sudah kedaluwarsa.',
      });
    }

    const resetData = tokenResult.rows[0];
    const passwordHash = await bcrypt.hash(newPassword, 10);
    const client = await pool.connect();

    try {
      await client.query('BEGIN');

      const lockedToken = await client.query(
        `SELECT id
         FROM password_reset_tokens
         WHERE id = $1
           AND expires_at > NOW()
           AND used_at IS NULL
         FOR UPDATE`,
        [resetData.id]
      );

      if (lockedToken.rows.length === 0) {
        await client.query('ROLLBACK');

        return res.status(400).json({
          success: false,
          message: 'Link reset password tidak valid atau sudah digunakan.',
        });
      }

      const updatedUser = await client.query(
        `UPDATE users
         SET password_hash = $1
         WHERE email = $2
         RETURNING user_id`,
        [passwordHash, resetData.email]
      );

      if (updatedUser.rows.length === 0) {
        await client.query('ROLLBACK');

        return res.status(404).json({
          success: false,
          message: 'Pengguna tidak ditemukan.',
        });
      }

      await client.query(
        `UPDATE password_reset_tokens
         SET used_at = NOW()
         WHERE id = $1`,
        [resetData.id]
      );

      await client.query(
        `DELETE FROM password_reset_tokens
         WHERE email = $1 AND id != $2`,
        [resetData.email, resetData.id]
      );

      await client.query('COMMIT');

      return res.status(200).json({
        success: true,
        message: 'Password berhasil diperbarui. Silakan login kembali.',
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    console.error('Reset password error:', error);

    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server.',
    });
  }
};

module.exports = {
  register,
  login,
  getMe,
  updateProfile,
  changePassword,
  uploadProfilePhoto,
  forgotPassword,
  resetPassword,
};
