import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../services/task_service.dart';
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

  bool get _isEditing => widget.task != null;
  bool _isSaving = false;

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

    _deadline = task?.deadline ?? DateTime.now().add(const Duration(days: 1));

    _isImportant = task?.isImportant ?? true;
    _complexity = task?.complexity ?? 'Sedang';
    _energyNeeded = task?.energyNeeded ?? 'Sedang';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // =========================
  // INPUT DECORATION
  // =========================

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

  // =========================
  // DEADLINE
  // =========================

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

    if (selected != null) {
      setState(() {
        _deadline = DateTime(
          selected.year,
          selected.month,
          selected.day,
          23,
          59,
        );
      });
    }
  }

  // =========================
  // SAVE TASK
  // =========================

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final oldTask = widget.task;

    final subject = _subjectController.text.trim().isEmpty
        ? 'Umum'
        : _subjectController.text.trim();

    try {
      // Jika sedang edit, kirim PUT ke Backend.
      // Jika tambah tugas, kirim POST ke Backend.
      final result = _isEditing
          ? await TaskService.updateTask(
              id: oldTask!.id,
              title: _titleController.text.trim(),
              subject: subject,
              description: _descriptionController.text.trim(),
              deadline: _deadline,
              isImportant: _isImportant,
              complexity: _complexity,
              energyNeeded: _energyNeeded,
            )
          : await TaskService.createTask(
              title: _titleController.text.trim(),
              subject: subject,
              description: _descriptionController.text.trim(),
              deadline: _deadline,
              isImportant: _isImportant,
              complexity: _complexity,
              energyNeeded: _energyNeeded,
            );

      if (!mounted) return;

      // Periksa hasil dari Backend.
      if (result['success'] != true || result['data'] is! Task) {
        setState(() {
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ?? 'Gagal menyimpan tugas.',
            ),
          ),
        );

        return;
      }

      final savedTask = result['data'] as Task;

      // Perbarui data lokal setelah Backend berhasil.
      if (_isEditing) {
        widget.controller.updateTask(savedTask);
      } else {
        widget.controller.addTask(savedTask);
      }

      // Perbarui rekomendasi Prioritas dari Backend.
      await widget.controller.loadPriorities();

      if (!mounted) return;

      // Tutup form setelah penyimpanan berhasil.
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $error'),
        ),
      );
    }
  }

  // =========================
  // BUILD SCREEN
  // =========================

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

              // =========================
              // CARD DETAIL TUGAS
              // =========================

              _SectionCard(
                icon: Icons.assignment_outlined,
                title: 'Detail Tugas',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _FieldLabel('Nama tugas *'),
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
                    const _FieldLabel('Mata kuliah / kategori'),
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
                    const _FieldLabel('Deskripsi (opsional)'),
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

              // =========================
              // CARD PENGATURAN PRIORITAS
              // =========================

              _SectionCard(
                icon: Icons.tune_rounded,
                title: 'Pengaturan Prioritas',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _FieldLabel('Deadline *'),

                    InkWell(
                      onTap: _selectDeadline,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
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
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                formatShortDate(_deadline),
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // KOMPLEKSITAS DAN ENERGI
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _FieldLabel('Kompleksitas'),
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
                              const _FieldLabel('Energi dibutuhkan'),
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

              // =========================
              // TUGAS PENTING
              // =========================

              _ImportantTaskCard(
                value: _isImportant,
                onChanged: (value) {
                  setState(() {
                    _isImportant = value;
                  });
                },
              ),

              const SizedBox(height: 22),

              // =========================
              // SAVE BUTTON
              // =========================

              PrimaryButton(
                label: _isSaving
                    ? 'Menyimpan...'
                    : (_isEditing ? 'Simpan Perubahan' : 'Simpan Tugas'),
                icon: _isSaving
                    ? Icons.hourglass_top_rounded
                    : Icons.check_rounded,
                onPressed: _save,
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
