
const nodemailer = require('nodemailer');

const transporter = nodemailer.createTransport({
  host: 'smtp.gmail.com',
  port: 587,
  secure: false,
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_APP_PASSWORD,
  },
});

// Tes koneksi SMTP Gmail
transporter.verify()
  .then(() => {
    console.log('Koneksi SMTP Gmail berhasil!');
  })
  .catch((error) => {
    console.error('Koneksi SMTP Gmail gagal:', error);
  });

const sendResetPasswordEmail = async (email, resetLink) => {
  await transporter.sendMail({
    from: `"Moodesk" <${process.env.EMAIL_USER}>`,
    to: email,
    subject: 'Reset Password Moodesk',
    html: `
      <div style="font-family: Arial, sans-serif; line-height: 1.6;">
        <h2>Reset Password Moodesk</h2>
        <p>Kami menerima permintaan untuk mengatur ulang password akun Moodesk kamu.</p>
        <p>Klik tombol di bawah ini untuk membuat password baru:</p>
        <a href="${resetLink}"
           style="display:inline-block; padding:12px 20px;
           background:#354A8C; color:white; text-decoration:none;
           border-radius:8px;">
          Reset Password
        </a>
        <p>Jika kamu tidak meminta reset password, abaikan email ini.</p>
        <p>Link ini hanya berlaku sementara.</p>
      </div>
    `,
  });
};

module.exports = { sendResetPasswordEmail };
