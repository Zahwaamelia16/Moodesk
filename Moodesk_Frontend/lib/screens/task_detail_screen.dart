
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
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
  final Set<String> _busyAttachmentIds = {};
  late Future<Map<String, dynamic>> _attachmentsFuture;

  @override
  void initState() {
    super.initState();
    _loadAttachments();
  }

  void _loadAttachments() {
    _attachmentsFuture = widget.controller.getTaskAttachments(
      taskId: widget.task.id,
    );
  }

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
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Hapus tugas?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          content: Text(
            'Tugas "${task.title}" akan dihapus dari daftar.',
            style: TextStyle(
              fontSize: 13,
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Batal',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                ),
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
        );
      },
    );

    if (!mounted || confirmed != true) return;

    // Kirim permintaan penghapusan ke backend.
    final result = await widget.controller.deleteTask(task.id);

    if (!mounted) return;

    // Jika gagal, pertahankan halaman detail dan tampilkan pesan.
    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Gagal menghapus tugas.',
          ),
        ),
      );

      return;
    }

    // Kembali ke halaman sebelumnya setelah berhasil dihapus.
    Navigator.of(context).pop();
  }

  // =========================================
  // GET ATTACHMENT FILE BYTES
  // =========================================

  Future<Uint8List> _fetchAttachmentBytes(
    Map<String, dynamic> attachment,
  ) async {
    final result = await widget.controller.downloadTaskAttachment(
      taskId: widget.task.id,
      attachmentId: attachment['attachment_id'].toString(),
    );

    if (result['success'] != true) {
      throw Exception(
        result['message'] ?? 'Gagal mengambil file lampiran.',
      );
    }

    final data = result['data'];

    if (data is Uint8List) {
      return data;
    }

    if (data is List<int>) {
      return Uint8List.fromList(data);
    }

    throw Exception('Data file tidak valid.');
  }

  // =========================================
  // OPEN ATTACHMENT
  // =========================================

  Future<void> _openAttachment(
    Map<String, dynamic> attachment,
  ) async {
    final attachmentId =
        attachment['attachment_id'].toString();

    if (_busyAttachmentIds.contains(attachmentId)) return;

    setState(() {
      _busyAttachmentIds.add(attachmentId);
    });

    try {
      final bytes = await _fetchAttachmentBytes(attachment);

      final fileName = attachment['file_name'].toString();
      final extension = fileName.split('.').last.toLowerCase();

      final directory = await getTemporaryDirectory();

      final filePath =
          '${directory.path}/moodesk_$attachmentId.$extension';

      final localFile = File(filePath);

      await localFile.writeAsBytes(bytes, flush: true);

      await OpenFilex.open(localFile.path);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka lampiran: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busyAttachmentIds.remove(attachmentId);
        });
      }
    }
  }

  // =========================================
  // DOWNLOAD ATTACHMENT
  // =========================================

  Future<void> _downloadAttachment(
    Map<String, dynamic> attachment,
  ) async {
    final attachmentId =
        attachment['attachment_id'].toString();

    if (_busyAttachmentIds.contains(attachmentId)) return;

    setState(() {
      _busyAttachmentIds.add(attachmentId);
    });

    try {
      final bytes = await _fetchAttachmentBytes(attachment);

      final fileName = attachment['file_name'].toString();

      final savedPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Simpan Lampiran',
        fileName: fileName,
        bytes: bytes,
      );

      if (!mounted) return;

      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lampiran berhasil disimpan.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunduh lampiran: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busyAttachmentIds.remove(attachmentId);
        });
      }
    }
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

  String _formatAttachmentSize(dynamic value) {
    final bytes = int.tryParse(value.toString()) ?? 0;

    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // =========================================
  // TOGGLE TASK AND RETURN TO TASK LIST
  // =========================================

  Future<void> _toggleTaskAndReturn(Task task) async {
    final result = await widget.controller.toggleTask(task.id);

    if (!mounted) return;

    if (result['success'] == true) {
      if (!task.isDone) {
        Navigator.of(context).pop(true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Gagal mengubah status tugas.',
          ),
        ),
      );
    }
  }

  // =========================================
  // MAIN BUILD
  // =========================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = theme.scaffoldBackgroundColor;
    final textColor = colors.onSurface;
    final mutedColor = colors.onSurfaceVariant;
    final borderColor = colors.outlineVariant;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: textColor,
          ),
        ),
        title: Text(
          'Detail Tugas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textColor,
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
              return Center(
                child: Text(
                  'Tugas sudah tidak tersedia.',
                  style: TextStyle(color: mutedColor),
                ),
              );
            }

            final priorityTextColor =
                priorityColor(task.priorityCategory);

            final priorityBg = isDark
                ? priorityTextColor.withOpacity(0.18)
                : priorityBackground(task.priorityCategory);

            final deadlineColor =
                task.isOverdue ? AppColors.red : AppColors.primary;

            final deadlineBg = isDark
                ? deadlineColor.withOpacity(0.18)
                : task.isOverdue
                    ? AppColors.redSoft
                    : AppColors.blueSoft;

            final statusColor =
                task.isDone ? AppColors.green : AppColors.primary;

            final statusBg = isDark
                ? statusColor.withOpacity(0.18)
                : task.isDone
                    ? AppColors.greenSoft
                    : AppColors.blueSoft;

            final purpleBg = isDark
                ? AppColors.purple.withOpacity(0.18)
                : AppColors.purpleSoft;

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              children: [
                // =================================
                // TASK IDENTITY
                // =================================

                _DetailCard(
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
                            color: statusColor,
                            background: statusBg,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: textColor,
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
                            color: priorityTextColor,
                            background: priorityBg,
                            icon: Icons.flag_rounded,
                          ),
                          InfoPill(
                            label: 'Kompleksitas ${task.complexity}',
                            color: AppColors.purple,
                            background: purpleBg,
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

                const _DetailSectionHeading(
                  title: 'Deadline tugas',
                ),
                const SizedBox(height: 11),

                _DetailCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 45,
                            height: 45,
                            decoration: BoxDecoration(
                              color: deadlineBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.calendar_month_rounded,
                              color: deadlineColor,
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
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatTime(task.deadline)} WIB',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.access_time_rounded,
                            color: mutedColor,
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
                          color: deadlineBg,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              task.isOverdue
                                  ? Icons.warning_amber_rounded
                                  : Icons.hourglass_bottom_rounded,
                              color: deadlineColor,
                              size: 17,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _remainingTime(task),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: deadlineColor,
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

                const _DetailSectionHeading(
                  title: 'Analisis prioritas',
                ),
                const SizedBox(height: 11),

                _DetailCard(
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
                          color: priorityBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              size: 17,
                              color: priorityTextColor,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              priorityLabel(task.priorityCategory),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: priorityTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _priorityDescription(task),
                        style: TextStyle(
                          fontSize: 12,
                          color: mutedColor,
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
                      Divider(
                        height: 21,
                        color: borderColor,
                      ),
                      _DetailInfoRow(
                        icon: Icons.bolt_rounded,
                        label: 'Urgensi',
                        value: task.isUrgent
                            ? 'Mendesak'
                            : 'Tidak mendesak',
                      ),
                      Divider(
                        height: 21,
                        color: borderColor,
                      ),
                      _DetailInfoRow(
                        icon: Icons.layers_outlined,
                        label: 'Kompleksitas',
                        value: task.complexity,
                      ),
                      Divider(
                        height: 21,
                        color: borderColor,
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

                const _DetailSectionHeading(
                  title: 'Deskripsi tugas',
                ),
                const SizedBox(height: 11),

                _DetailCard(
                  padding: const EdgeInsets.all(17),
                  child: Text(
                    task.description.trim().isEmpty
                        ? 'Belum ada deskripsi untuk tugas ini.'
                        : task.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: task.description.trim().isEmpty
                          ? mutedColor
                          : textColor,
                      height: 1.7,
                    ),
                  ),
                ),

                // =================================
                // TASK ATTACHMENTS
                // =================================

                const SizedBox(height: 22),

                const _DetailSectionHeading(
                  title: 'Lampiran Hasil Tugas',
                ),

                const SizedBox(height: 11),

                FutureBuilder<Map<String, dynamic>>(
                  future: _attachmentsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _DetailCard(
                        padding: const EdgeInsets.all(20),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!['success'] != true) {
                      return _DetailCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.red,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.data?['message'] ??
                                  'Gagal mengambil daftar lampiran.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedColor,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                setState(_loadAttachments);
                              },
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    final rawData = snapshot.data!['data'];
                    final attachments = rawData is List ? rawData : [];

                    if (attachments.isEmpty) {
                      return _DetailCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Icon(
                              Icons.attach_file_rounded,
                              color: mutedColor,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Belum ada lampiran untuk tugas ini.',
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return _DetailCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          for (int i = 0; i < attachments.length; i++)
                            Builder(
                              builder: (context) {
                                final file = Map<String, dynamic>.from(
                                  attachments[i] as Map,
                                );

                                final fileName =
                                    file['file_name']?.toString() ?? 'Lampiran';

                                final extension = fileName
                                    .split('.')
                                    .last
                                    .toLowerCase();

                                final isPdf = extension == 'pdf';

                                return Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 43,
                                          height: 43,
                                          decoration: BoxDecoration(
                                            color: isPdf
                                                ? AppColors.redSoft
                                                : AppColors.blueSoft,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            isPdf
                                                ? Icons.picture_as_pdf_rounded
                                                : Icons.image_rounded,
                                            color: isPdf
                                                ? AppColors.red
                                                : AppColors.primary,
                                            size: 23,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                fileName,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: textColor,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${extension.toUpperCase()} • '
                                                '${_formatAttachmentSize(file['file_size'])}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: mutedColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Wrap(
                                          spacing: 0,
                                          children: [
                                            IconButton(
                                              tooltip: 'Buka lampiran',
                                              visualDensity: VisualDensity.compact,
                                              constraints: const BoxConstraints(
                                                minWidth: 36,
                                                minHeight: 36,
                                              ),
                                              onPressed: _busyAttachmentIds.contains(
                                                file['attachment_id'].toString(),
                                              )
                                                  ? null
                                                  : () => _openAttachment(file),
                                              icon: const Icon(
                                                Icons.open_in_new_rounded,
                                                size: 19,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Download lampiran',
                                              visualDensity: VisualDensity.compact,
                                              constraints: const BoxConstraints(
                                                minWidth: 36,
                                                minHeight: 36,
                                              ),
                                              onPressed: _busyAttachmentIds.contains(
                                                file['attachment_id'].toString(),
                                              )
                                                  ? null
                                                  : () => _downloadAttachment(file),
                                              icon: const Icon(
                                                Icons.download_rounded,
                                                size: 20,
                                                color: AppColors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    if (i < attachments.length - 1)
                                      Divider(
                                        height: 20,
                                        color: borderColor,
                                      ),
                                  ],
                                );
                              },
                            ),
                        ],
                      ),
                    );
                  },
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
                  onPressed: () => _toggleTaskAndReturn(task),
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
                      side: BorderSide(
                        color: borderColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // TOMBOL HAPUS TUGAS
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteTask(task),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                       color: AppColors.red,
                    ),
                    label: const Text(
                      'Hapus Tugas',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(
                        color: AppColors.red,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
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
// DETAIL CARD
// =============================================

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.padding,
    required this.child,
  });

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: child,
    );
  }
}

// =============================================
// DETAIL SECTION HEADING
// =============================================

class _DetailSectionHeading extends StatelessWidget {
  const _DetailSectionHeading({
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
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
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: colors.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
