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
              SoftCard(
                padding: const EdgeInsets.all(13),
                color: AppColors.blueSoft,
                child: const Row(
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
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _PriorityQuadrant(
                                category: PriorityCategory.schedule,
                                tasks: groups[PriorityCategory.schedule] ?? [],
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
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _PriorityQuadrant(
                                category: PriorityCategory.reduce,
                                tasks: groups[PriorityCategory.reduce] ?? [],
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
              SoftCard(
                color: const Color(0xFFFAFBFF),
                padding: const EdgeInsets.all(14),
                child: const Row(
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
// PRIORITY QUADRANT
// ======================================================

class _PriorityQuadrant extends StatelessWidget {
  const _PriorityQuadrant({
    required this.category,
    required this.tasks,
  });

  final PriorityCategory category;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final color = priorityColor(category);
    final background = priorityBackground(category);

    final icon = switch (category) {
      PriorityCategory.doFirst => Icons.flash_on_rounded,
      PriorityCategory.schedule => Icons.calendar_month_rounded,
      PriorityCategory.limit => Icons.timelapse_rounded,
      PriorityCategory.reduce => Icons.remove_circle_outline_rounded,
    };

    final description = switch (category) {
      PriorityCategory.doFirst => 'Penting + mendesak',
      PriorityCategory.schedule => 'Penting + tidak mendesak',
      PriorityCategory.limit => 'Kurang penting + mendesak',
      PriorityCategory.reduce => 'Kurang penting + tidak mendesak',
    };

    return Container(
      constraints: const BoxConstraints(minHeight: 185),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
      ),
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
                  color: Colors.white.withOpacity(0.8),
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

          // TASK LIST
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
                      color: Colors.white.withOpacity(0.85),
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
    );
  }
}
