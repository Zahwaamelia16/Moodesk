import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.controller});
  final MoodeskController controller;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _period = 'Harian';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final tasks = widget.controller.tasks;
        final total = tasks.length;
        final completed = widget.controller.completedCount;
        final remaining = widget.controller.unfinishedCount;
        final overdue = widget.controller.overdueCount;
        final percent = total == 0 ? 0.0 : completed / total;
        final completedTasks = tasks.where((task) => task.isDone).toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const PageHeading(title: 'Progres', subtitle: 'Lihat perkembangan produktivitasmu.'),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFFE8ECF5), borderRadius: BorderRadius.circular(13)),
                child: Row(children: ['Harian', 'Mingguan'].map((period) {
                  final selected = _period == period;
                  return Expanded(child: GestureDetector(
                    onTap: () => setState(() => _period = period),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(color: selected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(10), boxShadow: selected ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)] : null),
                      child: Text(period, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: selected ? AppColors.primary : AppColors.muted)),
                    ),
                  ));
                }).toList()),
              ),
              const SizedBox(height: 15),
              SoftCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(width: 78, height: 78, child: CircularProgressIndicator(value: percent, strokeWidth: 8, backgroundColor: AppColors.greenSoft, color: AppColors.green, strokeCap: StrokeCap.round)),
                          Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('${(percent * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.green, fontSize: 19)), const Text('Selesai', style: TextStyle(fontSize: 8, color: AppColors.muted))]),
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('RITME KERJAMU · $_period', style: const TextStyle(fontSize: 9, letterSpacing: 0.7, fontWeight: FontWeight.w900, color: AppColors.muted)), const SizedBox(height: 7), Text('$completed dari $total tugas selesai.', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.ink)), const SizedBox(height: 5), const Text('Setiap langkah kecil tetap berarti. Terus jaga ritmemu!', style: TextStyle(fontSize: 10, height: 1.4, color: AppColors.muted))])),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [Expanded(child: _StatCard(value: '$completed', label: 'Selesai', icon: Icons.check_circle_rounded, color: AppColors.green, background: AppColors.greenSoft)), const SizedBox(width: 9), Expanded(child: _StatCard(value: '$remaining', label: 'Tersisa', icon: Icons.pending_actions_rounded, color: AppColors.primary, background: AppColors.blueSoft)), const SizedBox(width: 9), Expanded(child: _StatCard(value: '$overdue', label: 'Terlewat', icon: Icons.warning_amber_rounded, color: AppColors.red, background: AppColors.redSoft))]),
              const SizedBox(height: 19),
              SectionHeading(title: 'Aktivitas ${_period.toLowerCase()} ini'),
              const SizedBox(height: 10),
              SoftCard(
                child: Column(
                  children: [
                    Row(children: [const Text('Aktivitas tugas', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ink)), const Spacer(), InfoPill(label: 'Data demo', color: AppColors.purple, background: AppColors.purpleSoft)]),
                    const SizedBox(height: 17),
                    SizedBox(
                      height: 112,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (index) {
                          final dailyValues = [0.38, 0.66, 0.48, 0.82, 0.58, 0.72, 0.34];
                          final weeklyValues = [0.45, 0.57, 0.78, 0.5, 0.87, 0.63, 0.72];
                          final value = (_period == 'Harian' ? dailyValues : weeklyValues)[index];
                          const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(width: 19, height: 83 * value, decoration: BoxDecoration(color: index == 3 ? AppColors.green : AppColors.primary.withOpacity(0.8), borderRadius: BorderRadius.circular(7))),
                              const SizedBox(height: 7),
                              Text(labels[index], style: const TextStyle(fontSize: 8, color: AppColors.muted)),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 19),
              SectionHeading(title: 'Baru diselesaikan', actionLabel: '${completedTasks.length} tugas'),
              const SizedBox(height: 10),
              if (completedTasks.isEmpty)
                const SoftCard(child: EmptyState(title: 'Belum ada tugas selesai', description: 'Tandai tugas yang sudah selesai untuk melihat riwayatnya.'))
              else
                SoftCard(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
                  child: Column(children: completedTasks.map((task) => _CompletedRow(task: task, isLast: task == completedTasks.last)).toList()),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, required this.icon, required this.color, required this.background});
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
      child: Column(children: [Icon(icon, size: 17, color: color), const SizedBox(height: 7), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)), const SizedBox(height: 2), Text(label, style: const TextStyle(fontSize: 9, color: AppColors.muted))]),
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
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(children: [Container(width: 30, height: 30, decoration: const BoxDecoration(color: AppColors.greenSoft, shape: BoxShape.circle), child: const Icon(Icons.check_rounded, color: AppColors.green, size: 17)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.ink)), const SizedBox(height: 3), Text(task.subject, style: const TextStyle(fontSize: 9, color: AppColors.muted))])), const Text('Selesai', style: TextStyle(fontSize: 9, color: AppColors.green, fontWeight: FontWeight.w800))]),
    );
  }
}
