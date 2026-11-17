
const admin = require('firebase-admin');
const {
  initializeApp,
  getApps,
  cert,
} = require('firebase-admin/app');

const serviceAccount = require('../../firebase-service-account.json');

if (getApps().length === 0) {
  initializeApp({
    credential: cert(serviceAccount),
  });
}

console.log('Firebase Admin SDK berhasil terhubung!');

module.exports = admin;
