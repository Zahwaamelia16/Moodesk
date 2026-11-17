
const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,

  // SSL untuk koneksi PostgreSQL Neon
  ssl: {
    rejectUnauthorized: true,
  },
});

pool.on('connect', () => {
  console.log('PostgreSQL Neon berhasil terhubung!');
});

pool.on('error', (error) => {
  console.error('Unexpected PostgreSQL error:', error);
});

module.exports = pool;
