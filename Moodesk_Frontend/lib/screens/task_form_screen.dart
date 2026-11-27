
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.controller,
    this.task,
  });

  final MoodeskController controller;
  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _subjectController;
  late final TextEditingController _descriptionController;

  late DateTime _deadline;
  late bool _isImportant;
  late String _complexity;
  late String _energyNeeded;

  bool _isSaving = false;
  String? _createdTaskId;

  bool get _isEditing => widget.task != null;

  final List<PlatformFile> _selectedAttachments = [];

  // Lampiran yang sudah tersimpan di database.
  final List<Map<String, dynamic>> _existingAttachments = [];

  // ID lampiran lama yang akan dihapus saat perubahan disimpan.
  final List<String> _pendingDeletionAttachmentIds = [];

  // Lampiran lama yang sedang dibuka.
  final Set<String> _openingExistingAttachmentIds = {};

  bool _isLoadingExistingAttachments = false;
  String? _attachmentLoadError;

  static const int _maxAttachmentCount = 10;
  static const int _maxAttachmentSize = 10 * 1024 * 1024;

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    _titleController = TextEditingController(
      text: task?.title ?? '',
    );

    _subjectController = TextEditingController(
      text: task?.subject ?? '',
    );

    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );

    final now = DateTime.now();

    _deadline = task?.deadline ??
        DateTime(
          now.year,
          now.month,
          now.day + 1,
          23,
          59,
        );

    _isImportant = task?.isImportant ?? true;
    _complexity = task?.complexity ?? 'Sedang';
    _energyNeeded = task?.energyNeeded ?? 'Sedang';

    if (_isEditing) {
      _isLoadingExistingAttachments = true;
      _loadExistingAttachments();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // =====================================
  // TASK ATTACHMENTS
  // =====================================

  Future<void> _loadExistingAttachments() async {
    if (!_isEditing) return;

    try {
      final result = await widget.controller.getTaskAttachments(
        taskId: widget.task!.id,
      );

      if (!mounted) return;

      final data = result['data'];

      setState(() {
        _isLoadingExistingAttachments = false;

        if (result['success'] == true && data is List) {
          _existingAttachments
            ..clear()
            ..addAll(
              data.whereType<Map>().map(
                (item) => Map<String, dynamic>.from(item),
              ),
            );

          _attachmentLoadError = null;
        } else {
          _attachmentLoadError =
              result['message']?.toString() ??
                  'Gagal mengambil daftar lampiran.';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingExistingAttachments = false;
        _attachmentLoadError = error.toString();
      });
    }
  }

  Future<void> _retryLoadExistingAttachments() async {
    if (_isSaving || _isLoadingExistingAttachments) return;

    setState(() {
      _isLoadingExistingAttachments = true;
      _attachmentLoadError = null;
    });

    await _loadExistingAttachments();
  }

  // Membuka lampiran lama tanpa menyediakan tombol download.
  // File disimpan sementara di cache aplikasi agar dapat dibuka.
  Future<void> _openExistingAttachment(
    Map<String, dynamic> attachment,
  ) async {
    if (_isSaving) return;

    final attachmentId = attachment['attachment_id'].toString();

    if (_openingExistingAttachmentIds.contains(attachmentId)) return;

    setState(() {
      _openingExistingAttachmentIds.add(attachmentId);
    });

    try {
      final result = await widget.controller.downloadTaskAttachment(
        taskId: widget.task!.id,
        attachmentId: attachmentId,
      );

      if (!mounted) return;

      if (result['success'] != true) {
        throw Exception(
          result['message'] ?? 'Gagal mengambil file lampiran.',
        );
      }

      final data = result['data'];

      if (data is! List<int>) {
        throw Exception('Data file lampiran tidak valid.');
      }

      final fileName =
          attachment['file_name']?.toString() ?? 'lampiran';

      final extension = fileName.contains('.')
          ? fileName.split('.').last.toLowerCase()
          : 'file';

      final safeExtension =
          ['pdf', 'png', 'jpg', 'jpeg'].contains(extension)
              ? extension
              : 'file';

      final directory = await getTemporaryDirectory();

      final filePath =
          '${directory.path}/moodesk_attachment_$attachmentId.$safeExtension';

      final localFile = File(filePath);

      await localFile.writeAsBytes(data, flush: true);

      if (!mounted) return;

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
          _openingExistingAttachmentIds.remove(attachmentId);
        });
      }
    }
  }

  // Menandai lampiran lama yang ingin dihapus.
  // Penghapusan sebenarnya dilakukan saat Simpan Perubahan.
  Future<void> _removeExistingAttachment(
    Map<String, dynamic> attachment,
  ) async {
    if (_isSaving) return;

    final fileName =
        attachment['file_name']?.toString() ?? 'Lampiran';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus lampiran?'),
          content: Text(
            'Lampiran "$fileName" akan dihapus ketika perubahan tugas disimpan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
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

    final attachmentId = attachment['attachment_id'].toString();

    setState(() {
      _existingAttachments.removeWhere(
        (item) => item['attachment_id'].toString() == attachmentId,
      );

      if (!_pendingDeletionAttachmentIds.contains(attachmentId)) {
        _pendingDeletionAttachmentIds.add(attachmentId);
      }
    });
  }

  // Tampilan satu lampiran yang sudah tersimpan.
  Widget _buildExistingAttachmentTile(
    Map<String, dynamic> attachment,
    ColorScheme colors,
  ) {
    final fileName =
        attachment['file_name']?.toString() ?? 'Lampiran';

    final extension = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';

    final fileSize = int.tryParse(
          attachment['file_size']?.toString() ?? '0',
        ) ??
        0;

    final isPdf = extension == 'pdf';

    final attachmentId = attachment['attachment_id'].toString();

    final isOpening =
        _openingExistingAttachmentIds.contains(attachmentId);

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPdf
                ? Icons.picture_as_pdf_rounded
                : Icons.image_rounded,
            color: isPdf ? AppColors.red : AppColors.primary,
            size: 26,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '${extension.toUpperCase()} • ${_formatFileSize(fileSize)} • Tersimpan',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Tombol buka lampiran lama.
          IconButton(
            onPressed: _isSaving || isOpening
                ? null
                : () => _openExistingAttachment(attachment),
            icon: isOpening
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.open_in_new_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
            tooltip: 'Buka lampiran',
          ),

          // Tombol hapus lampiran lama.
          IconButton(
            onPressed: _isSaving || isOpening
                ? null
                : () => _removeExistingAttachment(attachment),
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.red,
            ),
            tooltip: 'Hapus lampiran',
          ),
        ],
      ),
    );
  }

  // Memilih lampiran baru.
  Future<void> _pickAttachments() async {
    if (_isSaving) return;

    if (_isEditing &&
        (_isLoadingExistingAttachments || _attachmentLoadError != null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lampiran lama belum berhasil dimuat. Coba muat ulang dahulu.',
          ),
        ),
      );
      return;
    }

    final remaining = _maxAttachmentCount -
        _existingAttachments.length -
        _selectedAttachments.length;

    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maksimal 10 file lampiran.'),
        ),
      );
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
        allowMultiple: true,
        withData: true,
      );

      if (!mounted || result == null) return;

      if (result.files.length > remaining) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kamu hanya bisa menambahkan $remaining file lagi.',
            ),
          ),
        );
        return;
      }

      final invalidFile = result.files.where((file) {
        final extension = (file.extension ?? '').toLowerCase();

        return !['pdf', 'png', 'jpg', 'jpeg'].contains(extension) ||
            file.size > _maxAttachmentSize ||
            file.bytes == null;
      }).firstOrNull;

      if (invalidFile != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'File ${invalidFile.name} tidak valid atau melebihi 10 MB.',
            ),
          ),
        );
        return;
      }

      setState(() {
        _selectedAttachments.addAll(result.files);
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka pemilih file.'),
        ),
      );
    }
  }

  // Menghapus file baru yang belum diunggah.
  void _removeAttachment(int index) {
    setState(() {
      _selectedAttachments.removeAt(index);
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // =====================================
  // INPUT DECORATION
  // =====================================

  InputDecoration _inputDecoration(
    BuildContext context, {
    String? hint,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: colors.onSurfaceVariant.withOpacity(0.7),
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: colors.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: colors.error,
          width: 1.5,
        ),
      ),
    );
  }

// =====================================
// DEADLINE
// =====================================

// Memilih tanggal deadline.
Future<void> _selectDeadline() async {
  final selected = await showDatePicker(
    context: context,
    initialDate: _deadline,
    firstDate: DateTime.now().subtract(
      const Duration(days: 365),
    ),
    lastDate: DateTime.now().add(
      const Duration(days: 730),
    ),
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
              ),
        ),
        child: child!,
      );
    },
  );

  if (selected != null && mounted) {
    setState(() {
      _deadline = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _deadline.hour,
        _deadline.minute,
      );
    });
  }
}

