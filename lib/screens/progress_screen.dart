import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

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

  void _openActivityHistory(DateTime initialDate) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ActivityHistoryScreen(
          controller: widget.controller,
          initialDate: initialDate,
        ),
      ),
    );
  }

  List<_DayActivity> _weekActivity(List<Task> tasks, DateTime today) {
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return List.generate(7, (index) {
      final date = monday.add(Duration(days: index));
      final dayTasks = tasks
          .where((task) => _sameDay(task.deadline, date))
          .toList();
      return _DayActivity.fromTasks(labels[index], date, dayTasks);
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
        final unfinished = widget.controller.unfinishedCount;
        final active = (unfinished - overdue).clamp(0, unfinished).toInt();
        final percent = total == 0 ? 0.0 : completed / total;
        final completedTasks = tasks.where((task) => task.isDone).toList();

        final today = _dateOnly(DateTime.now());
        final todayTasks = tasks
            .where((task) => _sameDay(task.deadline, today))
            .toList();
        final weekDays = _weekActivity(tasks, today);
        final weekTotal = weekDays.fold<int>(0, (sum, day) => sum + day.total);

        final periodSubtitle = _period == 'Harian'
            ? 'Tenggat hari ini • ${_ProgressDateFormat.fullDate(today)}'
            : 'Tenggat setiap hari • ${_ProgressDateFormat.weekRange(today)}';

        return SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              const PageHeading(
                title: 'Progres',
                subtitle: 'Lihat perkembangan produktivitasmu',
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
              const SizedBox(height: 25),
              _SectionHeading(
                title: _period == 'Harian'
                    ? 'Aktivitas hari ini'
                    : 'Aktivitas minggu ini',
                subtitle: periodSubtitle,
                trailing: _period == 'Harian'
                    ? '${todayTasks.length} tugas'
                    : '$weekTotal tugas',
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _period == 'Harian'
                    ? _DailyActivityCard(
                        key: const ValueKey('daily'),
                        tasks: todayTasks,
                        onTap: () => _openActivityHistory(today),
                      )
                    : _WeeklyActivityCard(
                        key: const ValueKey('weekly'),
                        days: weekDays,
                        today: today,
                        onTap: () => _openActivityHistory(today),
                      ),
              ),
              const SizedBox(height: 25),
              _SectionHeading(
                title: 'Tugas yang sudah selesai',
                subtitle: 'Daftar tugas yang berhasil kamu kerjakan',
                trailing: '${completedTasks.length} tugas',
              ),
              const SizedBox(height: 12),
              if (completedTasks.isEmpty)
                const SoftCard(
                  child: EmptyState(
                    title: 'Belum ada tugas selesai',
                    description:
                        'Tandai tugas yang sudah selesai untuk melihatnya di sini.',
                    icon: Icons.task_alt_rounded,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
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
              const SizedBox(height: 20),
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
    final message = total == 0
        ? 'Tambahkan tugas pertamamu untuk mulai melihat progres.'
        : completed == total
            ? 'Semua tugas sudah selesai. Kerja bagus!'
            : 'Setiap tugas selesai membawamu selangkah lebih dekat.';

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
                    tween: Tween(
                      begin: 0,
                      end: percent.clamp(0.0, 1.0).toDouble(),
                    ),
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
                  '$completed dari $total tugas selesai',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: _ProgressTypography.body,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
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
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Text(
            trailing!,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: _ProgressTypography.caption,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _DayActivity {
  const _DayActivity({
    required this.label,
    required this.date,
    required this.completed,
    required this.active,
    required this.overdue,
  });

  factory _DayActivity.fromTasks(
    String label,
    DateTime date,
    List<Task> tasks,
  ) {
    final completed = tasks.where((task) => task.isDone).length;
    final overdue = tasks
        .where((task) => !task.isDone && task.isOverdue)
        .length;
    final active =
        (tasks.length - completed - overdue).clamp(0, tasks.length).toInt();

    return _DayActivity(
      label: label,
      date: date,
      completed: completed,
      active: active,
      overdue: overdue,
    );
  }

  final String label;
  final DateTime date;
  final int completed;
  final int active;
  final int overdue;

  int get total => completed + active + overdue;
}

class _DailyActivityCard extends StatelessWidget {
  const _DailyActivityCard({
    super.key,
    required this.tasks,
    required this.onTap,
  });

  final List<Task> tasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stats = _DayActivity.fromTasks('Hari ini', DateTime.now(), tasks);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SoftCard(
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
          const SizedBox(height: 17),
          if (stats.total == 0)
            const _ActivityEmptyState(
              icon: Icons.event_available_rounded,
              title: 'Belum ada tenggat hari ini',
              description:
                  'Kamu bisa menambahkan tugas baru atau menikmati waktu luangmu.',
            )
          else ...[
            _StatusBar(
              label: 'Selesai',
              count: stats.completed,
              total: stats.total,
              color: AppColors.green,
            ),
            const SizedBox(height: 15),
            _StatusBar(
              label: 'Belum selesai',
              count: stats.active,
              total: stats.total,
              color: AppColors.primary,
            ),
            const SizedBox(height: 15),
            _StatusBar(
              label: 'Terlewat',
              count: stats.overdue,
              total: stats.total,
              color: AppColors.red,
            ),
          ],
          const SizedBox(height: 17),
          const _ActivityDetailsHint(),
          ],
        ),
      ),
    );
  }
}

class _WeeklyActivityCard extends StatelessWidget {
  const _WeeklyActivityCard({
    super.key,
    required this.days,
    required this.today,
    required this.onTap,
  });

  final List<_DayActivity> days;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    var maxTasks = 0;
    for (final day in days) {
      if (day.total > maxTasks) maxTasks = day.total;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SoftCard(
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
            'Jumlah dan status tugas berdasarkan tenggat setiap hari.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: _ProgressTypography.caption,
            ),
          ),
          const SizedBox(height: 19),
          if (maxTasks == 0)
            const _ActivityEmptyState(
              icon: Icons.calendar_month_rounded,
              title: 'Belum ada tugas minggu ini',
              description:
                  'Tugas yang memiliki tenggat minggu ini akan muncul di grafik.',
            )
          else
            SizedBox(
              height: 144,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: days.map((day) {
                  return Expanded(
                    child: _WeekDayBar(
                      day: day,
                      maxTasks: maxTasks,
                      isToday: _sameDate(day.date, today),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 13,
            runSpacing: 9,
            children: [
              _LegendItem(color: AppColors.green, label: 'Selesai'),
              _LegendItem(color: AppColors.primary, label: 'Belum selesai'),
              _LegendItem(color: AppColors.red, label: 'Terlewat'),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Hari ini ditandai dengan latar biru muda.',
            style: TextStyle(color: AppColors.muted, fontSize: 10),
          ),
          const SizedBox(height: 14),
          const _ActivityDetailsHint(),
          ],
        ),
      ),
    );
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _WeekDayBar extends StatelessWidget {
  const _WeekDayBar({
    required this.day,
    required this.maxTasks,
    required this.isToday,
  });

  final _DayActivity day;
  final int maxTasks;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final barHeight = day.total == 0 ? 0.0 : 82.0 * day.total / maxTasks;
    final completedHeight =
        day.total == 0 ? 0.0 : barHeight * day.completed / day.total;
    final activeHeight =
        day.total == 0 ? 0.0 : barHeight * day.active / day.total;
    final overdueHeight =
        day.total == 0 ? 0.0 : barHeight * day.overdue / day.total;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.fromLTRB(2, 5, 2, 5),
      decoration: BoxDecoration(
        color: isToday ? AppColors.blueSoft.withOpacity(0.55) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            day.total == 0 ? '-' : '${day.total}',
            style: TextStyle(
              color: isToday ? AppColors.primary : AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 88,
            width: 23,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: 21,
                height: day.total == 0 ? 4 : barHeight,
                decoration: BoxDecoration(
                  color: day.total == 0 ? AppColors.slateSoft : Colors.transparent,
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
          const SizedBox(height: 7),
          Text(
            day.label,
            style: TextStyle(
              color: isToday ? AppColors.primary : AppColors.muted,
              fontSize: 9,
              fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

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
              '$count dari $total',
              style: TextStyle(
                color: color,
                fontSize: _ProgressTypography.caption,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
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

class _ActivityEmptyState extends StatelessWidget {
  const _ActivityEmptyState({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 19),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary, size: 21),
          ),
          const SizedBox(height: 9),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: _ProgressTypography.secondary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: _ProgressTypography.caption,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityDetailsHint extends StatelessWidget {
  const _ActivityDetailsHint();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Lihat seluruh aktivitas dan filter tanggal',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: _ProgressTypography.caption,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 5),
        const Icon(
          Icons.arrow_forward_rounded,
          color: AppColors.primary,
          size: 15,
        ),
      ],
    );
  }
}

class _ActivityHistoryScreen extends StatefulWidget {
  const _ActivityHistoryScreen({
    required this.controller,
    required this.initialDate,
  });

  final MoodeskController controller;
  final DateTime initialDate;

  @override
  State<_ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<_ActivityHistoryScreen> {
  late DateTime _month;
  late DateTime _selectedDate;
  String _statusFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _month = DateTime(widget.initialDate.year, widget.initialDate.month);
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
  }

  void _changeMonth(int amount) {
    setState(() {
      final next = DateTime(_month.year, _month.month + amount);
      final lastDay = DateUtils.getDaysInMonth(next.year, next.month);
      final day = _selectedDate.day.clamp(1, lastDay).toInt();
      _month = DateTime(next.year, next.month);
      _selectedDate = DateTime(next.year, next.month, day);
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
      _month = DateTime(date.year, date.month);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal aktivitas',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && mounted) _selectDate(picked);
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  bool _matchesFilter(Task task) {
    switch (_statusFilter) {
      case 'Selesai':
        return task.isDone;
      case 'Terlewat':
        return !task.isDone && task.isOverdue;
      case 'Belum selesai':
        return !task.isDone && !task.isOverdue;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final tasks = widget.controller.tasks;
        final monthTasks = tasks
            .where((task) =>
                task.deadline.year == _month.year &&
                task.deadline.month == _month.month)
            .toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
        final selectedDayTasks = monthTasks
            .where((task) => _sameDate(task.deadline, _selectedDate))
            .toList();
        final filteredTasks = monthTasks.where(_matchesFilter).toList();

        final completed = monthTasks.where((task) => task.isDone).length;
        final overdue = monthTasks
            .where((task) => !task.isDone && task.isOverdue)
            .length;
        final active = (monthTasks.length - completed - overdue)
            .clamp(0, monthTasks.length)
            .toInt();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              tooltip: 'Kembali',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.ink,
              ),
            ),
            title: const Text(
              'Riwayat Aktivitas',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          body: SafeArea(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const Text(
                  'Pantau semua perkembangan tugasmu berdasarkan bulan dan tanggal.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: _ProgressTypography.secondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _HistorySummaryCard(
                        value: monthTasks.length,
                        label: 'Total tugas',
                        color: AppColors.primary,
                        background: AppColors.blueSoft,
                        icon: Icons.assignment_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HistorySummaryCard(
                        value: completed,
                        label: 'Selesai',
                        color: AppColors.green,
                        background: AppColors.greenSoft,
                        icon: Icons.check_circle_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HistorySummaryCard(
                        value: active,
                        label: 'Aktif',
                        color: AppColors.primary,
                        background: AppColors.blueSoft,
                        icon: Icons.pending_actions_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HistorySummaryCard(
                        value: overdue,
                        label: 'Terlewat',
                        color: AppColors.red,
                        background: AppColors.redSoft,
                        icon: Icons.warning_amber_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _MonthlyActivityCalendar(
                  month: _month,
                  selectedDate: _selectedDate,
                  monthTasks: monthTasks,
                  selectedDayTasks: selectedDayTasks,
                  onPreviousMonth: () => _changeMonth(-1),
                  onNextMonth: () => _changeMonth(1),
                  onDaySelected: _selectDate,
                  onPickDate: _pickDate,
                ),
                const SizedBox(height: 24),
                _SectionHeading(
                  title: 'Seluruh tugas bulan ini',
                  subtitle: '${_ProgressDateFormat.monthYear(_month)} • ${filteredTasks.length} tugas ditampilkan',
                  trailing: '${monthTasks.length} tugas',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: ['Semua', 'Selesai', 'Belum selesai', 'Terlewat']
                      .map(
                        (filter) => _HistoryFilterChip(
                          label: filter,
                          selected: _statusFilter == filter,
                          onTap: () => setState(() => _statusFilter = filter),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                if (filteredTasks.isEmpty)
                  SoftCard(
                    padding: const EdgeInsets.all(18),
                    child: _ActivityEmptyState(
                      icon: monthTasks.isEmpty
                          ? Icons.calendar_month_rounded
                          : Icons.filter_alt_off_rounded,
                      title: monthTasks.isEmpty
                          ? 'Belum ada tugas pada bulan ini'
                          : 'Tidak ada tugas dengan filter ini',
                      description: monthTasks.isEmpty
                          ? 'Tugas yang tenggatnya berada di bulan ini akan muncul di sini.'
                          : 'Coba pilih status yang lain untuk melihat tugasmu.',
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        for (var index = 0; index < filteredTasks.length; index++)
                          _CalendarTaskRow(
                            task: filteredTasks[index],
                            isLast: index == filteredTasks.length - 1,
                            showDate: true,
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                const Text(
                  'Data aktivitas dikelompokkan berdasarkan tanggal tenggat tugas. Pilih tanggal pada kalender untuk melihat tugas di hari tersebut.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HistorySummaryCard extends StatelessWidget {
  const _HistorySummaryCard({
    required this.value,
    required this.label,
    required this.color,
    required this.background,
    required this.icon,
  });

  final int value;
  final String label;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryFilterChip extends StatelessWidget {
  const _HistoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.muted,
            fontSize: _ProgressTypography.caption,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// Kalender bulanan menampilkan status tugas berdasarkan tanggal tenggat.
class _MonthlyActivityCalendar extends StatelessWidget {
  const _MonthlyActivityCalendar({
    required this.month,
    required this.selectedDate,
    required this.monthTasks,
    required this.selectedDayTasks,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDaySelected,
    required this.onPickDate,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<Task> monthTasks;
  final List<Task> selectedDayTasks;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leadingDays = firstDay.weekday - 1;
    final cellCount = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    final weekCount = cellCount ~/ 7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _ProgressDateFormat.monthYear(month),
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: _ProgressTypography.body,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Pantau jadwal tugas setiap bulan',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: _ProgressTypography.caption,
                      ),
                    ),
                  ],
                ),
              ),
              _MonthArrowButton(
                icon: Icons.calendar_month_rounded,
                tooltip: 'Pilih tanggal',
                onTap: onPickDate,
              ),
              const SizedBox(width: 7),
              _MonthArrowButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Bulan sebelumnya',
                onTap: onPreviousMonth,
              ),
              const SizedBox(width: 7),
              _MonthArrowButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Bulan berikutnya',
                onTap: onNextMonth,
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          for (var week = 0; week < weekCount; week++) ...[
            SizedBox(
              height: 48,
              child: Row(
                children: List.generate(7, (weekdayIndex) {
                  final dayNumber = week * 7 + weekdayIndex - leadingDays + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const Expanded(child: SizedBox());
                  }

                  final date = DateTime(month.year, month.month, dayNumber);
                  final dayTasks = monthTasks
                      .where((task) => _sameDate(task.deadline, date))
                      .toList();

                  return Expanded(
                    child: _CalendarDayCell(
                      date: date,
                      tasks: dayTasks,
                      isSelected: _sameDate(date, selectedDate),
                      isToday: _sameDate(date, DateTime.now()),
                      onTap: () => onDaySelected(date),
                    ),
                  );
                }),
              ),
            ),
          ],
          const SizedBox(height: 13),
          Wrap(
            spacing: 13,
            runSpacing: 8,
            children: const [
              _LegendItem(color: AppColors.green, label: 'Selesai'),
              _LegendItem(color: AppColors.primary, label: 'Belum selesai'),
              _LegendItem(color: AppColors.red, label: 'Terlewat'),
            ],
          ),
          const SizedBox(height: 15),
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _ProgressDateFormat.fullDate(selectedDate),
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: _ProgressTypography.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${selectedDayTasks.length} tugas pada tanggal ini',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: _ProgressTypography.caption,
                      ),
                    ),
                  ],
                ),
              ),
              if (_sameDate(selectedDate, DateTime.now()))
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.blueSoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Text(
                    'Hari ini',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (selectedDayTasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    color: AppColors.muted,
                    size: 19,
                  ),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Tidak ada tugas dengan tenggat pada tanggal ini.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: _ProgressTypography.caption,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < selectedDayTasks.length; index++)
                  _CalendarTaskRow(
                    task: selectedDayTasks[index],
                    isLast: index == selectedDayTasks.length - 1,
                  ),
              ],
            ),
          const SizedBox(height: 10),
          const Text(
            'Titik warna menunjukkan status tugas berdasarkan tanggal tenggat.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _MonthArrowButton extends StatelessWidget {
  const _MonthArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.blueSoft,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, color: AppColors.primary, size: 21),
          ),
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.tasks,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final List<Task> tasks;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasCompleted = tasks.any((task) => task.isDone);
    final hasOverdue = tasks.any((task) => !task.isDone && task.isOverdue);
    final hasActive = tasks.any((task) => !task.isDone && !task.isOverdue);

    final dotColors = <Color>[
      if (hasCompleted) AppColors.green,
      if (hasActive) AppColors.primary,
      if (hasOverdue) AppColors.red,
    ];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          border: !isSelected && isToday
              ? Border.all(color: AppColors.primary, width: 1.2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.ink,
                fontSize: 11,
                fontWeight: isSelected || isToday
                    ? FontWeight.w900
                    : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: dotColors
                    .map(
                      (color) => Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isSelected && color == AppColors.primary
                              ? Colors.white
                              : color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarTaskRow extends StatelessWidget {
  const _CalendarTaskRow({
    required this.task,
    required this.isLast,
    this.showDate = false,
  });

  final Task task;
  final bool isLast;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.isDone;
    final isOverdue = !isCompleted && task.isOverdue;
    final color = isCompleted
        ? AppColors.green
        : isOverdue
            ? AppColors.red
            : AppColors.primary;
    final background = isCompleted
        ? AppColors.greenSoft
        : isOverdue
            ? AppColors.redSoft
            : AppColors.blueSoft;
    final label = isCompleted
        ? 'Selesai'
        : isOverdue
            ? 'Terlewat'
            : 'Belum selesai';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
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
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isCompleted
                  ? Icons.check_rounded
                  : isOverdue
                      ? Icons.warning_amber_rounded
                      : Icons.schedule_rounded,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: _ProgressTypography.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  showDate
                      ? '${task.subject} • ${_ProgressDateFormat.shortDate(task.deadline)}'
                      : task.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: _ProgressTypography.caption,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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

class _ProgressDateFormat {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const _fullMonths = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String shortDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]}';

  static String fullDate(DateTime date) =>
      '${date.day} ${_fullMonths[date.month - 1]} ${date.year}';

  static String monthYear(DateTime date) =>
      '${_fullMonths[date.month - 1]} ${date.year}';

  static String weekRange(DateTime date) {
    final start = date.subtract(Duration(days: date.weekday - 1));
    final end = start.add(const Duration(days: 6));

    if (start.month == end.month) {
      return '${start.day}–${end.day} ${_months[end.month - 1]}';
    }
    return '${shortDate(start)} – ${shortDate(end)}';
  }
}
