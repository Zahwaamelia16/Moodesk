
import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({
    super.key,
    required this.controller,
    required this.task,
  });

  final MoodeskController controller;
  final Task task;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  // Mengambil data terbaru berdasarkan ID tugas.
  Task? _getCurrentTask() {
    for (final task in widget.controller.tasks) {
      if (task.id == widget.task.id) {
        return task;
      }
    }
    return null;
  }

  // =========================================
  // EDIT TASK
  // =========================================

  Future<void> _editTask(Task task) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          controller: widget.controller,
          task: task,
        ),
      ),
    );
  }

  // =========================================
  // DELETE TASK
  // =========================================

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          'Hapus tugas?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        content: Text(
          'Tugas "${task.title}" akan dihapus dari daftar.',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.muted,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    widget.controller.deleteTask(task.id);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  // =========================================
  // DATE FORMAT
  // =========================================

  String _formatDate(DateTime date) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${days[date.weekday - 1]}, '
        '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _remainingTime(Task task) {
    if (task.isDone) return 'Tugas sudah diselesaikan';

    final difference = task.deadline.difference(DateTime.now());

    if (difference.isNegative) {
      final days = difference.inDays.abs();
      final hours = difference.inHours.abs() % 24;

      if (days > 0) return 'Terlambat $days hari';
      if (hours > 0) return 'Terlambat $hours jam';
      return 'Deadline telah terlewat';
    }

    if (difference.inDays > 0) {
      return '${difference.inDays} hari lagi';
    }

    if (difference.inHours > 0) {
      return '${difference.inHours} jam lagi';
    }

    return '${difference.inMinutes} menit lagi';
  }

  String _priorityDescription(Task task) {
    switch (task.priorityCategory) {
      case PriorityCategory.doFirst:
        return 'Tugas ini penting dan mendesak. '
            'Sebaiknya segera dikerjakan.';

      case PriorityCategory.schedule:
        return 'Tugas ini penting tetapi belum mendesak. '
            'Atur waktu khusus untuk mengerjakannya.';

      case PriorityCategory.limit:
        return 'Tugas ini mendesak tetapi tidak terlalu penting. '
            'Kerjakan secara efisien.';

      case PriorityCategory.reduce:
        return 'Tugas ini tidak terlalu penting dan tidak mendesak. '
            'Kerjakan ketika tugas utama sudah selesai.';
    }
  }

  // =========================================
  // MAIN BUILD
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: AppColors.ink,
          ),
        ),
        title: const Text(
          'Detail Tugas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final task = _getCurrentTask();

            if (task == null) {
              return const Center(
                child: Text(
                  'Tugas sudah tidak tersedia.',
                  style: TextStyle(color: AppColors.muted),
                ),
              );
            }

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              children: [
                // =================================
                // TASK IDENTITY
                // =================================

                SoftCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.primary,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              task.subject,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          InfoPill(
                            label: task.isDone
                                ? 'Selesai'
                                : 'Belum selesai',
                            color: task.isDone
                                ? AppColors.green
                                : AppColors.primary,
                            background: task.isDone
                                ? AppColors.greenSoft
                                : AppColors.blueSoft,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 13),

                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          InfoPill(
                            label: priorityLabel(task.priorityCategory),
                            color: priorityColor(task.priorityCategory),
                            background:
                                priorityBackground(task.priorityCategory),
                            icon: Icons.flag_rounded,
                          ),
                          InfoPill(
                            label: 'Kompleksitas ${task.complexity}',
                            color: AppColors.purple,
                            background: AppColors.purpleSoft,
                            icon: Icons.layers_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // =================================
                // DEADLINE
                // =================================

                const SectionHeading(
                  title: 'Deadline tugas',
                ),

                const SizedBox(height: 11),

                SoftCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: task.isOverdue
                                  ? AppColors.redSoft
                                  : AppColors.blueSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.calendar_month_rounded,
                              color: task.isOverdue
                                  ? AppColors.red
                                  : AppColors.primary,
                              size: 22,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDate(task.deadline),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatTime(task.deadline)} WIB',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.access_time_rounded,
                            color: AppColors.muted,
                            size: 19,
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: task.isOverdue
                              ? AppColors.redSoft
                              : AppColors.blueSoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              task.isOverdue
                                  ? Icons.warning_amber_rounded
                                  : Icons.hourglass_bottom_rounded,
                              color: task.isOverdue
                                  ? AppColors.red
                                  : AppColors.primary,
                              size: 17,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _remainingTime(task),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: task.isOverdue
                                      ? AppColors.red
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // =================================
                // TASK PRIORITY
                // =================================

                const SectionHeading(
                  title: 'Analisis prioritas',
                ),

                const SizedBox(height: 11),

                SoftCard(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: priorityBackground(
                            task.priorityCategory,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              size: 17,
                              color: priorityColor(
                                task.priorityCategory,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              priorityLabel(task.priorityCategory),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: priorityColor(
                                  task.priorityCategory,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        _priorityDescription(task),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 17),

                      _DetailInfoRow(
                        icon: Icons.star_outline_rounded,
                        label: 'Kepentingan',
                        value: task.isImportant
                            ? 'Penting'
                            : 'Tidak terlalu penting',
                      ),

                      const Divider(
                        height: 21,
                        color: AppColors.border,
                      ),

                      _DetailInfoRow(
                        icon: Icons.bolt_rounded,
                        label: 'Urgensi',
                        value: task.isUrgent
                            ? 'Mendesak'
                            : 'Tidak mendesak',
                      ),

                      const Divider(
                        height: 21,
                        color: AppColors.border,
                      ),

                      _DetailInfoRow(
                        icon: Icons.layers_outlined,
                        label: 'Kompleksitas',
                        value: task.complexity,
                      ),

                      const Divider(
                        height: 21,
                        color: AppColors.border,
                      ),

                      _DetailInfoRow(
                        icon: Icons.battery_charging_full_rounded,
                        label: 'Kebutuhan energi',
                        value: task.energyNeeded,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // =================================
                // DESCRIPTION
                // =================================

                const SectionHeading(
                  title: 'Deskripsi tugas',
                ),

                const SizedBox(height: 11),

                SoftCard(
                  padding: const EdgeInsets.all(17),
                  child: Text(
                    task.description.trim().isEmpty
                        ? 'Belum ada deskripsi untuk tugas ini.'
                        : task.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: task.description.trim().isEmpty
                          ? AppColors.muted
                          : AppColors.ink,
                      height: 1.7,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // =================================
                // ACTION BUTTONS
                // =================================

                PrimaryButton(
                  label: task.isDone
                      ? 'Tandai Belum Selesai'
                      : 'Tandai Selesai',
                  icon: task.isDone
                      ? Icons.refresh_rounded
                      : Icons.check_circle_outline_rounded,
                  onPressed: () {
                    widget.controller.toggleTask(task.id);
                  },
                ),

                const SizedBox(height: 11),

                SizedBox(
                  width: double.infinity,
                  height: 51,
                  child: OutlinedButton.icon(
                    onPressed: () => _editTask(task),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'Edit Tugas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Center(
                  child: TextButton.icon(
                    onPressed: () => _deleteTask(task),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                    ),
                    label: const Text('Hapus Tugas'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.red,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// =============================================
// DETAIL INFO ROW
// =============================================

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.muted,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.muted,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
