import 'package:flutter_test/flutter_test.dart';
import 'package:moodesk/models/check_in.dart';
import 'package:moodesk/models/task.dart';
import 'package:moodesk/services/recommendation_service.dart';

void main() {
  group('RecommendationService', () {
    final service = RecommendationService();

    test('returns null when there are no unfinished tasks', () {
      final doneTask = Task(
        id: '1', title: 'Tugas selesai', subject: 'Test',
        deadline: DateTime.now().add(const Duration(days: 1)),
        isImportant: true, complexity: 'Sedang', energyNeeded: 'Sedang', isDone: true,
      );
      expect(service.recommend([doneTask], null), isNull);
    });

    test('recommends an important task with a close deadline first', () {
      final important = Task(
        id: '1', title: 'Tugas penting', subject: 'Test',
        deadline: DateTime.now().add(const Duration(hours: 8)),
        isImportant: true, complexity: 'Tinggi', energyNeeded: 'Tinggi',
      );
      final later = Task(
        id: '2', title: 'Tugas nanti', subject: 'Test',
        deadline: DateTime.now().add(const Duration(days: 8)),
        isImportant: false, complexity: 'Rendah', energyNeeded: 'Rendah',
      );
      final result = service.recommend([later, important], CheckIn(mood: 'Semangat', energy: 'Tinggi', createdAt: DateTime.now()));
      expect(result?.task.id, '1');
    });

    test('suggests lighter steps when energy is low', () {
      final task = Task(
        id: '1', title: 'Tugas', subject: 'Test',
        deadline: DateTime.now().add(const Duration(hours: 8)),
        isImportant: true, complexity: 'Tinggi', energyNeeded: 'Tinggi',
      );
      final result = service.recommend(
        [task],
        CheckIn(mood: 'Biasa aja', energy: 'Rendah', createdAt: DateTime.now()),
      );
      expect(result?.tip, contains('bagian paling sederhana'));
    });
  });
}
