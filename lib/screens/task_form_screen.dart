
import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.controller, this.task});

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

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _subjectController = TextEditingController(text: task?.subject ?? '');
    _descriptionController = TextEditingController(text: task?.description ?? '');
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

  Future<void> _selectDeadline() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primary)), child: child!),
    );
    if (selected != null) {
      setState(() => _deadline = DateTime(selected.year, selected.month, selected.day, 23, 59));
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final oldTask = widget.task;
    final task = Task(
      id: oldTask?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      subject: _subjectController.text.trim().isEmpty ? 'Umum' : _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      deadline: _deadline,
      isImportant: _isImportant,
      complexity: _complexity,
      energyNeeded: _energyNeeded,
      isDone: oldTask?.isDone ?? false,
    );
    if (_isEditing) {
      widget.controller.updateTask(task);
    } else {
      widget.controller.addTask(task);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Tugas' : 'Tambah Tugas'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const Text('Lengkapi detail tugasmu supaya Moodesk bisa membantu menentukan prioritas.', style: TextStyle(color: AppColors.muted, height: 1.45, fontSize: 12)),
              const SizedBox(height: 20),
              _FieldLabel('Nama tugas *'),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Contoh: Menyelesaikan laporan praktikum'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Nama tugas harus diisi.' : null,
              ),
              const SizedBox(height: 16),
              _FieldLabel('Mata kuliah / kategori'),
              TextFormField(controller: _subjectController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(hintText: 'Contoh: Pemrograman Mobile')),
              const SizedBox(height: 16),
              _FieldLabel('Deskripsi (opsional)'),
              TextFormField(controller: _descriptionController, maxLines: 3, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'Tambahkan catatan singkat tentang tugas...')),
              const SizedBox(height: 16),
              _FieldLabel('Deadline *'),
              InkWell(
                onTap: _selectDeadline,
                borderRadius: BorderRadius.circular(15),
                child: InputDecorator(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_month_rounded, color: AppColors.primary), suffixIcon: Icon(Icons.keyboard_arrow_down_rounded)),
                  child: Text(formatShortDate(_deadline), style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 17),
              _FieldLabel('Kompleksitas tugas'),
              DropdownButtonFormField<String>(
                value: _complexity,
                decoration: const InputDecoration(),
                items: const ['Rendah', 'Sedang', 'Tinggi'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                onChanged: (value) => setState(() => _complexity = value ?? 'Sedang'),
              ),
              const SizedBox(height: 16),
              _FieldLabel('Perkiraan energi yang dibutuhkan'),
              DropdownButtonFormField<String>(
                value: _energyNeeded,
                decoration: const InputDecoration(),
                items: const ['Rendah', 'Sedang', 'Tinggi'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                onChanged: (value) => setState(() => _energyNeeded = value ?? 'Sedang'),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
                child: SwitchListTile(
                  value: _isImportant,
                  onChanged: (value) => setState(() => _isImportant = value),
                  activeColor: AppColors.primary,
                  title: const Text('Tugas penting', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.ink)),
                  subtitle: const Text('Tandai jika tugas ini memiliki dampak atau nilai penting.', style: TextStyle(fontSize: 10, color: AppColors.muted)),
                ),
              ),
              const SizedBox(height: 23),
              PrimaryButton(label: _isEditing ? 'Simpan Perubahan' : 'Simpan Tugas', icon: Icons.check_rounded, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.ink, fontWeight: FontWeight.w800)),
    );
  }
}
