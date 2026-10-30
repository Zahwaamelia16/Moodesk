import '../models/task.dart';

List<Task> createMockTasks() {
  final now = DateTime.now();
  return [
    Task(
      id: 'task-1',
      title: 'Revisi proposal skripsi',
      subject: 'Metodologi Penelitian',
      deadline: now.add(const Duration(hours: 8)),
      isImportant: true,
      complexity: 'Tinggi',
      energyNeeded: 'Tinggi',
      description: 'Memperbaiki latar belakang dan rumusan masalah.',
    ),
    Task(
      id: 'task-2',
      title: 'Kuis Struktur Data',
      subject: 'Struktur Data',
      deadline: now.add(const Duration(days: 1, hours: 2)),
      isImportant: true,
      complexity: 'Sedang',
      energyNeeded: 'Sedang',
      description: 'Mempelajari materi tree dan graph.',
    ),
    Task(
      id: 'task-3',
      title: 'Laporan praktikum basis data',
      subject: 'Basis Data',
      deadline: now.add(const Duration(days: 2)),
      isImportant: true,
      complexity: 'Tinggi',
      energyNeeded: 'Tinggi',
      description: 'Melengkapi query dan dokumentasi praktikum.',
    ),
    Task(
      id: 'task-4',
      title: 'Membuat materi presentasi',
      subject: 'Analisis Sistem',
      deadline: now.add(const Duration(days: 5)),
      isImportant: false,
      complexity: 'Sedang',
      energyNeeded: 'Sedang',
      description: 'Menyusun slide untuk presentasi kelompok.',
    ),
    Task(
      id: 'task-5',
      title: 'Membaca modul perkuliahan',
      subject: 'Manajemen Proyek TI',
      deadline: now.add(const Duration(days: 8)),
      isImportant: false,
      complexity: 'Rendah',
      energyNeeded: 'Rendah',
      description: 'Membaca materi sebelum pertemuan berikutnya.',
    ),
    Task(
      id: 'task-6',
      title: 'Mengumpulkan referensi presentasi',
      subject: 'Metodologi Riset',
      deadline: now.subtract(const Duration(days: 1)),
      isImportant: true,
      complexity: 'Rendah',
      energyNeeded: 'Rendah',
      isDone: true,
      description: 'Mengumpulkan beberapa sumber referensi.',
    ),
  ];
}
