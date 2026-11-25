const pool = require('../config/database');

const URGENT_HOURS = 72;

const ENERGY_RANK = {
  Rendah: 1,
  Sedang: 2,
  Tinggi: 3,
};

// Menentukan kategori tugas berdasarkan kepentingan dan deadline
const categorizeTask = (task, now, checkIn) => {
  const deadline = new Date(task.deadline);
  const hoursLeft =
    (deadline.getTime() - now.getTime()) / (1000 * 60 * 60);

  const isOverdue = hoursLeft < 0;
  const isUrgent = hoursLeft <= URGENT_HOURS;

  let category;

  if (task.is_important && isUrgent) {
    category = 'doFirst';
  } else if (task.is_important && !isUrgent) {
    category = 'schedule';
  } else if (!task.is_important && isUrgent) {
    category = 'limit';
  } else {
    category = 'reduce';
  }

  // Membandingkan energi pengguna dengan energi yang dibutuhkan tugas
  const userEnergy = checkIn
    ? ENERGY_RANK[checkIn.energy_level]
    : null;

  const taskEnergy = ENERGY_RANK[task.energy_needed];

  const energyMatch =
    userEnergy == null || taskEnergy == null
      ? null
      : userEnergy >= taskEnergy;

  const categoryReasons = {
    doFirst: 'Tugas ini penting dan memiliki deadline dalam 72 jam atau kurang.',
    schedule: 'Tugas ini penting, tetapi deadline masih lebih dari 72 jam.',
    limit: 'Tugas ini kurang penting, tetapi deadline sudah dekat.',
    reduce: 'Tugas ini kurang penting dan deadline masih relatif jauh.',
  };

  let recommendationReason = categoryReasons[category];

  if (energyMatch === false) {
    recommendationReason +=
      ' Energi yang dibutuhkan lebih tinggi daripada energi kamu saat ini.';
  } else if (energyMatch === true) {
    recommendationReason +=
      ' Kebutuhan energi tugas sesuai dengan energi kamu saat ini.';
  }

  if (task.complexity === 'Tinggi') {
    recommendationReason +=
      ' Kompleksitas tugas tinggi, jadi pertimbangkan membaginya menjadi beberapa bagian.';
  }

  return {
    task_id: task.task_id,
    title: task.title,
    subject: task.subject,
    description: task.description,
    deadline: task.deadline,
    is_important: task.is_important,
    complexity: task.complexity,
    energy_needed: task.energy_needed,
    status: task.status,

    priority_category: category,
    is_urgent: isUrgent,
    is_overdue: isOverdue,
    hours_left: Math.ceil(hoursLeft),
    energy_match: energyMatch,
    recommendation_reason: recommendationReason,
  };
};

// Memberikan saran berdasarkan mood pengguna
const getMoodGuidance = (mood) => {
  const guidance = {
    Semangat:
      'Mood kamu sedang semangat. Manfaatkan momentum ini untuk mengerjakan tugas yang penting.',
    'Biasa Aja':
      'Mood kamu sedang biasa saja. Mulai dengan target kecil agar pengerjaan lebih terarah.',
    Kesal:
      'Mood kamu sedang kesal. Coba mulai dari satu langkah kecil dan ambil jeda bila diperlukan.',
  };

  return guidance[mood] ||
    'Mulai pengerjaan tugas secara bertahap sesuai kebutuhanmu.';
};

// Memberikan saran berdasarkan energi pengguna
const getEnergyGuidance = (energy) => {
  const guidance = {
    Rendah:
      'Energi kamu sedang rendah. Pertimbangkan tugas dengan kebutuhan energi rendah dan pecah tugas berat menjadi bagian kecil.',
    Sedang:
      'Energi kamu berada pada tingkat sedang. Kerjakan tugas secara bertahap dan sesuaikan dengan deadline.',
    Tinggi:
      'Energi kamu sedang tinggi. Kamu bisa memanfaatkan kondisi ini untuk mengerjakan tugas yang membutuhkan energi lebih besar.',
  };

  return guidance[energy] ||
    'Sesuaikan pilihan tugas dengan kondisi energi kamu.';
};

// GET PRIORITY RECOMMENDATIONS
const getPriorities = async (req, res) => {
  try {
    const userId = req.user.userId;

    // Mengambil check-in terbaru milik pengguna
    const checkInResult = await pool.query(
      `SELECT mood, energy_level, checkin_at
       FROM mood_check_ins
       WHERE user_id = $1
       ORDER BY checkin_at DESC
       LIMIT 1`,
      [userId]
    );

    const checkIn = checkInResult.rows[0] || null;

    // Mengambil tugas yang belum selesai milik pengguna
    const taskResult = await pool.query(
      `SELECT *
       FROM tasks
       WHERE user_id = $1
         AND status <> 'Selesai'
       ORDER BY deadline ASC`,
      [userId]
    );

    const now = new Date();

    // Mengolah setiap tugas
    const tasks = taskResult.rows.map((task) =>
      categorizeTask(task, now, checkIn)
    );

    // Membuat kelompok empat kategori
    const categories = {
      doFirst: [],
      schedule: [],
      limit: [],
      reduce: [],
    };

    for (const task of tasks) {
      categories[task.priority_category].push(task);
    }

    // Mengurutkan tugas berdasarkan deadline terdekat
    for (const category of Object.values(categories)) {
      category.sort((a, b) => a.hours_left - b.hours_left);
    }

    // Menghitung ringkasan tugas
    const overdueCount = tasks.filter(
      (task) => task.is_overdue
    ).length;

    const urgentCount = tasks.filter(
      (task) => task.is_urgent
    ).length;

    // Menentukan tugas yang direkomendasikan terlebih dahulu
    const recommendedTask =
      categories.doFirst[0] ||
      categories.schedule[0] ||
      categories.limit[0] ||
      categories.reduce[0] ||
      null;

    let recommendationMessage;

    if (!checkIn) {
      recommendationMessage =
        'Kamu belum melakukan check-in. Isi mood dan energi agar rekomendasi bisa lebih personal.';
    } else {
      recommendationMessage = [
        getMoodGuidance(checkIn.mood),
        getEnergyGuidance(checkIn.energy_level),
      ].join(' ');
    }

    if (recommendedTask) {
      recommendationMessage +=
        ` Mulailah dengan tugas "${recommendedTask.title}".`;
    } else {
      recommendationMessage +=
        ' Saat ini belum ada tugas yang perlu diprioritaskan.';
    }

    return res.status(200).json({
      success: true,
      message: 'Rekomendasi prioritas berhasil ditemukan.',
      data: {
        checkIn: checkIn
          ? {
              mood: checkIn.mood,
              energy_level: checkIn.energy_level,
              checkin_at: checkIn.checkin_at,
            }
          : null,

        summary: {
          total_tasks: tasks.length,
          overdue: overdueCount,
          urgent: urgentCount,
        },

        recommendation: {
          message: recommendationMessage,
          task: recommendedTask,
        },

        categories,
      },
    });
  } catch (error) {
    console.error('Get priorities error:', error);

    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil rekomendasi prioritas.',
    });
  }
};

module.exports = {
  getPriorities,
};