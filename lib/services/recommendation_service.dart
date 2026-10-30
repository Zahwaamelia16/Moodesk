import '../models/check_in.dart';
import '../models/task.dart';

class TaskRecommendation {
  const TaskRecommendation({required this.task, required this.reason, required this.tip});

  final Task task;
  final String reason;
  final String tip;
}

class RecommendationService {
  const RecommendationService();

  TaskRecommendation? recommend(List<Task> tasks, CheckIn? checkIn) {
    final unfinished = tasks.where((task) => !task.isDone).toList();
    if (unfinished.isEmpty) return null;

    unfinished.sort((a, b) {
      final categoryCompare = a.priorityCategory.index.compareTo(b.priorityCategory.index);
      if (categoryCompare != 0) return categoryCompare;
      return a.deadline.compareTo(b.deadline);
    });

    final selected = unfinished.first;
    final energy = checkIn?.energy ?? 'Sedang';
    final mood = checkIn?.mood ?? 'Biasa aja';

    String reason;
    if (selected.isOverdue) {
      reason = 'Tugas ini sudah melewati deadline dan perlu segera diperiksa.';
    } else if (selected.priorityCategory == PriorityCategory.doFirst) {
      reason = 'Tugas ini penting dan memiliki deadline yang dekat.';
    } else if (selected.priorityCategory == PriorityCategory.schedule) {
      reason = 'Tugas ini penting, jadi sebaiknya mulai dijadwalkan dari sekarang.';
    } else {
      reason = 'Tugas ini bisa menjadi pilihan untuk mengisi waktu luang.';
    }

    String tip;
    if (energy == 'Rendah' || mood == 'Kesal') {
      tip = 'Mulai dari bagian paling sederhana. Kerjakan sedikit demi sedikit dan beri jeda istirahat.';
    } else if (selected.complexity == 'Tinggi') {
      tip = 'Bagi tugas menjadi beberapa langkah kecil agar lebih mudah diselesaikan.';
    } else if (energy == 'Tinggi' && mood == 'Semangat') {
      tip = 'Manfaatkan energi positifmu untuk menyelesaikan bagian yang paling membutuhkan fokus.';
    } else {
      tip = 'Fokus pada satu bagian terlebih dahulu, lalu periksa kembali hasilnya.';
    }

    return TaskRecommendation(task: selected, reason: reason, tip: tip);
  }
}
