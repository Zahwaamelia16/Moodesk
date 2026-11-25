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
        final priorityData = controller.priorityData;
        final rawCategories = priorityData?['categories'];
        final hasApiCategories = rawCategories is Map;

        // Data lokal digunakan sebagai fallback jika API belum tersedia.
        final openTasks =
            controller.tasks.where((task) => !task.isDone).toList();

        final localGroups = <PriorityCategory, List<Task>>{
          for (final category in PriorityCategory.values)
            category: openTasks
                .where((task) => task.priorityCategory == category)
                .toList(),
        };

        // Menggunakan kategori dari Backend jika tersedia.
        final groups =
            hasApiCategories ? _groupsFromApi(rawCategories) : localGroups;

        // Metadata tambahan dari Backend untuk setiap tugas.
        final taskMetadata = _metadataFromApi(rawCategories);

        final rawSummary = priorityData?['summary'];
        final summary =
            rawSummary is Map ? rawSummary : const <String, dynamic>{};

        final totalTasks = _readCount(
          summary['total_tasks'],
          openTasks.length,
        );

        final overdueTasks = _readCount(
          summary['overdue'],
          openTasks.where((task) => task.isOverdue).length,
        );

        final urgentTasks = _readCount(
          summary['urgent'],
          openTasks.where((task) => task.isUrgent).length,
        );

        final rawRecommendation = priorityData?['recommendation'];
        final recommendation = rawRecommendation is Map
            ? rawRecommendation
            : const <String, dynamic>{};

        final recommendedTask = recommendation['task'] is Map
            ? recommendation['task'] as Map
            : null;

        final recommendationMessage = recommendation['message']?.toString();

        final rawCheckIn = priorityData?['checkIn'];
        final checkIn = rawCheckIn is Map ? rawCheckIn : null;

        final hasApiData = hasApiCategories;
        final isInitialLoading = controller.isLoadingPriorities && !hasApiData;

        final isDark = MoodeskThemeColors.isDark(context);

        final textColor =
            isDark ? MoodeskThemeColors.text(context) : AppColors.ink;

        final mutedColor =
            isDark ? MoodeskThemeColors.muted(context) : AppColors.muted;

        final surfaceColor = MoodeskThemeColors.surface(context);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              // =========================================
              // PAGE HEADING
              // =========================================
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prioritas',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Mana yang perlu kamu kerjakan lebih dulu?',
                    style: TextStyle(
                      fontSize: 13,
                      color: mutedColor,
                      height: 1.35,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // =========================================
              // INFORMATION CARD
              // =========================================
              SoftCard(
                padding: const EdgeInsets.all(13),
                color: isDark ? surfaceColor : AppColors.blueSoft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Tugas dikelompokkan berdasarkan kepentingan '
                        'dan kedekatan deadline. Rekomendasi juga '
                        'mempertimbangkan kondisi mood dan energi kamu.',
                        style: TextStyle(
                          fontSize: 12,
                          color: textColor,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // =========================================
              // LOADING STATE
              // =========================================
              if (isInitialLoading) ...[
                const SizedBox(height: 14),
                SoftCard(
                  padding: const EdgeInsets.all(16),
                  color: surfaceColor,
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Sedang menyiapkan rekomendasi prioritas...',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // =========================================
              // ERROR STATE
              // =========================================
              if (controller.priorityError != null) ...[
                const SizedBox(height: 12),
                SoftCard(
                  padding: const EdgeInsets.all(13),
                  color: isDark ? surfaceColor : AppColors.redSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              hasApiData
                                  ? 'Pembaruan rekomendasi belum berhasil. '
                                      'Data terakhir tetap ditampilkan.'
                                  : 'Rekomendasi belum berhasil dimuat. '
                                      'Untuk sementara, tugas ditampilkan '
                                      'menggunakan pengelompokan lokal.',
                              style: TextStyle(
                                fontSize: 12,
                                color: textColor,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            controller.loadPriorities();
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba lagi'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 19),

              // =========================================
              // TASK SUMMARY
              // =========================================
              Text(
                'Ringkasan tugas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _PrioritySummaryTile(
                      label: 'Belum selesai',
                      value: totalTasks,
                      icon: Icons.assignment_outlined,
                      color: AppColors.primary,
                      background: isDark ? surfaceColor : AppColors.blueSoft,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PrioritySummaryTile(
                      label: 'Terlambat',
                      value: overdueTasks,
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.red,
                      background: isDark ? surfaceColor : AppColors.redSoft,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PrioritySummaryTile(
                      label: 'Mendesak',
                      value: urgentTasks,
                      icon: Icons.schedule_rounded,
                      color: AppColors.purple,
                      background: isDark ? surfaceColor : AppColors.purpleSoft,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 21),

              // =========================================
              // PERSONAL RECOMMENDATION
              // =========================================
              _PersonalRecommendationCard(
                message: recommendationMessage ??
                    'Lakukan check-in dan tambahkan tugas '
                        'agar Moodesk dapat memberikan rekomendasi '
                        'yang lebih personal.',
                recommendedTask: recommendedTask?['title']?.toString(),
                mood: checkIn?['mood']?.toString(),
                energy: checkIn?['energy_level']?.toString(),
                energyMatch: recommendedTask?['energy_match'],
                isDark: isDark,
                textColor: textColor,
                mutedColor: mutedColor,
              ),

              const SizedBox(height: 22),

              // =========================================
              // PRIORITY MATRIX TITLE
              // =========================================
              Text(
                'Matriks prioritas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Pilih salah satu kategori untuk melihat daftar tugas.',
                style: TextStyle(
                  fontSize: 12,
                  color: mutedColor,
                ),
              ),

              const SizedBox(height: 16),

              // =========================================
              // HORIZONTAL AXIS LABELS
              // =========================================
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

              // =========================================
              // PRIORITY MATRIX
              // =========================================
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
                                  taskMetadata,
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
                                  taskMetadata,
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
                                  taskMetadata,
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
                                  taskMetadata,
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

              const SizedBox(height: 20),

              // =========================================
              // TIPS CARD
              // =========================================
              SoftCard(
                color: isDark ? surfaceColor : const Color(0xFFFAFBFF),
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tips kecil',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Fokus pada Do First, lalu jadwalkan '
                            'tugas penting berikutnya. Sesuaikan '
                            'pilihan tugas dengan energi dan '
                            'kondisi kamu saat ini.',
                            style: TextStyle(
                              fontSize: 12,
                              color: mutedColor,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // INFORMATION FOOTER
              Center(
                child: Text(
                  'Tugas mendesak memiliki deadline 72 jam '
                  'atau kurang.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: mutedColor,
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
// PRIORITY SUMMARY TILE
// ======================================================

class _PrioritySummaryTile extends StatelessWidget {
  const _PrioritySummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 9),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: MoodeskThemeColors.muted(context),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// PERSONAL RECOMMENDATION CARD
// ======================================================

class _PersonalRecommendationCard extends StatelessWidget {
  const _PersonalRecommendationCard({
    required this.message,
    required this.recommendedTask,
    required this.mood,
    required this.energy,
    required this.energyMatch,
    required this.isDark,
    required this.textColor,
    required this.mutedColor,
  });

  final String message;
  final String? recommendedTask;
  final String? mood;
  final String? energy;
  final dynamic energyMatch;
  final bool isDark;
  final Color textColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    final background =
        isDark ? MoodeskThemeColors.surface(context) : const Color(0xFFF1EEFF);

    const accent = AppColors.purple;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: isDark
            ? Border.all(
                color: accent.withValues(alpha: 0.4),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.purple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Rekomendasi untuk kamu',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              color: textColor,
              height: 1.55,
            ),
          ),
          if (mood != null || energy != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                if (mood != null)
                  _RecommendationPill(
                    icon: Icons.mood_rounded,
                    label: 'Mood: $mood',
                  ),
                if (energy != null)
                  _RecommendationPill(
                    icon: Icons.bolt_rounded,
                    label: 'Energi: $energy',
                  ),
              ],
            ),
          ],
          if (recommendedTask != null && recommendedTask!.isNotEmpty) ...[
            const SizedBox(height: 13),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: isDark
                    ? Theme.of(context).scaffoldBackgroundColor
                    : Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mulai dari tugas',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recommendedTask!,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (energyMatch is bool) ...[
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          energyMatch
                              ? Icons.check_circle_outline_rounded
                              : Icons.info_outline_rounded,
                          size: 14,
                          color: energyMatch ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            energyMatch
                                ? 'Kebutuhan energi tugas sesuai dengan kondisi kamu.'
                                : 'Tugas ini membutuhkan energi lebih tinggi dari kondisi kamu.',
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 10,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecommendationPill extends StatelessWidget {
  const _RecommendationPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.purple.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: AppColors.purple,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.purple,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
  Map<String, Map<String, dynamic>> taskMetadata,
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
          taskMetadata: taskMetadata,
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
    final isDark = MoodeskThemeColors.isDark(context);

    final color = priorityColor(category);
    final background = priorityBackground(category);
    final icon = _priorityIcon(category);
    final description = _priorityDescription(category);

    final cardBackground =
        isDark ? MoodeskThemeColors.surface(context) : background;

    final previewBackground = isDark
        ? Theme.of(context).scaffoldBackgroundColor
        : Colors.white.withValues(alpha: 0.85);

    final countBackground = isDark
        ? Theme.of(context).scaffoldBackgroundColor
        : Colors.white.withValues(alpha: 0.8);

    final textColor = isDark ? MoodeskThemeColors.text(context) : AppColors.ink;

    final mutedColor =
        isDark ? MoodeskThemeColors.muted(context) : AppColors.muted;

    return Material(
      color: cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: isDark
            ? BorderSide(
                color: color.withValues(alpha: 0.85),
                width: 1.3,
              )
            : BorderSide.none,
      ),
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
                        color: countBackground,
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

                Text(
                  priorityLabel(category),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  description,
                  style: TextStyle(
                    fontSize: 10,
                    color: mutedColor,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 9),

                if (tasks.isEmpty)
                  Text(
                    'Belum ada tugas',
                    style: TextStyle(
                      fontSize: 10,
                      color: mutedColor,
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
                            color: previewBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            task.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: textColor,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),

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
    required this.taskMetadata,
  });

  final PriorityCategory category;
  final List<Task> tasks;
  final Map<String, Map<String, dynamic>> taskMetadata;

  @override
  Widget build(BuildContext context) {
    final isDark = MoodeskThemeColors.isDark(context);

    final color = priorityColor(category);

    final background =
        isDark ? color.withValues(alpha: 0.15) : priorityBackground(category);

    final textColor = isDark ? MoodeskThemeColors.text(context) : AppColors.ink;

    final mutedColor =
        isDark ? MoodeskThemeColors.muted(context) : AppColors.muted;

    final borderColor = MoodeskThemeColors.border(context);

    final sheetBackground =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: sheetBackground,
        borderRadius: const BorderRadius.vertical(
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
              color: isDark ? const Color(0xFF475569) : const Color(0xFFD9DEE8),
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
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                      Text(
                        _priorityDescription(category),
                        style: TextStyle(
                          fontSize: 12,
                          color: mutedColor,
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
                  icon: Icon(
                    Icons.close_rounded,
                    color: mutedColor,
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: borderColor,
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
                border: isDark
                    ? Border.all(
                        color: color.withValues(alpha: 0.4),
                      )
                    : null,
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
                      style: TextStyle(
                        fontSize: 12,
                        color: textColor,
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
                Expanded(
                  child: Text(
                    'Daftar tugas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                ),
                Text(
                  '${tasks.length} tugas',
                  style: TextStyle(
                    fontSize: 11,
                    color: mutedColor,
                  ),
                ),
              ],
            ),
          ),

          // ALL TASKS OR EMPTY STATE
          Expanded(
            child: tasks.isEmpty
                ? _PriorityEmptyState(category: category)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: tasks.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = tasks[index];

                      return _PriorityTaskCard(
                        task: task,
                        color: color,
                        background: background,
                        metadata: taskMetadata[task.id],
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
    this.metadata,
  });

  final Task task;
  final Color color;
  final Color background;
  final Map<String, dynamic>? metadata;

  @override
  Widget build(BuildContext context) {
    final isDark = MoodeskThemeColors.isDark(context);

    final textColor = isDark ? MoodeskThemeColors.text(context) : AppColors.ink;

    final mutedColor =
        isDark ? MoodeskThemeColors.muted(context) : AppColors.muted;

    final deadlineColor = task.isOverdue ? AppColors.red : AppColors.primary;

    final deadlineBackground = isDark
        ? deadlineColor.withValues(alpha: 0.15)
        : (task.isOverdue ? AppColors.redSoft : AppColors.blueSoft);

    final complexityBackground = isDark
        ? AppColors.purple.withValues(alpha: 0.15)
        : AppColors.purpleSoft;

    final energyMatch = metadata?['energy_match'];

    final recommendationReason = metadata?['recommendation_reason']?.toString();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: MoodeskThemeColors.surface(context),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: MoodeskThemeColors.border(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TASK TITLE
          Text(
            task.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 5),

          // SUBJECT
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 14,
                color: mutedColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  task.subject,
                  style: TextStyle(
                    fontSize: 11,
                    color: mutedColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 11),

          // DEADLINE, COMPLEXITY, AND ENERGY
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _PriorityInfoChip(
                icon: Icons.calendar_today_rounded,
                label: task.isOverdue
                    ? 'Terlambat'
                    : 'Deadline ${deadlineLabel(task.deadline)}',
                color: deadlineColor,
                background: deadlineBackground,
              ),
              _PriorityInfoChip(
                icon: Icons.layers_rounded,
                label: 'Kompleksitas ${task.complexity}',
                color: AppColors.purple,
                background: complexityBackground,
              ),
              _PriorityInfoChip(
                icon: Icons.bolt_rounded,
                label: 'Energi ${task.energyNeeded}',
                color: Colors.orange.shade800,
                background: Colors.orange.withValues(alpha: 0.10),
              ),
            ],
          ),

          if (energyMatch is bool) ...[
            const SizedBox(height: 11),
            Row(
              children: [
                Icon(
                  energyMatch
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  size: 15,
                  color: energyMatch ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    energyMatch
                        ? 'Energi sesuai dengan kondisi kamu.'
                        : 'Tugas membutuhkan energi lebih tinggi.',
                    style: TextStyle(
                      fontSize: 11,
                      color: mutedColor,
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (recommendationReason != null &&
              recommendationReason.isNotEmpty) ...[
            const SizedBox(height: 11),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: background.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                recommendationReason,
                style: TextStyle(
                  fontSize: 11,
                  color: textColor,
                  height: 1.4,
                ),
              ),
            ),
          ],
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
    final isDark = MoodeskThemeColors.isDark(context);

    final textColor = isDark ? MoodeskThemeColors.text(context) : AppColors.ink;

    final mutedColor =
        isDark ? MoodeskThemeColors.muted(context) : AppColors.muted;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 42,
              color: mutedColor.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada tugas di kategori ini',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tugas yang masuk ke kategori ini akan '
              'ditampilkan di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: mutedColor,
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

Map<PriorityCategory, List<Task>> _groupsFromApi(
  dynamic rawCategories,
) {
  if (rawCategories is! Map) {
    return {
      for (final category in PriorityCategory.values) category: <Task>[],
    };
  }

  return {
    PriorityCategory.doFirst: _priorityTasksFromApi(rawCategories['doFirst']),
    PriorityCategory.schedule: _priorityTasksFromApi(rawCategories['schedule']),
    PriorityCategory.limit: _priorityTasksFromApi(rawCategories['limit']),
    PriorityCategory.reduce: _priorityTasksFromApi(rawCategories['reduce']),
  };
}

List<Task> _priorityTasksFromApi(dynamic rawTasks) {
  if (rawTasks is! List) return [];

  final tasks = <Task>[];

  for (final raw in rawTasks) {
    if (raw is! Map) continue;

    final item = Map<String, dynamic>.from(raw);

    final deadline = DateTime.tryParse(
      item['deadline']?.toString() ?? '',
    );

    // Deadline wajib tersedia untuk menentukan urgensi tugas.
    if (deadline == null) continue;

    tasks.add(
      Task(
        id: item['task_id']?.toString() ?? '',
        title: item['title']?.toString() ?? '',
        subject: item['subject']?.toString() ?? '',
        description: item['description']?.toString() ?? '',
        deadline: deadline.toLocal(),
        isImportant: item['is_important'] == true,
        complexity: item['complexity']?.toString() ?? 'Sedang',
        energyNeeded: item['energy_needed']?.toString() ?? 'Sedang',
        isDone: item['status'] == 'Selesai',
      ),
    );
  }

  return tasks;
}

Map<String, Map<String, dynamic>> _metadataFromApi(
  dynamic rawCategories,
) {
  final metadata = <String, Map<String, dynamic>>{};

  if (rawCategories is! Map) return metadata;

  for (final categoryTasks in rawCategories.values) {
    if (categoryTasks is! List) continue;

    for (final raw in categoryTasks) {
      if (raw is! Map) continue;

      final item = Map<String, dynamic>.from(raw);
      final taskId = item['task_id']?.toString();

      if (taskId == null || taskId.isEmpty) continue;

      metadata[taskId] = item;
    }
  }

  return metadata;
}

int _readCount(dynamic value, int fallback) {
  if (value is num) return value.toInt();
  return fallback;
}

// ======================================================
// PRIORITY CATEGORY HELPERS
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