// Memilih jam deadline.
Future<void> _selectDeadlineTime() async {
  final selected = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(_deadline),
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.primary,
              ),
        ),
        child: child!,
      );
    },
  );

  if (selected != null && mounted) {
    setState(() {
      _deadline = DateTime(
        _deadline.year,
        _deadline.month,
        _deadline.day,
        selected.hour,
        selected.minute,
      );
    });
  }
}

// Format jam menjadi HH:mm.
String _formatDeadlineTime(DateTime deadline) {
  final hour = deadline.hour.toString().padLeft(2, '0');
  final minute = deadline.minute.toString().padLeft(2, '0');

  return '$hour:$minute';
}

  // =====================================
  // SAVE TASK
  // =====================================

  Future<void> _save() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isEditing &&
        (_isLoadingExistingAttachments || _attachmentLoadError != null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pastikan daftar lampiran lama sudah berhasil dimuat sebelum menyimpan.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Saat edit, gunakan ID tugas lama.
      // Saat tambah, buat tugas hanya satu kali.
      if (_isEditing) {
        final oldTask = widget.task!;

        final updatedTask = Task(
          id: oldTask.id,
          title: _titleController.text.trim(),
          subject: _subjectController.text.trim().isEmpty
              ? 'Umum'
              : _subjectController.text.trim(),
          description: _descriptionController.text.trim(),
          deadline: _deadline,
          isImportant: _isImportant,
          complexity: _complexity,
          energyNeeded: _energyNeeded,
          isDone: oldTask.isDone,
        );

        // Simpan perubahan tugas ke backend terlebih dahulu.
        final updateResult = await widget.controller.updateTask(
          updatedTask,
        );

        if (!mounted) return;

        // Jika backend gagal, jangan lanjutkan proses lampiran.
        if (updateResult['success'] != true) {
          setState(() {
            _isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                updateResult['message'] ??
                    'Gagal memperbarui tugas.',
              ),
            ),
          );

          return;
        }

        _createdTaskId = oldTask.id;
      } else if (_createdTaskId == null) {
        final result = await widget.controller.createTask(
          title: _titleController.text.trim(),
          subject: _subjectController.text.trim().isEmpty
              ? 'Umum'
              : _subjectController.text.trim(),
          description: _descriptionController.text.trim(),
          deadline: _deadline,
          isImportant: _isImportant,
          complexity: _complexity,
          energyNeeded: _energyNeeded,
        );

        if (!mounted) return;

        if (result['success'] != true) {
          setState(() {
            _isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Gagal menyimpan tugas.',
              ),
            ),
          );
          return;
        }

        final savedTask = result['data'] as Task;
        _createdTaskId = savedTask.id;
      }

      final taskId = _createdTaskId!;

      // Hapus lampiran lama yang sudah ditandai pengguna.
      for (final attachmentId
          in List<String>.from(_pendingDeletionAttachmentIds)) {
        final deleteResult =
            await widget.controller.deleteTaskAttachment(
          taskId: taskId,
          attachmentId: attachmentId,
        );

        if (!mounted) return;

        if (deleteResult['success'] != true) {
          setState(() {
            _isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menghapus lampiran. '
                '${deleteResult['message'] ?? 'Silakan coba lagi.'}',
              ),
            ),
          );
          return;
        }

        _pendingDeletionAttachmentIds.remove(attachmentId);
      }

      // Upload file baru setelah penghapusan lampiran lama berhasil.
      if (_selectedAttachments.isNotEmpty) {
        final uploadResult =
            await widget.controller.uploadTaskAttachments(
          taskId: taskId,
          files: _selectedAttachments,
        );

        if (!mounted) return;

        if (uploadResult['success'] != true) {
          setState(() {
            _isSaving = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Data tugas tersimpan, tetapi lampiran baru gagal diunggah. '
                '${uploadResult['message'] ?? 'Silakan coba lagi.'}',
              ),
            ),
          );
          return;
        }
      }

            // Perbarui rekomendasi prioritas setelah tugas tersimpan.
      await widget.controller.loadPriorities();

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terjadi kesalahan saat menyimpan tugas atau lampiran: $error',
          ),
        ),
      );
    }
  }

  // =====================================
  // BUILD SCREEN
  // =====================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Tugas' : 'Tambah Tugas'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: colors.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              // INTRODUCTION
              Text(
                'Lengkapi detail tugasmu supaya Moodesk bisa membantu menentukan prioritas.',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              // =================================
              // CARD DETAIL TUGAS
              // =================================

              _SectionCard(
                icon: Icons.assignment_outlined,
                title: 'Detail Tugas',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FieldLabel('Nama tugas *'),
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      scrollPadding: const EdgeInsets.only(bottom: 120),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                      ),
                      decoration: _inputDecoration(
                        context,
                        hint: 'Contoh: Menyelesaikan laporan...',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama tugas harus diisi.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 17),

                    _FieldLabel('Mata kuliah / kategori'),
                    TextFormField(
                      controller: _subjectController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      scrollPadding: const EdgeInsets.only(bottom: 120),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                      ),
                      decoration: _inputDecoration(
                        context,
                        hint: 'Contoh: Pemrograman Mobile',
                      ),
                    ),

                    const SizedBox(height: 17),

                    _FieldLabel('Deskripsi (opsional)'),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      minLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                      ),
                      scrollPadding: const EdgeInsets.only(bottom: 120),
                      decoration: _inputDecoration(
                        context,
                        hint: 'Tambahkan catatan singkat tentang tugas...',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =================================
              // CARD PENGATURAN PRIORITAS
              // =================================

              _SectionCard(
                icon: Icons.tune_rounded,
                title: 'Pengaturan Prioritas',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    _FieldLabel('Deadline *'),

                    Row(
                      children: [
                        // PILIH TANGGAL
                        Expanded(
                          child: InkWell(
                            onTap: _selectDeadline,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 62,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_month_rounded,
                                    color: AppColors.primary,
                                    size: 21,
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tanggal',
                                          style: TextStyle(
                                            color: colors.onSurfaceVariant,
                                            fontSize: 10,
                                          ),
                                        ),

                                        const SizedBox(height: 3),

                                        Text(
                                          formatShortDate(_deadline),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: colors.onSurface,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: colors.onSurfaceVariant,
                                    size: 19,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // PILIH JAM
                        Expanded(
                          child: InkWell(
                            onTap: _selectDeadlineTime,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 62,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    color: AppColors.primary,
                                    size: 21,
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Jam deadline',
                                          style: TextStyle(
                                            color: colors.onSurfaceVariant,
                                            fontSize: 10,
                                          ),
                                        ),

                                        const SizedBox(height: 3),

                                        Text(
                                          _formatDeadlineTime(_deadline),
                                          style: TextStyle(
                                            color: colors.onSurface,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: colors.onSurfaceVariant,
                                    size: 19,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    const SizedBox(height: 18),

                    // KOMPLEKSITAS DAN ENERGI
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _FieldLabel('Kompleksitas'),
                              DropdownButtonFormField<String>(
                                value: _complexity,
                                isExpanded: true,
                                decoration: _inputDecoration(context),
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                items: const [
                                  'Rendah',
                                  'Sedang',
                                  'Tinggi',
                                ].map((value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _complexity = value ?? 'Sedang';
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _FieldLabel('Energi dibutuhkan'),
                              DropdownButtonFormField<String>(
                                value: _energyNeeded,
                                isExpanded: true,
                                decoration: _inputDecoration(context),
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                items: const [
                                  'Rendah',
                                  'Sedang',
                                  'Tinggi',
                                ].map((value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _energyNeeded = value ?? 'Sedang';
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =================================
              // CARD LAMPIRAN HASIL TUGAS
              // =================================

              _SectionCard(
                icon: Icons.attach_file_rounded,
                title: 'Lampiran Hasil Tugas',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    const SizedBox(height: 8),

                    Text(
                      'PDF, PNG, JPG, atau JPEG • Maks. 10 MB per file',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // LAMPIRAN YANG SUDAH TERSIMPAN
                    if (_isEditing) ...[
                      Text(
                        'Lampiran tersimpan',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (_isLoadingExistingAttachments)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else if (_attachmentLoadError != null)
                        Column(
                          children: [
                            Text(
                              _attachmentLoadError!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.error,
                                fontSize: 12,
                              ),
                            ),

                            TextButton.icon(
                              onPressed: _isSaving
                                  ? null
                                  : _retryLoadExistingAttachments,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Muat Ulang'),
                            ),
                          ],
                        )
                      else if (_existingAttachments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Belum ada lampiran tersimpan.',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        ..._existingAttachments.map(
                          (attachment) => _buildExistingAttachmentTile(
                            attachment,
                            colors,
                          ),
                        ),

                      const SizedBox(height: 14),

                      Text(
                        'Tambah lampiran baru',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],

                    // FILE BARU YANG DIPILIH
                    if (_selectedAttachments.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: colors.outlineVariant,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 30,
                              color: colors.onSurfaceVariant,
                            ),

                            const SizedBox(height: 8),

                            Text(
                              _isEditing
                                  ? 'Belum ada file baru yang dipilih'
                                  : 'Belum ada file yang dipilih',
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...List.generate(
                        _selectedAttachments.length,
                        (index) {
                          final file = _selectedAttachments[index];

                          final extension =
                              (file.extension ?? '').toLowerCase();

                          final fileIcon = extension == 'pdf'
                              ? Icons.picture_as_pdf_rounded
                              : Icons.image_rounded;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 9),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: colors.outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  fileIcon,
                                  color: AppColors.primary,
                                  size: 26,
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        file.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: colors.onSurface,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),

                                      const SizedBox(height: 3),

                                      Text(
                                        _formatFileSize(file.size),
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () => _removeAttachment(index),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 19,
                                  ),
                                  color: colors.onSurfaceVariant,
                                  tooltip: 'Hapus file baru',
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 5),

                    OutlinedButton.icon(
                      onPressed: _isSaving ||
                              (_isEditing &&
                                  (_isLoadingExistingAttachments ||
                                      _attachmentLoadError != null)) ||
                              (_existingAttachments.length +
                                      _selectedAttachments.length >=
                                  _maxAttachmentCount)
                          ? null
                          : _pickAttachments,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(
                        _selectedAttachments.isEmpty
                            ? 'Pilih File'
                            : 'Tambah File Lain',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(
                          color: colors.outlineVariant,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${_existingAttachments.length + _selectedAttachments.length}/$_maxAttachmentCount file tersimpan/dipilih',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =================================
              // TUGAS PENTING
              // =================================

              _ImportantTaskCard(
                value: _isImportant,
                onChanged: (value) {
                  setState(() {
                    _isImportant = value;
                  });
                },
              ),

              const SizedBox(height: 22),

              // =================================
              // SAVE BUTTON
              // =================================

              PrimaryButton(
                label: _isSaving
                    ? 'Menyimpan...'
                    : (!_isEditing && _createdTaskId != null
                        ? 'Coba Upload Lagi'
                        : (_isEditing ? 'Simpan Perubahan' : 'Simpan Tugas')),
                icon: Icons.check_rounded,
                onPressed: _isSaving ||
                        (_isEditing &&
                            (_isLoadingExistingAttachments ||
                                _attachmentLoadError != null))
                    ? null
                    : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================
// SECTION CARD
// =====================================

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withOpacity(0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),

              const SizedBox(width: 11),

              Text(
                title,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          child,
        ],
      ),
    );
  }
}

// =====================================
// IMPORTANT TASK CARD
// =====================================

class _ImportantTaskCard extends StatelessWidget {
  const _ImportantTaskCard({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: value ? AppColors.primary.withOpacity(0.07) : colors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: value
              ? AppColors.primary.withOpacity(0.30)
              : colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tugas Penting',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  'Tugas dengan dampak atau nilai penting.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// =====================================
// FIELD LABEL
// =====================================

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: colors.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
