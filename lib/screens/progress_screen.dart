import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

class _ProgressText {
  static const title = 17.0;
  static const body = 14.0;
  static const small = 12.0;
  static const caption = 11.0;
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

Widget _legend(BuildContext context, Color color, String label) => Row(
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
          style: TextStyle(
            color: MoodeskThemeColors.muted(context),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

class _ProgressDate {
  static const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  static const fullMonths = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String short(DateTime date) =>
      '${date.day} ${months[date.month - 1]}';

  static String full(DateTime date) =>
      '${date.day} ${fullMonths[date.month - 1]} ${date.year}';

  static String month(DateTime date) =>
      '${fullMonths[date.month - 1]} ${date.year}';

  static String week(DateTime date) {
    final start = date.subtract(Duration(days: date.weekday - 1));
    final end = start.add(const Duration(days: 6));
    return start.month == end.month
        ? '${start.day}–${end.day} ${months[end.month - 1]}'
        : '${short(start)} – ${short(end)}';
  }
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.controller});
  final MoodeskController controller;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _period = 'Harian';

  void _openHistory(DateTime date) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ActivityHistoryScreen(
          controller: widget.controller,
          initialDate: date,
        ),
      ),
    );
  }

  List<_DayData> _weekData(List<Task> tasks, DateTime today) {
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return List.generate(7, (i) {
      final date = monday.add(Duration(days: i));
      return _DayData(labels[i], date,
          tasks.where((task) => _sameDate(task.deadline, date)).toList());
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final tasks = widget.controller.tasks;
        final today = _dateOnly(DateTime.now());
        final completed = widget.controller.completedCount;
        final overdue = widget.controller.overdueCount;
        final unfinished = widget.controller.unfinishedCount;
        final active = (unfinished - overdue).clamp(0, unfinished).toInt();
        final total = tasks.length;
        final todayTasks = tasks.where((t) => _sameDate(t.deadline, today)).toList();
        final week = _weekData(tasks, today);
        final weekTotal = week.fold<int>(0, (sum, day) => sum + day.total);
        final doneTasks = tasks.where((task) => task.isDone).toList();

        return DefaultTextStyle.merge(
          style: GoogleFonts.poppins(),
          child: SafeArea(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                const PageHeading(
                  title: 'Progres',
                  subtitle: 'Lihat perkembangan produktivitasmu',
                ),
                const SizedBox(height: 20),
                _periodSelector(),
                const SizedBox(height: 16),
                _summary(completed, total, total == 0 ? 0 : completed / total),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _stat(completed, 'Selesai', Icons.check_circle_rounded,
                      AppColors.green, AppColors.greenSoft)),
                  const SizedBox(width: 9),
                  Expanded(child: _stat(active, 'Belum selesai', Icons.pending_actions_rounded,
                      AppColors.primary, AppColors.blueSoft)),
                  const SizedBox(width: 9),
                  Expanded(child: _stat(overdue, 'Terlewat', Icons.warning_amber_rounded,
                      AppColors.red, AppColors.redSoft)),
                ]),
                const SizedBox(height: 25),
                _section(
                  _period == 'Harian' ? 'Aktivitas hari ini' : 'Aktivitas minggu ini',
                  _period == 'Harian'
                      ? 'Tenggat hari ini • ${_ProgressDate.full(today)}'
                      : 'Tenggat setiap hari • ${_ProgressDate.week(today)}',
                  _period == 'Harian' ? '${todayTasks.length} tugas' : '$weekTotal tugas',
                ),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _period == 'Harian'
                      ? _dailyCard(todayTasks, today, key: const ValueKey('daily'))
                      : _weeklyCard(week, today, key: const ValueKey('weekly')),
                ),
                const SizedBox(height: 25),
                _section('Tugas yang sudah selesai', 'Daftar tugas yang berhasil kamu kerjakan',
                    '${doneTasks.length} tugas'),
                const SizedBox(height: 12),
                if (doneTasks.isEmpty)
                  const SoftCard(
                    child: EmptyState(
                      title: 'Belum ada tugas selesai',
                      description: 'Tandai tugas yang sudah selesai untuk melihatnya di sini.',
                      icon: Icons.task_alt_rounded,
                    ),
                  )
                else
                  _taskList(doneTasks),
                const SizedBox(height: 20),
                const Center(
                  child: Text('One step at a time. You got this!',
                      style: TextStyle(color: AppColors.muted, fontSize: _ProgressText.caption)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _periodSelector() {
    final isDark = MoodeskThemeColors.isDark(context);

    return Container(
      height: 48,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isDark
            ? MoodeskThemeColors.surface(context)
            : const Color(0xFFE8ECF5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: ['Harian', 'Mingguan'].map((period) {
          final selected = _period == period;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _period = period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? (isDark
                          ? const Color(0xFF374151)
                          : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: selected && !isDark
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  period,
                  style: TextStyle(
                    color: selected
                        ? (isDark
                            ? Theme.of(context).colorScheme.primary
                            : AppColors.primary)
                        : MoodeskThemeColors.muted(context),
                    fontSize: _ProgressText.caption,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _summary(int completed, int total, double percent) {
    final message = total == 0
        ? 'Tambahkan tugas pertamamu untuk mulai melihat progres.'
        : completed == total
            ? 'Semua tugas sudah selesai. Kerja bagus!'
            : 'Setiap tugas selesai membawamu selangkah lebih dekat.';
    return Container(
      padding: const EdgeInsets.all(18),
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
        border: Border.all(color: Colors.white.withOpacity(0.14)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.17),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(children: [
        SizedBox(
          width: 88,
          height: 88,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: 82,
              height: 82,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: percent.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 650),
                builder: (context, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 8,
                  backgroundColor: Colors.white.withOpacity(0.23),
                  color: Colors.white,
                  strokeCap: StrokeCap.round,
                ),
              ),
            ),
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${(percent * 100).round()}%', style: const TextStyle(
                  color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              const Text('Selesai', style: TextStyle(color: Color(0xFFE6EEFF), fontSize: 9)),
            ]),
          ]),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PROGRES KESELURUHAN', style: TextStyle(
              color: Color(0xFFDCE7FF), fontSize: 10, fontWeight: FontWeight.w900,
              letterSpacing: .8)),
          const SizedBox(height: 8),
          Text('$completed dari $total tugas selesai', style: const TextStyle(
              color: Colors.white, fontSize: _ProgressText.body, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(message, style: const TextStyle(
              color: Color(0xFFE6EEFF), fontSize: _ProgressText.caption, height: 1.45)),
        ])),
      ]),
    );
  }

  Widget _stat(int value, String label, IconData icon, Color color, Color background) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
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
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.17),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 8),
          Text('$value', style: const TextStyle(
              fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 3),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(
              fontSize: 10, color: Color(0xFFE6EEFF), fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _section(
    String title,
    String subtitle,
    String trailing,
  ) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: MoodeskThemeColors.text(context),
                    fontSize: _ProgressText.title,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: MoodeskThemeColors.muted(context),
                    fontSize: _ProgressText.small,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            trailing,
            style: TextStyle(
              color: MoodeskThemeColors.muted(context),
              fontSize: _ProgressText.caption,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );

  Widget _dailyCard(List<Task> tasks, DateTime today, {Key? key}) {
    final data = _DayData('Hari ini', today, tasks);
    final textColor = MoodeskThemeColors.text(context);
    final mutedColor = MoodeskThemeColors.muted(context);

    return GestureDetector(
      key: key,
      onTap: () => _openHistory(today),
      child: SoftCard(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Status tugas hari ini',
              style: TextStyle(
                color: textColor,
                fontSize: _ProgressText.body,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${data.total} tugas memiliki tenggat hari ini.',
              style: TextStyle(
                color: mutedColor,
                fontSize: _ProgressText.caption,
              ),
            ),
            const SizedBox(height: 17),
            if (data.total == 0)
              _empty(
                Icons.event_available_rounded,
                'Belum ada tenggat hari ini',
                'Kamu bisa menambahkan tugas baru atau menikmati waktu luangmu.',
              )
            else ...[
              _statusBar(
                'Selesai',
                data.completed,
                data.total,
                AppColors.green,
              ),
              const SizedBox(height: 15),
              _statusBar(
                'Belum selesai',
                data.active,
                data.total,
                AppColors.primary,
              ),
              const SizedBox(height: 15),
              _statusBar(
                'Terlewat',
                data.overdue,
                data.total,
                AppColors.red,
              ),
            ],
            const SizedBox(height: 17),
            _detailsHint(),
          ],
        ),
      ),
    );
  }

  Widget _weeklyCard(List<_DayData> days, DateTime today, {Key? key}) {
    final maxTasks = days.fold<int>(0, (max, day) => day.total > max ? day.total : max);
    return GestureDetector(
      key: key,
      onTap: () => _openHistory(today),
      child: SoftCard(padding: const EdgeInsets.all(17), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tugas minggu ini', style: TextStyle(
              color: AppColors.ink, fontSize: _ProgressText.body, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Jumlah dan status tugas berdasarkan tenggat setiap hari.',
              style: TextStyle(color: AppColors.muted, fontSize: _ProgressText.caption)),
          const SizedBox(height: 19),
          if (maxTasks == 0)
            _empty(Icons.calendar_month_rounded, 'Belum ada tugas minggu ini',
                'Tugas dengan tenggat minggu ini akan muncul di grafik.')
          else
            SizedBox(height: 144, child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) => Expanded(
                child: _weekBar(day, maxTasks, _sameDate(day.date, today)),
              )).toList(),
            )),
          const SizedBox(height: 16),
          Wrap(spacing: 13, runSpacing: 9, children: [
            _legend(context, AppColors.green, 'Selesai'),
            _legend(context, AppColors.primary, 'Belum selesai'),
            _legend(context, AppColors.red, 'Terlewat'),
          ]),
          const SizedBox(height: 10),
          const Text('Hari ini ditandai dengan latar ungu muda.',
              style: TextStyle(color: AppColors.muted, fontSize: 10)),
          const SizedBox(height: 14),
          _detailsHint(),
        ],
      )),
    );
  }

  Widget _weekBar(_DayData day, int maxTasks, bool isToday) {
    final height = day.total == 0 ? 0.0 : 82.0 * day.total / maxTasks;
    final segment = (int count) => day.total == 0 ? 0.0 : height * count / day.total;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.fromLTRB(2, 5, 2, 5),
      decoration: BoxDecoration(
        color: isToday ? AppColors.purpleSoft.withOpacity(.6) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text(day.total == 0 ? '-' : '${day.total}', style: TextStyle(
            color: isToday ? AppColors.purple : AppColors.muted,
            fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        SizedBox(height: 88, width: 23, child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 21,
            height: day.total == 0 ? 4 : height,
            decoration: BoxDecoration(
              color: day.total == 0 ? AppColors.slateSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: ClipRRect(borderRadius: BorderRadius.circular(7), child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (day.overdue > 0) Container(height: segment(day.overdue), color: AppColors.red),
                if (day.active > 0) Container(height: segment(day.active), color: AppColors.primary),
                if (day.completed > 0) Container(height: segment(day.completed), color: AppColors.green),
              ],
            )),
          ),
        )),
        const SizedBox(height: 7),
        Text(day.label, style: TextStyle(color: isToday ? AppColors.purple : AppColors.muted,
            fontSize: 9, fontWeight: isToday ? FontWeight.w900 : FontWeight.w600)),
      ]),
    );
  }

  Widget _statusBar(
    String label,
    int count,
    int total,
    Color color,
  ) {
    final isDark = MoodeskThemeColors.isDark(context);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: MoodeskThemeColors.text(context),
                  fontSize: _ProgressText.small,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count dari $total',
              style: TextStyle(
                color: color,
                fontSize: _ProgressText.caption,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : count / total,
            minHeight: 8,
            backgroundColor: isDark
                ? MoodeskThemeColors.border(context)
                : AppColors.slateSoft,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _empty(
    IconData icon,
    String title,
    String description,
  ) {
    final isDark = MoodeskThemeColors.isDark(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 19),
      decoration: BoxDecoration(
        color: isDark
            ? MoodeskThemeColors.surface(context)
            : AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isDark
                  ? MoodeskThemeColors.border(context)
                  : AppColors.blueSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MoodeskThemeColors.text(context),
              fontSize: _ProgressText.small,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MoodeskThemeColors.muted(context),
              fontSize: _ProgressText.caption,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsHint() => const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Lihat seluruh aktivitas dan filter tanggal', style: TextStyle(
            color: AppColors.primary, fontSize: _ProgressText.caption, fontWeight: FontWeight.w800)),
        SizedBox(width: 5),
        Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 16),
      ]);

  Widget _taskList(List<Task> tasks) {
    final isDark = MoodeskThemeColors.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? MoodeskThemeColors.surface(context)
            : Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: isDark
              ? MoodeskThemeColors.border(context)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          for (int i = 0; i < tasks.length; i++)
            _taskRow(tasks[i], i == tasks.length - 1),
        ],
      ),
    );
  }

  Widget _taskRow(Task task, bool isLast) {
    final isDark = MoodeskThemeColors.isDark(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: isDark
                      ? MoodeskThemeColors.border(context)
                      : AppColors.border,
                  width: .8,
                ),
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
                  style: TextStyle(
                    fontSize: _ProgressText.small,
                    fontWeight: FontWeight.w800,
                    color: MoodeskThemeColors.text(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: _ProgressText.caption,
                    color: MoodeskThemeColors.muted(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.green,
                size: 18,
              ),
              SizedBox(width: 4),
              Text(
                'Selesai',
                style: TextStyle(
                  fontSize: _ProgressText.caption,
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

class _DayData {
  _DayData(this.label, this.date, List<Task> tasks)
      : completed = tasks.where((task) => task.isDone).length,
        overdue = tasks.where((task) => !task.isDone && task.isOverdue).length,
        active = tasks.where((task) => !task.isDone && !task.isOverdue).length;

  final String label;
  final DateTime date;
  final int completed;
  final int active;
  final int overdue;
  int get total => completed + active + overdue;
}

class _ActivityHistoryScreen extends StatefulWidget {
  const _ActivityHistoryScreen({required this.controller, required this.initialDate});
  final MoodeskController controller;
  final DateTime initialDate;

  @override
  State<_ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<_ActivityHistoryScreen> {
  late DateTime _month;
  late DateTime _selectedDate;
  String _filter = 'Semua';
  bool get _isDark => MoodeskThemeColors.isDark(context);
  Color get _textColor => MoodeskThemeColors.text(context);
  Color get _mutedColor => MoodeskThemeColors.muted(context);
  Color get _surfaceColor => MoodeskThemeColors.surface(context);
  Color get _borderColor => MoodeskThemeColors.border(context);

  @override
  void initState() {
    super.initState();
    _month = DateTime(widget.initialDate.year, widget.initialDate.month);
    _selectedDate = _dateOnly(widget.initialDate);
  }

  void _changeMonth(int amount) {
    final next = DateTime(_month.year, _month.month + amount);
    final lastDay = DateUtils.getDaysInMonth(next.year, next.month);
    setState(() {
      _month = next;
      _selectedDate = DateTime(next.year, next.month,
          _selectedDate.day.clamp(1, lastDay).toInt());
    });
  }

  void _selectDate(DateTime date) => setState(() {
        _selectedDate = _dateOnly(date);
        _month = DateTime(date.year, date.month);
      });

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal aktivitas',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (date != null && mounted) _selectDate(date);
  }

  bool _matches(Task task) {
    switch (_filter) {
      case 'Selesai': return task.isDone;
      case 'Belum selesai': return !task.isDone && !task.isOverdue;
      case 'Terlewat': return !task.isDone && task.isOverdue;
      default: return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final all = widget.controller.tasks;
        final monthTasks = all.where((task) => task.deadline.year == _month.year &&
            task.deadline.month == _month.month).toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
        final dayTasks = monthTasks.where((task) => _sameDate(task.deadline, _selectedDate)).toList();
        final filtered = monthTasks.where(_matches).toList();
        final completed = monthTasks.where((task) => task.isDone).length;
        final overdue = monthTasks.where((task) => !task.isDone && task.isOverdue).length;
        final active = monthTasks.length - completed - overdue;

        return DefaultTextStyle.merge(
          style: GoogleFonts.poppins(),
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              leading: IconButton(
                tooltip: 'Kembali',
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    color: _textColor, size: 19),
              ),
              title: Text('Riwayat Aktivitas', style: TextStyle(
                  color: _textColor, fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            body: SafeArea(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text(
                    'Pantau semua perkembangan tugasmu berdasarkan bulan dan tanggal.',
                    style: TextStyle(
                        color: _mutedColor,
                        fontSize: _ProgressText.small,
                        height: 1.45),
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    _historyStat(monthTasks.length, 'Total tugas', Icons.assignment_rounded,
                        AppColors.primary, AppColors.blueSoft),
                    const SizedBox(width: 8),
                    _historyStat(completed, 'Selesai', Icons.check_circle_rounded,
                        AppColors.green, AppColors.greenSoft),
                    const SizedBox(width: 8),
                    _historyStat(active, 'Aktif', Icons.pending_actions_rounded,
                        AppColors.primary, AppColors.blueSoft),
                    const SizedBox(width: 8),
                    _historyStat(overdue, 'Terlewat', Icons.warning_amber_rounded,
                        AppColors.red, AppColors.redSoft),
                  ]),
                  const SizedBox(height: 22),
                  _calendar(monthTasks, dayTasks),
                  const SizedBox(height: 24),
                  _heading('Seluruh tugas bulan ini',
                      '${_ProgressDate.month(_month)} • ${filtered.length} tugas ditampilkan',
                      '${monthTasks.length} tugas'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: ['Semua', 'Selesai', 'Belum selesai', 'Terlewat']
                        .map((value) => _filterChip(value))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    SoftCard(
                      padding: const EdgeInsets.all(18),
                      child: _empty(
                        monthTasks.isEmpty
                            ? Icons.calendar_month_rounded
                            : Icons.filter_alt_off_rounded,
                        monthTasks.isEmpty
                            ? 'Belum ada tugas pada bulan ini'
                            : 'Tidak ada tugas dengan filter ini',
                        monthTasks.isEmpty
                            ? 'Tugas yang tenggatnya berada di bulan ini akan muncul di sini.'
                            : 'Coba pilih status yang lain untuk melihat tugasmu.',
                      ),
                    )
                  else
                    _taskList(filtered, showDate: true),
                  const SizedBox(height: 14),
                  Text(
                    'Data aktivitas dikelompokkan berdasarkan tanggal tenggat tugas.',
                    style: TextStyle(
                      color: _mutedColor,
                      fontSize: 10,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _historyStat(
  int value,
  String label,
  IconData icon,
  Color color,
  Color bg,
) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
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
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.17),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _isDark
                    ? const Color(0xFFF3F6FF)
                    : bg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icon,
                color: color,
                size: 19,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFE6EEFF),
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

  Widget _calendar(List<Task> monthTasks, List<Task> dayTasks) {
    final first = DateTime(_month.year, _month.month);
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final offset = first.weekday - 1;
    final weeks = ((offset + count + 6) ~/ 7);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: _borderColor),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_ProgressDate.month(_month), style: TextStyle(color: _textColor,
                fontSize: _ProgressText.body, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text('Pantau jadwal tugas setiap bulan', style: TextStyle(
                color: _mutedColor, fontSize: _ProgressText.caption)),
          ])),
          _monthButton(Icons.calendar_month_rounded, 'Pilih tanggal', _pickDate),
          const SizedBox(width: 7),
          _monthButton(Icons.chevron_left_rounded, 'Bulan sebelumnya', () => _changeMonth(-1)),
          const SizedBox(width: 7),
          _monthButton(Icons.chevron_right_rounded, 'Bulan berikutnya', () => _changeMonth(1)),
        ]),
        const SizedBox(height: 17),
        Row(children: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'].map((label) =>
          Expanded(child: Center(child: Text(label, style: TextStyle(
              color: _mutedColor, fontSize: 10, fontWeight: FontWeight.w800))))).toList()),
        const SizedBox(height: 8),
        for (int week = 0; week < weeks; week++)
          SizedBox(height: 51, child: Row(children: List.generate(7, (dayIndex) {
            final number = week * 7 + dayIndex - offset + 1;
            if (number < 1 || number > count) return const Expanded(child: SizedBox());
            final date = DateTime(_month.year, _month.month, number);
            final tasks = monthTasks.where((task) => _sameDate(task.deadline, date)).toList();
            return Expanded(child: _calendarCell(date, tasks));
          }))),
        const SizedBox(height: 13),
        Wrap(spacing: 13, runSpacing: 8, children: [
          _legend(context, AppColors.green, 'Selesai'),
          _legend(context, AppColors.primary, 'Belum selesai'),
          _legend(context, AppColors.red, 'Terlewat'),
          _legend(context, AppColors.purple, 'Hari ini'),
        ]),
        const SizedBox(height: 15),
        Container(height: 1, color: _borderColor),
        const SizedBox(height: 14),
        Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(
              color: _isDark ? _borderColor : AppColors.purpleSoft,
              borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.calendar_today_rounded,
                  color: _isDark ? Theme.of(context).colorScheme.primary : AppColors.purple,
                  size: 20)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_ProgressDate.full(_selectedDate), style: TextStyle(color: _textColor,
                fontSize: _ProgressText.small, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text('${dayTasks.length} tugas pada tanggal ini', style: TextStyle(
                color: _mutedColor, fontSize: _ProgressText.caption)),
          ])),
          if (_sameDate(_selectedDate, DateTime.now()))
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                  color: _isDark ? _borderColor : AppColors.purpleSoft,
                  borderRadius: BorderRadius.circular(9)),
              child: Text('Hari ini', style: TextStyle(
                  color: _isDark ? Theme.of(context).colorScheme.primary : AppColors.purple,
                  fontSize: 10, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 10),
        if (dayTasks.isEmpty)
          _empty(Icons.event_available_rounded, 'Tidak ada tugas pada tanggal ini',
              'Pilih tanggal lain untuk melihat aktivitas tugas.' )
        else
          _taskList(dayTasks),
      ]),
    );
  }

  Widget _calendarCell(DateTime date, List<Task> tasks) {
    final overdue = tasks.any((t) => !t.isDone && t.isOverdue);
    final active = tasks.any((t) => !t.isDone && !t.isOverdue);
    final done = tasks.isNotEmpty && tasks.every((t) => t.isDone);
    final today = _sameDate(date, DateTime.now());
    final selected = _sameDate(date, _selectedDate);

    final Color? statusColor = overdue ? AppColors.red : active ? AppColors.primary : done ? AppColors.green : null;
    final fill = statusColor ?? (today
        ? (_isDark ? _borderColor : AppColors.purpleSoft)
        : Colors.transparent);
    final textColor = statusColor != null
        ? Colors.white
        : today
            ? (_isDark ? Theme.of(context).colorScheme.primary : AppColors.purple)
            : _textColor;

    return GestureDetector(
      onTap: () => _selectDate(date),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected || today ? AppColors.purple : Colors.transparent,
            width: selected ? 2 : today ? 1.4 : 0,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${date.day}', style: TextStyle(color: textColor, fontSize: 11,
              fontWeight: selected || today || tasks.isNotEmpty ? FontWeight.w900 : FontWeight.w600)),
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text('${tasks.length} tugas', maxLines: 1, overflow: TextOverflow.clip,
                style: TextStyle(
                    color: statusColor != null ? Colors.white.withValues(alpha: .92) : _mutedColor,
                    fontSize: 7, fontWeight: FontWeight.w700)),
          ],
        ]),
      ),
    );
  }

  Widget _monthButton(IconData icon, String tip, VoidCallback action) => Tooltip(
        message: tip,
        child: Material(
          color: _isDark ? _borderColor : AppColors.blueSoft,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: action,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(
                icon,
                color: _isDark ? Theme.of(context).colorScheme.primary : AppColors.primary,
                size: 21,
              ),
            ),
          ),
        ),
      );

  Widget _filterChip(String value) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : _surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : _borderColor),
        ),
        child: Text(value, style: TextStyle(
            color: selected ? Colors.white : _mutedColor,
            fontSize: _ProgressText.caption, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _heading(String title, String subtitle, String trailing) => Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: _textColor, fontSize: _ProgressText.title,
              fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: _mutedColor,
              fontSize: _ProgressText.small, height: 1.4)),
        ])),
        Text(trailing, style: TextStyle(color: _mutedColor,
            fontSize: _ProgressText.caption, fontWeight: FontWeight.w700)),
      ]);

  Widget _taskList(List<Task> tasks, {bool showDate = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: _borderColor)),
        child: Column(children: [
          for (int i = 0; i < tasks.length; i++)
            _historyTask(tasks[i], i == tasks.length - 1, showDate),
        ]),
      );

  Widget _historyTask(Task task, bool last, bool showDate) {
    final done = task.isDone;
    final late = !done && task.isOverdue;
    final color = done ? AppColors.green : late ? AppColors.red : AppColors.primary;
    final lightBg = done ? AppColors.greenSoft : late ? AppColors.redSoft : AppColors.blueSoft;
    final bg = _isDark ? color.withValues(alpha: .16) : lightBg;
    final label = done ? 'Selesai' : late ? 'Terlewat' : 'Belum selesai';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
          border: last ? null : Border(
              bottom: BorderSide(color: _borderColor, width: .8))),
      child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: bg,
            borderRadius: BorderRadius.circular(10)),
            child: Icon(done ? Icons.check_rounded : late ? Icons.warning_amber_rounded : Icons.schedule_rounded,
                color: color, size: 18)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _textColor, fontSize: _ProgressText.small,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(showDate ? '${task.subject} • ${_ProgressDate.short(task.deadline)}' : task.subject,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _mutedColor, fontSize: _ProgressText.caption)),
        ])),
        const SizedBox(width: 8),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
            child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800))),
      ]),
    );
  }

  Widget _empty(IconData icon, String title, String description) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 19),
        decoration: BoxDecoration(
            color: _isDark ? Theme.of(context).scaffoldBackgroundColor : AppColors.background,
            borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(
              color: _isDark ? _borderColor : AppColors.blueSoft,
              borderRadius: BorderRadius.circular(14)),
              child: Icon(icon,
                  color: _isDark ? Theme.of(context).colorScheme.primary : AppColors.primary,
                  size: 21)),
          const SizedBox(height: 9),
          Text(title, textAlign: TextAlign.center, style: TextStyle(color: _textColor,
              fontSize: _ProgressText.small, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(description, textAlign: TextAlign.center, style: TextStyle(color: _mutedColor,
              fontSize: _ProgressText.caption, height: 1.4)),
        ]),
      );
}