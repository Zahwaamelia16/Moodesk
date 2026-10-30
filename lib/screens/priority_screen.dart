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
        final openTasks = controller.tasks.where((task) => !task.isDone).toList();
        final groups = <PriorityCategory, List<Task>>{
          for (final category in PriorityCategory.values)
            category: openTasks.where((task) => task.priorityCategory == category).toList(),
        };

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const PageHeading(title: 'Prioritas', subtitle: 'Mana yang perlu kamu kerjakan lebih dulu?'),
              const SizedBox(height: 15),
              SoftCard(
                padding: const EdgeInsets.all(13),
                color: AppColors.blueSoft,
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 19),
                    SizedBox(width: 9),
                    Expanded(child: Text('Tugas dikelompokkan berdasarkan kepentingan dan kedekatan deadline.', style: TextStyle(fontSize: 10, color: AppColors.ink, height: 1.4))),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Row(children: [Expanded(child: Center(child: Text('MENDESAK', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.muted, letterSpacing: 1)))), Expanded(child: Center(child: Text('TIDAK MENDESAK', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.muted, letterSpacing: 1))))]),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RotatedBox(quarterTurns: 3, child: Padding(padding: EdgeInsets.only(top: 0), child: Text('PENTING', style: TextStyle(fontSize: 8, color: AppColors.muted, fontWeight: FontWeight.w900, letterSpacing: 1)))),
                  Expanded(
                    child: Column(
                      children: [
                        Row(children: [
                          Expanded(child: _PriorityQuadrant(category: PriorityCategory.doFirst, tasks: groups[PriorityCategory.doFirst] ?? [])),
                          const SizedBox(width: 9),
                          Expanded(child: _PriorityQuadrant(category: PriorityCategory.schedule, tasks: groups[PriorityCategory.schedule] ?? [])),
                        ]),
                        const SizedBox(height: 9),
                        Row(children: [
                          Expanded(child: _PriorityQuadrant(category: PriorityCategory.limit, tasks: groups[PriorityCategory.limit] ?? [])),
                          const SizedBox(width: 9),
                          Expanded(child: _PriorityQuadrant(category: PriorityCategory.reduce, tasks: groups[PriorityCategory.reduce] ?? [])),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('KURANG PENTING', style: TextStyle(fontSize: 8, color: AppColors.muted, fontWeight: FontWeight.w900, letterSpacing: 1))]),
              const SizedBox(height: 18),
              SoftCard(
                color: const Color(0xFFFAFBFF),
                padding: const EdgeInsets.all(14),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 19),
                    SizedBox(width: 9),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Tips kecil', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.ink)), SizedBox(height: 4), Text('Fokus pada Do First, lalu jadwalkan tugas penting berikutnya. Tugas yang kurang penting bisa dibatasi atau ditinjau kembali.', style: TextStyle(fontSize: 10, color: AppColors.muted, height: 1.45))])),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              const Center(child: Text('Aturan demo: deadline ≤ 3 hari dianggap mendesak.', style: TextStyle(fontSize: 9, color: AppColors.muted))),
            ],
          ),
        );
      },
    );
  }
}

class _PriorityQuadrant extends StatelessWidget {
  const _PriorityQuadrant({required this.category, required this.tasks});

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
      constraints: const BoxConstraints(minHeight: 165),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(17)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, size: 17, color: color), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(20)), child: Text('${tasks.length}', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w900)))]),
          const SizedBox(height: 9),
          Text(priorityLabel(category), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 3),
          Text(description, style: const TextStyle(fontSize: 8, color: AppColors.muted, height: 1.3)),
          const SizedBox(height: 9),
          if (tasks.isEmpty)
            const Text('Belum ada tugas', style: TextStyle(fontSize: 9, color: AppColors.muted, fontStyle: FontStyle.italic))
          else
            ...tasks.take(2).map((task) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.85), borderRadius: BorderRadius.circular(10)),
              child: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, color: AppColors.ink, fontWeight: FontWeight.w700, height: 1.3)),
            )),
          if (tasks.length > 2)
            Text('+ ${tasks.length - 2} tugas lainnya', style: TextStyle(fontSize: 8, color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
