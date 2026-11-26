import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/check_in.dart';
import '../models/task.dart';
import '../services/recommendation_service.dart';
import '../widgets/moodesk_widgets.dart';

// =====================================================
// MOODESK HOME TYPOGRAPHY
// Mengikuti standar Poppins aplikasi Moodesk.
// =====================================================

class _HomeTypography {
  static const double brand = 19;
  static const double greeting = 13;
  static const double pageTitle = 28;
  static const double sectionTitle = 17;
  static const double body = 14;
  static const double secondary = 12;
  static const double caption = 11;
}

// =====================================================
// HOME SCREEN
// =====================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenTasks,
    required this.onOpenTaskDetail,
    required this.onOpenProgress,
    required this.onCheckIn,
  });

  final MoodeskController controller;
  final VoidCallback onOpenTasks;
  final ValueChanged<Task> onOpenTaskDetail;
  final VoidCallback onOpenProgress;
  final VoidCallback onCheckIn;

  static const RecommendationService _recommendationService =
      RecommendationService();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final tasks = controller.tasks;

        final recommendation = _recommendationService.recommend(
          tasks,
          controller.checkIn,
        );

        final upcoming = tasks.where((task) => !task.isDone).toList()
          ..sort(
            (a, b) => a.deadline.compareTo(b.deadline),
          );

        final visibleUpcoming = upcoming.take(3).toList();

        final completion =
            tasks.isEmpty ? 0.0 : controller.completedCount / tasks.length;

        return SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(21, 17, 21, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BRAND HEADER
                const _HomeBrandHeader(),

                const SizedBox(height: 31),

                // GREETING
                Text(
                  _getGreeting(),
                  style: TextStyle(
                    color: MoodeskThemeColors.muted(context),
                    fontSize: _HomeTypography.greeting,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Hai, ${controller.fullName}!',
                  style: TextStyle(
                    color: MoodeskThemeColors.text(context),
                    fontSize: _HomeTypography.pageTitle,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.9,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Yuk, susun prioritas dan jalani harimu dengan lebih terarah.',
                  style: TextStyle(
                    color: MoodeskThemeColors.muted(context),
                    fontSize: _HomeTypography.body,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 23),

                // CHECK-IN SUMMARY
                _CheckInSummary(
                  checkIn: controller.checkIn,
                  onTap: onCheckIn,
                ),

                const SizedBox(height: 29),

                // RECOMMENDATION
                const _HomeSectionHeading(
                  title: 'Rekomendasi untukmu',
                  subtitle: 'Saran tugas berdasarkan kondisimu',
                ),

                const SizedBox(height: 14),

                if (controller.isLoadingTasks)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (controller.taskError != null)
                  SoftCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            controller.taskError!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: controller.loadTasks,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (recommendation == null)
                  const SoftCard(
                    child: EmptyState(
                      title: 'Semua tugas selesai!',
                      description:
                          'Keren! Kamu sudah menyelesaikan semua tugas. Tambahkan tugas baru untuk memulai lagi.',
                      icon: Icons.celebration_rounded,
                    ),
                  )
                else
                  _RecommendationCard(
                    recommendation: recommendation,
                  ),

                const SizedBox(height: 29),

                // DAILY PROGRESS
                _HomeSectionHeading(
                  title: 'Progres hari ini',
                  subtitle: 'Pantau perkembangan tugasmu',
                  actionLabel: 'Lihat semua',
                  onAction: onOpenProgress,
                ),

                const SizedBox(height: 14),

                if (!controller.isLoadingTasks && controller.taskError == null)
                  _ProgressOverviewCard(
                    completedCount: controller.completedCount,
                    unfinishedCount: controller.unfinishedCount,
                    overdueCount: controller.overdueCount,
                    totalTasks: tasks.length,
                    completion: completion,
                  )
                else
                  const SizedBox(
                    height: 20,
                  ),

                const SizedBox(height: 13),

                _HomePrimaryButton(
                  label: 'Buka daftar tugas',
                  icon: Icons.arrow_forward_rounded,
                  onTap: onOpenTasks,
                ),

                const SizedBox(height: 29),

                // UPCOMING DEADLINES
                _HomeSectionHeading(
                  title: 'Tenggat terdekat',
                  subtitle: 'Jangan sampai melewatkan deadline',
                  actionLabel: 'Lihat semua',
                  onAction: onOpenTasks,
                ),

                const SizedBox(height: 14),

                if (controller.isLoadingTasks || controller.taskError != null)
                  const SizedBox(
                    height: 20,
                  )
                else if (visibleUpcoming.isEmpty)
                  const SoftCard(
                    child: EmptyState(
                      title: 'Belum ada tugas',
                      description:
                          'Tambahkan tugas baru agar kamu bisa mengatur prioritas harian.',
                      icon: Icons.event_available_rounded,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: MoodeskThemeColors.surface(context),
                      borderRadius: BorderRadius.circular(21),
                      border:
                          Border.all(color: MoodeskThemeColors.border(context)),
                    ),
                    child: Column(
                      children: [
                        for (var index = 0;
                            index < visibleUpcoming.length;
                            index++)
                          _UpcomingTaskRow(
                            task: visibleUpcoming[index],
                            isLast: index == visibleUpcoming.length - 1,
                            onTap: () => onOpenTaskDetail(
                              visibleUpcoming[index],
                            ),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 13),

                const Center(
                  child: Text(
                    'One step at a time. You got this!',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: _HomeTypography.caption,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 11) return 'Selamat pagi,';
    if (hour < 15) return 'Selamat siang,';
    if (hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }
}

// =====================================================
// BRAND HEADER
// =====================================================

class _HomeBrandHeader extends StatelessWidget {
  const _HomeBrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const MoodeskMark(size: 43),
        const SizedBox(width: 5),
        Text(
          'Moodesk',
          style: TextStyle(
            color: MoodeskThemeColors.text(context),
            fontSize: _HomeTypography.brand,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 7),
              Text(
                _todayLabel(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _todayLabel() {
    final now = DateTime.now();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${now.day} ${months[now.month - 1]}';
  }
}

// =====================================================
// SECTION HEADING
// =====================================================

class _HomeSectionHeading extends StatelessWidget {
  const _HomeSectionHeading({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: MoodeskThemeColors.text(context),
                  fontSize: _HomeTypography.sectionTitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: MoodeskThemeColors.muted(context),
                    fontSize: _HomeTypography.secondary,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              visualDensity: VisualDensity.compact,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// =====================================================
// CHECK-IN SUMMARY
// =====================================================

class _CheckInSummary extends StatelessWidget {
  const _CheckInSummary({
    required this.checkIn,
    required this.onTap,
  });

  final CheckIn? checkIn;
  final VoidCallback onTap;

  String get _moodAsset {
    switch (checkIn?.mood.toLowerCase()) {
      case 'semangat':
        return 'assets/images/mood_happy.png';
      case 'biasa aja':
        return 'assets/images/mood_neutral.png';
      case 'kesal':
        return 'assets/images/mood_frustrated.png';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCheckedIn = checkIn != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Ink(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.primaryDark,
                AppColors.primary,
                AppColors.buttonStart,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(23),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.15),
                blurRadius: 17,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'KONDISIMU HARI INI',
                    style: TextStyle(
                      color: Color(0xFFDCE7FF),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isCheckedIn ? Icons.edit_rounded : Icons.add_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isCheckedIn ? 'Ubah' : 'Mulai check-in',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: isCheckedIn && _moodAsset.isNotEmpty
                        ? Image.asset(
                            _moodAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.mood_rounded,
                                color: AppColors.primary,
                                size: 39,
                              );
                            },
                          )
                        : const Icon(
                            Icons.mood_rounded,
                            color: AppColors.primary,
                            size: 39,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCheckedIn ? checkIn!.mood : 'Belum check-in',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          isCheckedIn
                              ? 'Energi ${checkIn!.energy}'
                              : 'Yuk, catat mood dan energimu hari ini',
                          style: const TextStyle(
                            color: Color(0xFFE6EEFF),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Container(
                width: double.infinity,
                height: 1,
                color: Colors.white.withOpacity(0.18),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      isCheckedIn
                          ? 'Rekomendasimu akan menyesuaikan kondisimu'
                          : 'Check-in dulu untuk mendapatkan rekomendasi',
                      style: const TextStyle(
                        color: Color(0xFFE6EEFF),
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// RECOMMENDATION CARD
// =====================================================

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.recommendation,
  });

  final TaskRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final task = recommendation.task;
    final textColor = MoodeskThemeColors.text(context);
    final mutedColor = MoodeskThemeColors.muted(context);
    final surfaceColor = MoodeskThemeColors.surface(context);

    final categoryColor =
        task.isOverdue ? AppColors.red : priorityColor(task.priorityCategory);

    final categoryBackground = task.isOverdue
        ? AppColors.redSoft
        : priorityBackground(task.priorityCategory);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: MoodeskThemeColors.border(context),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CARD HEADER
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'PILIHAN UNTUKMU',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InfoPill(
                label: task.isOverdue
                    ? 'Terlewat'
                    : priorityLabel(task.priorityCategory),
                color: categoryColor,
                background: categoryBackground,
              ),
            ],
          ),
          const SizedBox(height: 19),

          // TASK TITLE
          Text(
            task.title,
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.3,
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            task.subject,
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 17),

          // RECOMMENDATION REASON
          Text(
            'Kenapa tugas ini dipilih?',
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            recommendation.reason,
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              height: 1.55,
            ),
          ),

          const SizedBox(height: 15),

          // RECOMMENDATION TIP
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: MoodeskThemeColors.softBlue(context),
              borderRadius: BorderRadius.circular(15),
            ),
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
                      const Text(
                        'Tips pengerjaan',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        recommendation.tip,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // TASK INFORMATION
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoPill(
                label: 'Deadline ${deadlineLabel(task.deadline)}',
                color: Colors.white,
                background: task.isOverdue ? AppColors.red : AppColors.primary,
                icon: Icons.calendar_today_rounded,
              ),
              InfoPill(
                label: 'Kompleksitas ${task.complexity}',
                color: Colors.white,
                background: AppColors.purple,
                icon: Icons.layers_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================
// PROGRESS OVERVIEW
// =====================================================

class _ProgressOverviewCard extends StatelessWidget {
  const _ProgressOverviewCard({
    required this.completedCount,
    required this.unfinishedCount,
    required this.overdueCount,
    required this.totalTasks,
    required this.completion,
  });

  final int completedCount;
  final int unfinishedCount;
  final int overdueCount;
  final int totalTasks;
  final double completion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.buttonStart,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.17),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PROGRESS HEADER
          Row(
            children: [
              const Icon(
                Icons.task_alt_rounded,
                color: Colors.white,
                size: 34,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Penyelesaian tugas',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Setiap langkah kecil berarti',
                      style: TextStyle(
                        color: Color(0xFFE6EEFF),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                  ),
                ),
                child: Text(
                  '${(completion * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // PROGRESS BAR
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: completion,
            ),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  backgroundColor: Colors.white.withOpacity(0.23),
                  color: Colors.white,
                ),
              );
            },
          ),

          const SizedBox(height: 17),

          // TASK COUNTS
          Row(
            children: [
              Expanded(
                child: _ProgressStat(
                  label: 'Selesai',
                  count: completedCount,
                  color: Colors.white,
                ),
              ),
              Container(
                width: 1,
                height: 35,
                color: Colors.white.withOpacity(0.24),
              ),
              Expanded(
                child: _ProgressStat(
                  label: 'Tersisa',
                  count: unfinishedCount,
                  color: Colors.white,
                ),
              ),
              Container(
                width: 1,
                height: 35,
                color: Colors.white.withOpacity(0.24),
              ),
              Expanded(
                child: _ProgressStat(
                  label: 'Terlewat',
                  count: overdueCount,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Text(
            '$completedCount dari $totalTasks tugas sudah diselesaikan',
            style: const TextStyle(
              color: Color(0xFFE6EEFF),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFDCE7FF),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// =====================================================
// OPEN TASK BUTTON
// =====================================================

class _HomePrimaryButton extends StatelessWidget {
  const _HomePrimaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.buttonStart,
              AppColors.primary,
            ],
          ),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.17),
              blurRadius: 13,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(17),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  icon,
                  size: 19,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// UPCOMING TASK ROW
// =====================================================

class _UpcomingTaskRow extends StatelessWidget {
  const _UpcomingTaskRow({
    required this.task,
    required this.isLast,
    required this.onTap,
  });

  final Task task;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue;
    final textColor = MoodeskThemeColors.text(context);
    final mutedColor = MoodeskThemeColors.muted(context);
    final isDark = MoodeskThemeColors.isDark(context);

    final taskColor = isOverdue ? AppColors.red : AppColors.primary;

    final taskBackground = isDark
        ? (isOverdue ? const Color(0xFF4A2C35) : const Color(0xFF263A5B))
        : (isOverdue ? AppColors.redSoft : AppColors.blueSoft);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(
                    bottom: BorderSide(
                      color: MoodeskThemeColors.border(context),
                      width: 0.8,
                    ),
                  ),
          ),
          child: Row(
            children: [
              // TASK ICON
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: taskBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isOverdue
                      ? Icons.warning_amber_rounded
                      : Icons.calendar_month_rounded,
                  color: taskColor,
                  size: 21,
                ),
              ),

              const SizedBox(width: 12),

              // TASK INFORMATION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // DEADLINE
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    deadlineLabel(task.deadline),
                    style: TextStyle(
                      color: taskColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOverdue ? 'Terlewat' : 'Deadline',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 3),

              Icon(
                Icons.chevron_right_rounded,
                color: mutedColor,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
