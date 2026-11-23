
const cron = require('node-cron');
const pool = require('../config/database');
const {
  sendPushNotification,
} = require('./notificationService');

let isRunning = false;

const LOCK_ID = 87324561;

const invalidTokenCodes = [
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
];

const runReminderJob = async () => {
  if (isRunning) return;

  isRunning = true;

  let lockClient;
  let hasLock = false;

  try {
    lockClient = await pool.connect();

    const lockResult = await lockClient.query(
      'SELECT pg_try_advisory_lock($1::bigint) AS locked',
      [LOCK_ID]
    );

    hasLock = lockResult.rows[0].locked;

    if (!hasLock) return;

    // Mencari tugas yang sudah memasuki waktu pengingat.
    const dueTasks = await pool.query(
      `SELECT
          t.task_id,
          t.user_id,
          t.title,
          t.deadline,
          s.reminder_before_minutes,
          (
            t.deadline -
            make_interval(
              mins => COALESCE(s.reminder_before_minutes, 15)
            )
          ) AS reminder_at
       FROM tasks t
       JOIN user_settings s
         ON s.user_id = t.user_id
       WHERE s.reminder_enabled = TRUE
         AND t.deadline IS NOT NULL
         AND t.deadline > NOW()
         AND COALESCE(t.status, '') <> 'Selesai'
         AND (
           t.deadline -
           make_interval(
             mins => COALESCE(s.reminder_before_minutes, 30)
           )
         ) <= NOW()
       ORDER BY reminder_at ASC
       LIMIT 100`
    );

    for (const task of dueTasks.rows) {
      // Buat catatan reminder.
      // UNIQUE(task_id, reminder_at) mencegah pengiriman ganda.
      const logResult = await pool.query(
        `INSERT INTO task_reminder_logs (
           task_id,
           reminder_at
         )
         VALUES ($1, $2)
         ON CONFLICT (task_id, reminder_at)
         DO UPDATE SET
           created_at = NOW()
         WHERE task_reminder_logs.sent_at IS NULL
         RETURNING log_id`,
        [task.task_id, task.reminder_at]
      );

      if (logResult.rows.length === 0) continue;

      const logId = logResult.rows[0].log_id;

      // Ambil semua perangkat pengguna.
      const devices = await pool.query(
        `SELECT device_id, fcm_token
         FROM user_devices
         WHERE user_id = $1`,
        [task.user_id]
      );

      if (devices.rows.length === 0) {
        console.log(
          `Tidak ada perangkat untuk tugas ${task.task_id}.`
        );
        continue;
      }

      // Periksa ulang status dan deadline sebelum mengirim.
      const validTask = await pool.query(
        `SELECT t.task_id
         FROM tasks t
         JOIN user_settings s
           ON s.user_id = t.user_id
         WHERE t.task_id = $1
           AND t.user_id = $2
           AND t.deadline = $3
           AND t.deadline > NOW()
           AND COALESCE(t.status, '') <> 'Selesai'
           AND s.reminder_enabled = TRUE
           AND s.reminder_before_minutes = $4`,
        [
          task.task_id,
          task.user_id,
          task.deadline,
          task.reminder_before_minutes,
        ]
      );

      if (validTask.rows.length === 0) {
        continue;
      }

      const deadlineText = new Intl.DateTimeFormat('id-ID', {
        dateStyle: 'medium',
        timeStyle: 'short',
        timeZone: 'Asia/Jakarta',
      }).format(new Date(task.deadline));

      const title = 'Pengingat Deadline Moodesk';

      const body =
        `Tugas "${task.title}" akan segera deadline ` +
        `pada ${deadlineText}. Jangan lupa diselesaikan!`;

      let successCount = 0;

      for (const device of devices.rows) {
        try {
          await sendPushNotification(
            device.fcm_token,
            title,
            body,
            {
              type: 'deadline_reminder',
              task_id: task.task_id,
            }
          );

          successCount++;
        } catch (error) {
          console.error(
            'Gagal mengirim notifikasi:',
            error.message
          );

          if (invalidTokenCodes.includes(error.code)) {
            await pool.query(
              `DELETE FROM user_devices
               WHERE device_id = $1
                 AND fcm_token = $2`,
              [device.device_id, device.fcm_token]
            );
          }
        }
      }

      // Tandai event berhasil apabila setidaknya satu perangkat
      // berhasil menerima pesan dari Firebase.
      if (successCount > 0) {
        await pool.query(
          `UPDATE task_reminder_logs
           SET sent_at = NOW()
           WHERE log_id = $1`,
          [logId]
        );

        console.log(
          `Reminder ${task.task_id} berhasil dikirim ke ${successCount} perangkat.`
        );
      } else {
        console.log(
          `Reminder ${task.task_id} belum berhasil. Akan dicoba kembali.`
        );
      }
    }
  } catch (error) {
    console.error('Reminder scheduler error:', error);
  } finally {
    if (lockClient) {
      if (hasLock) {
        await lockClient.query(
          'SELECT pg_advisory_unlock($1::bigint)',
          [LOCK_ID]
        ).catch(() => {});
      }

      lockClient.release();
    }

    isRunning = false;
  }
};

const startReminderScheduler = () => {
  console.log('Reminder scheduler aktif.');

  runReminderJob();

  cron.schedule(
    '* * * * *',
    runReminderJob,
    {
      timezone: 'Asia/Jakarta',
    }
  );
};

module.exports = {
  startReminderScheduler,
  runReminderJob,
};
