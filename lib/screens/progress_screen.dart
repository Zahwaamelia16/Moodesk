import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

// Ukuran tulisan mengikuti HomeScreen dan Profil.
class _ProgressTypography {
  static const double sectionTitle = 17;
  static const double body = 14;
  static const double secondary = 12;
  static const double caption = 11;
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.controller});

  final MoodeskController controller;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _period = 'Harian';

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  List<_DayActivity> _weekActivity(List<Task> tasks) {
    final today = _dateOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return List.generate(7, (index) {
      final date = monday.add(Duration(days: index));
      final dayTasks = tasks
          .where((task) => _sameDay(task.deadline, date))
          .toList();
      return _DayActivity.fromTasks(labels[index], dayTasks);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final tasks = widget.controller.tasks;
        final total = tasks.length;
        final completed = widget.controller.completedCount;
        final overdue = widget.controller.overdueCount;
        final active = (widget.controller.unfinishedCount - overdue)
            .clamp(0, widget.controller.unfinishedCount)
            .toInt();
        final percent = total == 0 ? 0.0 : completed / total;
        final completedTasks = tasks.where((task) => task.isDone).toList();

        final today = _dateOnly(DateTime.now());
        final todayTasks = tasks
            .where((task) => _sameDay(task.deadline, today))
            .toList();
        final weekDays = _weekActivity(tasks);
        final weekTotal = weekDays.fold<int>(0, (sum, day) => sum + day.total);

        return SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              // Judul menggunakan komponen yang sama dengan Profil.
              const PageHeading(
                title: 'Progres',
                subtitle: 'Lihat perkembangan produktivitasmu.',
              ),
              const SizedBox(height: 20),
              _PeriodSelector(
                selected: _period,
                onChanged: (value) => setState(() => _period = value),
              ),
              const SizedBox(height: 16),
              _ProgressSummary(
                completed: completed,
                total: total,
                percent: percent,
              ),
              const SizedBox(height: 14),

              // Tiga status dibuat terpisah agar jumlahnya tidak tumpang tindih.
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value: completed,
                      label: 'Selesai',
                      icon: Icons.check_circle_rounded,
                      color: AppColors.green,
                      background: AppColors.greenSoft,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _StatCard(
                      value: active,
                      label: 'Belum selesai',
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.primary,
                      background: AppColors.blueSoft,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _StatCard(
                      value: overdue,
                      label: 'Terlewat',
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.red,
                      background: AppColors.redSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              _SectionHeading(
                title: _period == 'Harian'
                    ? 'Aktivitas hari ini'
                    : 'Aktivitas minggu ini',
                subtitle: _period == 'Harian'
                    ? 'Tugas berdasarkan tenggat hari ini.'
                    : 'Tugas berdasarkan tenggat setiap hari.',
                trailing: _period == 'Harian'
                    ? '${todayTasks.length} tugas'
                    : '$weekTotal tugas',
              ),
              const SizedBox(height: 13),
              if (_period == 'Harian')
                _DailyActivityCard(tasks: todayTasks)
              else
                _WeeklyActivityCard(days: weekDays),
              const SizedBox(height: 26),
              _SectionHeading(
                title: 'Baru diselesaikan',
                subtitle: 'Tugas yang sudah berhasil kamu kerjakan.',
                trailing: '${completedTasks.length} tugas',
              ),
              const SizedBox(height: 13),
              if (completedTasks.isEmpty)
                const SoftCard(
                  child: EmptyState(
                    title: 'Belum ada tugas selesai',
                    description:
                        'Tandai tugas yang sudah selesai untuk melihat riwayatnya.',
                    icon: Icons.task_alt_rounded,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      for (var index = 0; index < completedTasks.length; index++)
                        _CompletedRow(
                          task: completedTasks[index],
                          isLast: index == completedTasks.length - 1,
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 19),
              const Center(
                child: Text(
                  'One step at a time. You got this!',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: _ProgressTypography.caption,
                    fontWeight: FontWeight.w500,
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

// =====================================================
// PILIHAN HARIAN DAN MINGGUAN
// =====================================================

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECF5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: ['Harian', 'Mingguan'].map((period) {
          final isSelected = selected == period;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  period,
                  style: TextStyle(
                    fontSize: _ProgressTypography.caption,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? AppColors.primary : AppColors.muted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// =====================================================
// RINGKASAN PROGRES
// =====================================================

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({
    required this.completed,
    required this.total,
    required this.percent,
  });

  final int completed;
  final int total;
  final double percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF0F6FF), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDDE9FC)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 82,
                  height: 82,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: percent.clamp(0.0, 1.0).toDouble()),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 8,
                        backgroundColor: const Color(0xFFDDE8F5),
                        color: AppColors.green,
                        strokeCap: StrokeCap.round,
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(percent * 100).round()}%',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Text(
                      'Selesai',
                      style: TextStyle(color: AppColors.muted, fontSize: 9),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PROGRES KESELURUHAN',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completed dari $total tugas selesai.',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: _ProgressTypography.body,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Bagus! Setiap tugas selesai membawamu selangkah lebih dekat.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: _ProgressTypography.caption,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// KARTU STATISTIK
// =====================================================

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// JUDUL BAGIAN
// =====================================================

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: _ProgressTypography.sectionTitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: _ProgressTypography.secondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: _ProgressTypography.caption,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

// =====================================================
// DATA AKTIVITAS PER HARI
// =====================================================

class _DayActivity {
  const _DayActivity({
    required this.label,
    required this.completed,
    required this.active,
    required this.overdue,
  });

  factory _DayActivity.fromTasks(String label, List<Task> tasks) {
    final completed = tasks.where((task) => task.isDone).length;
    final overdue = tasks
        .where((task) => !task.isDone && task.isOverdue)
        .length;
    final active = tasks.length - completed - overdue;
    return _DayActivity(
      label: label,
      completed: completed,
      active: active,
      overdue: overdue,
    );
  }

  final String label;
  final int completed;
  final int active;
  final int overdue;

  int get total => completed + active + overdue;
}

// =====================================================
// GRAFIK HARIAN
// =====================================================

class _DailyActivityCard extends StatelessWidget {
  const _DailyActivityCard({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final stats = _DayActivity.fromTasks('Hari ini', tasks);

    return SoftCard(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status tugas hari ini',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: _ProgressTypography.body,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${stats.total} tugas memiliki tenggat hari ini.',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: _ProgressTypography.caption,
            ),
          ),
          const SizedBox(height: 20),
          if (stats.total == 0)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'Belum ada tugas dengan tenggat hari ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: _ProgressTypography.secondary,
                  ),
                ),
              ),
            )
          else
            Column(
              children: [
                _StatusBar(
                  label: 'Selesai',
                  count: stats.completed,
                  total: stats.total,
                  color: AppColors.green,
                ),
                const SizedBox(height: 17),
                _StatusBar(
                  label: 'Belum selesai',
                  count: stats.active,
                  total: stats.total,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 17),
                _StatusBar(
                  label: 'Terlewat',
                  count: stats.overdue,
                  total: stats.total,
                  color: AppColors.red,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// =====================================================
// GRAFIK MINGGUAN
// =====================================================

class _WeeklyActivityCard extends StatelessWidget {
  const _WeeklyActivityCard({required this.days});

  final List<_DayActivity> days;

  @override
  Widget build(BuildContext context) {
    var maxTasks = 0;
    for (final day in days) {
      if (day.total > maxTasks) maxTasks = day.total;
    }

    return SoftCard(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tugas minggu ini',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: _ProgressTypography.body,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Jumlah tugas berdasarkan tenggat setiap hari.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: _ProgressTypography.caption,
            ),
          ),
          const SizedBox(height: 20),
          if (maxTasks == 0)
            const SizedBox(
              height: 105,
              child: Center(
                child: Text(
                  'Belum ada tugas dengan tenggat minggu ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: _ProgressTypography.secondary,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 125,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: days.map((day) {
                  final barHeight = day.total == 0
                      ? 0.0
                      : 86.0 * day.total / maxTasks;
                  final completedHeight = day.total == 0
                      ? 0.0
                      : barHeight * day.completed / day.total;
                  final activeHeight = day.total == 0
                      ? 0.0
                      : barHeight * day.active / day.total;
                  final overdueHeight = day.total == 0
                      ? 0.0
                      : barHeight * day.overdue / day.total;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 91,
                        width: 27,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 22,
                            height: barHeight == 0 ? 4 : barHeight,
                            decoration: BoxDecoration(
                              color: AppColors.slateSoft,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (day.overdue > 0)
                                    Container(
                                      width: double.infinity,
                                      height: overdueHeight,
                                      color: AppColors.red,
                                    ),
                                  if (day.active > 0)
                                    Container(
                                      width: double.infinity,
                                      height: activeHeight,
                                      color: AppColors.primary,
                                    ),
                                  if (day.completed > 0)
                                    Container(
                                      width: double.infinity,
                                      height: completedHeight,
                                      color: AppColors.green,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        day.label,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 18),
          const Wrap(
            spacing: 14,
            runSpacing: 9,
            children: [
              _LegendItem(color: AppColors.green, label: 'Selesai'),
              _LegendItem(color: AppColors.primary, label: 'Belum selesai'),
              _LegendItem(color: AppColors.red, label: 'Terlewat'),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================
// STATUS BAR HARIAN
// =====================================================

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: _ProgressTypography.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count tugas',
              style: TextStyle(
                color: color,
                fontSize: _ProgressTypography.caption,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: AppColors.slateSoft,
            color: color,
          ),
        ),
      ],
    );
  }
}

// =====================================================
// KETERANGAN WARNA GRAFIK
// =====================================================

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// =====================================================
// RIWAYAT TUGAS SELESAI
// =====================================================

class _CompletedRow extends StatelessWidget {
  const _CompletedRow({required this.task, required this.isLast});

  final Task task;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: AppColors.border, width: 0.8),
              ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppColors.greenSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.green,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: _ProgressTypography.secondary,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: _ProgressTypography.caption,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.green, size: 16),
              SizedBox(width: 4),
              Text(
                'Selesai',
                style: TextStyle(
                  fontSize: _ProgressTypography.caption,
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
