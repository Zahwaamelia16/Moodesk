enum PriorityCategory { doFirst, schedule, limit, reduce }

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.subject,
    required this.deadline,
    required this.isImportant,
    required this.complexity,
    required this.energyNeeded,
    this.description = '',
    this.isDone = false,
  });

  final String id;
  final String title;
  final String subject;
  final DateTime deadline;
  final bool isImportant;
  final String complexity;
  final String energyNeeded;
  final String description;
  final bool isDone;

  bool get isOverdue => !isDone && deadline.isBefore(DateTime.now());

  bool get isUrgent {
    final hoursLeft = deadline.difference(DateTime.now()).inHours;
    return hoursLeft <= 72;
  }

  PriorityCategory get priorityCategory {
    if (isImportant && isUrgent) return PriorityCategory.doFirst;
    if (isImportant && !isUrgent) return PriorityCategory.schedule;
    if (!isImportant && isUrgent) return PriorityCategory.limit;
    return PriorityCategory.reduce;
  }

  Task copyWith({
    String? id,
    String? title,
    String? subject,
    DateTime? deadline,
    bool? isImportant,
    String? complexity,
    String? energyNeeded,
    String? description,
    bool? isDone,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      deadline: deadline ?? this.deadline,
      isImportant: isImportant ?? this.isImportant,
      complexity: complexity ?? this.complexity,
      energyNeeded: energyNeeded ?? this.energyNeeded,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
    );
  }
}
