
const { getMessaging } = require('firebase-admin/messaging');

const sendPushNotification = async (token, title, body, data = {}) => {
  const message = {
    token,
    notification: {
      title,
      body,
    },
    data: Object.fromEntries(
      Object.entries(data).map(([key, value]) => [key, String(value)])
    ),
  };

  const response = await getMessaging().send(message);

  return response;
};

module.exports = {
  sendPushNotification,
};
