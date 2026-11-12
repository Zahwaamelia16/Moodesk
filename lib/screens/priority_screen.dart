import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

class PriorityScreen extends StatelessWidget {
  const PriorityScreen({super.key, required this.controller});

  final MoodeskController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final openTasks =
            controller.tasks.where((task) => !task.isDone).toList();

        final groups = <PriorityCategory, List<Task>>{
          for (final category in PriorityCategory.values)
            category: openTasks
                .where((task) => task.priorityCategory == category)
                .toList(),
        };

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              // PAGE HEADING
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prioritas',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontSize: 27),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Mana yang perlu kamu kerjakan lebih dulu?',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // INFORMATION CARD
              const SoftCard(
                padding: EdgeInsets.all(13),
                color: AppColors.blueSoft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Tugas dikelompokkan berdasarkan kepentingan '
                        'dan kedekatan deadline.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.ink,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // HORIZONTAL AXIS LABELS
              const Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        'MENDESAK',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppColors.muted,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'TIDAK MENDESAK',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppColors.muted,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // PRIORITY MATRIX
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      'PENTING',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      children: [
                        // TOP ROW
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _PriorityQuadrant(
                                category: PriorityCategory.doFirst,
                                tasks: groups[PriorityCategory.doFirst] ?? [],
                                onTap: () => _showPriorityDetails(
                                  context,
                                  PriorityCategory.doFirst,
                                  groups[PriorityCategory.doFirst] ?? [],
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _PriorityQuadrant(
                                category: PriorityCategory.schedule,
                                tasks: groups[PriorityCategory.schedule] ?? [],
                                onTap: () => _showPriorityDetails(
                                  context,
                                  PriorityCategory.schedule,
                                  groups[PriorityCategory.schedule] ?? [],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 9),

                        // BOTTOM ROW
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _PriorityQuadrant(
                                category: PriorityCategory.limit,
                                tasks: groups[PriorityCategory.limit] ?? [],
                                onTap: () => _showPriorityDetails(
                                  context,
                                  PriorityCategory.limit,
                                  groups[PriorityCategory.limit] ?? [],
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _PriorityQuadrant(
                                category: PriorityCategory.reduce,
                                tasks: groups[PriorityCategory.reduce] ?? [],
                                onTap: () => _showPriorityDetails(
                                  context,
                                  PriorityCategory.reduce,
                                  groups[PriorityCategory.reduce] ?? [],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // BOTTOM AXIS LABEL
              const Center(
                child: Text(
                  'KURANG PENTING',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // TIPS CARD
              const SoftCard(
                color: Color(0xFFFAFBFF),
                padding: EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tips kecil',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Fokus pada Do First, lalu jadwalkan tugas '
                            'penting berikutnya. Tugas yang kurang penting '
                            'bisa dibatasi atau ditinjau kembali.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 9),

              // DEMO NOTE
              const Center(
                child: Text(
                  'Aturan demo: deadline ≤ 3 hari dianggap mendesak.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================
// SHOW PRIORITY DETAIL BOTTOM SHEET
// ======================================================

void _showPriorityDetails(
  BuildContext context,
  PriorityCategory category,
  List<Task> tasks,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return FractionallySizedBox(
        heightFactor: 0.80,
        child: _PriorityDetailSheet(
          category: category,
          tasks: tasks,
        ),
      );
    },
  );
}

// ======================================================
// PRIORITY QUADRANT
// ======================================================

class _PriorityQuadrant extends StatelessWidget {
  const _PriorityQuadrant({
    required this.category,
    required this.tasks,
    required this.onTap,
  });

  final PriorityCategory category;
  final List<Task> tasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = priorityColor(category);
    final background = priorityBackground(category);
    final icon = _priorityIcon(category);
    final description = _priorityDescription(category);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 185),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ICON AND TASK COUNT
                Row(
                  children: [
                    Icon(icon, size: 18, color: color),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${tasks.length}',
                        style: TextStyle(
                          fontSize: 10,
                          color: color,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                // QUADRANT TITLE
                Text(
                  priorityLabel(category),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),

                const SizedBox(height: 3),

                // QUADRANT DESCRIPTION
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.muted,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 9),

                // TASK PREVIEW
                if (tasks.isEmpty)
                  const Text(
                    'Belum ada tugas',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.muted,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else
                  ...tasks.take(2).map(
                        (task) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            task.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),

                // REMAINING TASK COUNT
                if (tasks.length > 2)
                  Text(
                    '+ ${tasks.length - 2} tugas lainnya',
                    style: TextStyle(
                      fontSize: 10,
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// PRIORITY DETAIL BOTTOM SHEET
// ======================================================

class _PriorityDetailSheet extends StatelessWidget {
  const _PriorityDetailSheet({
    required this.category,
    required this.tasks,
  });

  final PriorityCategory category;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final color = priorityColor(category);
    final background = priorityBackground(category);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // DRAG HANDLE
          const SizedBox(height: 11),
          Container(
            width: 42,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFD9DEE8),
              borderRadius: BorderRadius.circular(20),
            ),
          ),

          // HEADER
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _priorityIcon(category),
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        priorityLabel(category),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        _priorityDescription(category),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${tasks.length} tugas',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Tutup',
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),

          const Divider(
            height: 1,
            color: AppColors.border,
          ),

          // CATEGORY GUIDANCE
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 17),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: color,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _priorityGuidance(category),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.ink,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // TASK LIST TITLE
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Daftar tugas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Text(
                  '${tasks.length} tugas',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),

          // ALL TASKS OR EMPTY STATE
          Expanded(
            child: tasks.isEmpty
                ? _PriorityEmptyState(
                    category: category,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: tasks.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return _PriorityTaskCard(
                        task: tasks[index],
                        color: color,
                        background: background,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// PRIORITY TASK CARD INSIDE BOTTOM SHEET
// ======================================================

class _PriorityTaskCard extends StatelessWidget {
  const _PriorityTaskCard({
    required this.task,
    required this.color,
    required this.background,
  });

  final Task task;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TASK TITLE
          Text(
            task.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 5),

          // SUBJECT
          Row(
            children: [
              const Icon(
                Icons.menu_book_rounded,
                size: 14,
                color: AppColors.muted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  task.subject,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 11),

          // DEADLINE AND COMPLEXITY
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _PriorityInfoChip(
                icon: Icons.calendar_today_rounded,
                label: 'Deadline ${deadlineLabel(task.deadline)}',
                color: task.isOverdue ? AppColors.red : AppColors.primary,
                background:
                    task.isOverdue ? AppColors.redSoft : AppColors.blueSoft,
              ),
              _PriorityInfoChip(
                icon: Icons.layers_rounded,
                label: 'Kompleksitas ${task.complexity}',
                color: AppColors.purple,
                background: AppColors.purpleSoft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================
// SMALL INFORMATION CHIP
// ======================================================

class _PriorityInfoChip extends StatelessWidget {
  const _PriorityInfoChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// EMPTY STATE
// ======================================================

class _PriorityEmptyState extends StatelessWidget {
  const _PriorityEmptyState({
    required this.category,
  });

  final PriorityCategory category;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 42,
              color: AppColors.muted.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada tugas di kategori ini',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tugas yang masuk ke kategori ini akan '
              'ditampilkan di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// PRIORITY HELPER FUNCTIONS
// ======================================================

IconData _priorityIcon(PriorityCategory category) {
  return switch (category) {
    PriorityCategory.doFirst => Icons.flash_on_rounded,
    PriorityCategory.schedule => Icons.calendar_month_rounded,
    PriorityCategory.limit => Icons.timelapse_rounded,
    PriorityCategory.reduce => Icons.remove_circle_outline_rounded,
  };
}

String _priorityDescription(PriorityCategory category) {
  return switch (category) {
    PriorityCategory.doFirst => 'Penting + mendesak',
    PriorityCategory.schedule => 'Penting + tidak mendesak',
    PriorityCategory.limit => 'Kurang penting + mendesak',
    PriorityCategory.reduce => 'Kurang penting + tidak mendesak',
  };
}

String _priorityGuidance(PriorityCategory category) {
  return switch (category) {
    PriorityCategory.doFirst =>
      'Kerjakan tugas ini terlebih dahulu karena penting '
          'dan memiliki deadline dekat.',
    PriorityCategory.schedule =>
      'Tentukan waktu khusus untuk mengerjakan tugas ini '
          'sebelum deadline menjadi mendesak.',
    PriorityCategory.limit =>
      'Batasi waktu pengerjaan tugas ini dan selesaikan '
          'secukupnya setelah tugas yang lebih penting.',
    PriorityCategory.reduce => 'Pertimbangkan kembali prioritas tugas ini dan '
        'hindari menghabiskan terlalu banyak waktu untuknya.',
  };
}
