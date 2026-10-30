import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/check_in.dart';
import '../models/task.dart';
import '../services/recommendation_service.dart';
import '../widgets/moodesk_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller, required this.onOpenTasks, required this.onOpenProgress, required this.onCheckIn});

  final MoodeskController controller;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenProgress;
  final VoidCallback onCheckIn;
  static const _recommendationService = RecommendationService();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final tasks = controller.tasks;
        final recommendation = _recommendationService.recommend(tasks, controller.checkIn);
        final upcoming = tasks.where((task) => !task.isDone).toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
        final completion = tasks.isEmpty ? 0.0 : controller.completedCount / tasks.length;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 17, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    MoodeskMark(size: 34),
                    SizedBox(width: 9),
                    Text('Moodesk', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.ink)),
                    Spacer(),
                    _DemoBadge(),
                  ],
                ),
                const SizedBox(height: 25),
                const Text('Selamat datang,', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 3),
                Text('Hai, mahasiswa! 👋', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 25)),
                const SizedBox(height: 7),
                const Text('Yuk, atur langkah kecilmu untuk hari ini.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 19),
                _CheckInSummary(checkIn: controller.checkIn, onTap: onCheckIn),
                const SizedBox(height: 22),
                const SectionHeading(title: 'Rekomendasi untukmu'),
                const SizedBox(height: 11),
                if (recommendation == null)
                  const SoftCard(child: EmptyState(title: 'Semua tugas selesai!', description: 'Kamu bisa menambahkan tugas baru kapan saja.', icon: Icons.celebration_rounded))
                else
                  _RecommendationCard(recommendation: recommendation),
                const SizedBox(height: 21),
                SectionHeading(title: 'Progres hari ini', actionLabel: 'Lihat progres', onAction: onOpenProgress),
                const SizedBox(height: 10),
                SoftCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(padding: const EdgeInsets.all(10), decoration: const BoxDecoration(color: AppColors.greenSoft, shape: BoxShape.circle), child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.green)),
                          const SizedBox(width: 11),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Tugas terselesaikan', style: TextStyle(fontSize: 12, color: AppColors.muted)), const SizedBox(height: 3), Text('${controller.completedCount} dari ${tasks.length} tugas selesai', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink))])),
                          Text('${(completion * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.green)),
                        ],
                      ),
                      const SizedBox(height: 13),
                      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: completion, minHeight: 8, backgroundColor: AppColors.slateSoft, color: AppColors.green)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(label: 'Buka Daftar Tugas', icon: Icons.arrow_forward_rounded, onPressed: onOpenTasks),
                const SizedBox(height: 21),
                SectionHeading(title: 'Tenggat terdekat', actionLabel: 'Lihat semua', onAction: onOpenTasks),
                const SizedBox(height: 10),
                if (upcoming.isEmpty)
                  const SoftCard(child: EmptyState(title: 'Belum ada tugas', description: 'Tambahkan tugas supaya kamu bisa mengatur prioritas.'))
                else
                  SoftCard(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
                    child: Column(
                      children: upcoming.take(3).map((task) => _UpcomingTaskRow(task: task, isLast: task == upcoming.take(3).last)).toList(),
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

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: AppColors.purpleSoft, borderRadius: BorderRadius.circular(30)),
      child: const Text('DEMO', style: TextStyle(color: AppColors.purple, fontWeight: FontWeight.w900, fontSize: 9, letterSpacing: 0.8)),
    );
  }
}

class _CheckInSummary extends StatelessWidget {
  const _CheckInSummary({required this.checkIn, required this.onTap});
  final CheckIn? checkIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mood = checkIn?.mood ?? 'Belum check-in';
    final energy = checkIn?.energy ?? '—';
    final emoji = mood == 'Semangat' ? '😄' : mood == 'Kesal' ? '😣' : mood == 'Biasa aja' ? '😐' : '🙂';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SoftCard(
        padding: const EdgeInsets.all(14),
        color: const Color(0xFFFAFBFF),
        child: Row(
          children: [
            Container(width: 42, height: 42, alignment: Alignment.center, decoration: const BoxDecoration(color: AppColors.purpleSoft, shape: BoxShape.circle), child: Text(emoji, style: const TextStyle(fontSize: 21))),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Kondisi hari ini', style: TextStyle(color: AppColors.muted, fontSize: 10)), const SizedBox(height: 4), Text('$mood  •  Energi $energy', style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12))])),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendation});
  final TaskRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final task = recommendation.task;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.35)),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16), const SizedBox(width: 6), const Text('PILIHAN UNTUKMU', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: 0.8)), const Spacer(), InfoPill(label: task.isOverdue ? 'Terlewat' : 'Prioritas', color: task.isOverdue ? AppColors.red : AppColors.red, background: AppColors.redSoft)]),
          const SizedBox(height: 12),
          Text(task.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.ink)),
          const SizedBox(height: 4),
          Text(task.subject, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          const SizedBox(height: 11),
          Text(recommendation.reason, style: const TextStyle(fontSize: 11, color: AppColors.ink, height: 1.45)),
          const SizedBox(height: 11),
          Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(13)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 17), const SizedBox(width: 8), Expanded(child: Text(recommendation.tip, style: const TextStyle(fontSize: 10, color: AppColors.ink, height: 1.4))) ])),
          const SizedBox(height: 10),
          Row(children: [const Icon(Icons.calendar_today_outlined, color: AppColors.muted, size: 13), const SizedBox(width: 5), Text('Deadline ${deadlineLabel(task.deadline)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)), const Spacer(), InfoPill(label: task.complexity, color: AppColors.purple, background: AppColors.purpleSoft)]),
        ],
      ),
    );
  }
}

class _UpcomingTaskRow extends StatelessWidget {
  const _UpcomingTaskRow({required this.task, required this.isLast});
  final Task task;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: task.isOverdue ? AppColors.redSoft : AppColors.blueSoft, borderRadius: BorderRadius.circular(11)), child: Icon(Icons.calendar_month_rounded, color: task.isOverdue ? AppColors.red : AppColors.primary, size: 17)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.ink)), const SizedBox(height: 3), Text(task.subject, style: const TextStyle(fontSize: 9, color: AppColors.muted))])),
          Text(deadlineLabel(task.deadline), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: task.isOverdue ? AppColors.red : AppColors.primary)),
        ],
      ),
    );
  }
}
