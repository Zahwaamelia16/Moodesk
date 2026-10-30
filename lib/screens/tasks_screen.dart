import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';
import 'task_form_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.controller});
  final MoodeskController controller;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'Semua';
  String _keyword = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm([Task? task]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TaskFormScreen(controller: widget.controller, task: task)),
    );
  }

  Future<void> _confirmDelete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${task.title}" akan dihapus dari daftar demo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed == true) widget.controller.deleteTask(task.id);
  }

  List<Task> _filteredTasks(List<Task> tasks) {
    return tasks.where((task) {
      final matchesKeyword = task.title.toLowerCase().contains(_keyword) || task.subject.toLowerCase().contains(_keyword);
      final matchesFilter = switch (_filter) {
        'Belum Selesai' => !task.isDone && !task.isOverdue,
        'Selesai' => task.isDone,
        'Terlewat' => task.isOverdue,
        _ => true,
      };
      return matchesKeyword && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final visibleTasks = _filteredTasks(widget.controller.tasks);
        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  children: [
                    const PageHeading(title: 'Tugasmu', subtitle: 'Semua yang perlu kamu selesaikan, ada di sini.'),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _keyword = value.trim().toLowerCase()),
                      decoration: const InputDecoration(
                        hintText: 'Cari nama tugas...',
                        hintStyle: TextStyle(color: AppColors.muted, fontSize: 12),
                        prefixIcon: Icon(Icons.search_rounded, color: AppColors.muted),
                        suffixIcon: Icon(Icons.tune_rounded, color: AppColors.muted, size: 19),
                      ),
                    ),
                    const SizedBox(height: 13),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['Semua', 'Belum Selesai', 'Selesai', 'Terlewat'].map((filter) {
                          final selected = _filter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 7),
                            child: ChoiceChip(
                              label: Text(filter),
                              selected: selected,
                              onSelected: (_) => setState(() => _filter = filter),
                              showCheckmark: false,
                              labelStyle: TextStyle(color: selected ? Colors.white : AppColors.muted, fontWeight: FontWeight.w700, fontSize: 10),
                              backgroundColor: Colors.white,
                              selectedColor: AppColors.primary,
                              side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(label: 'Tambah Tugas', icon: Icons.add_rounded, onPressed: () => _openForm()),
                    const SizedBox(height: 19),
                    Row(
                      children: [
                        Text('${visibleTasks.length} tugas', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.ink)),
                        const Spacer(),
                        Text('${widget.controller.completedCount} selesai', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 11),
                    if (visibleTasks.isEmpty)
                      const SoftCard(child: EmptyState(title: 'Tugas tidak ditemukan', description: 'Coba ubah kata kunci atau filter yang kamu pilih.'))
                    else
                      ...visibleTasks.map((task) => TaskListTile(
                        task: task,
                        onToggle: () => widget.controller.toggleTask(task.id),
                        onEdit: () => _openForm(task),
                        onDelete: () => _confirmDelete(task),
                      )),
                    const SizedBox(height: 5),
                    const Center(child: Text('Data pada halaman ini masih berupa contoh (dummy).', style: TextStyle(fontSize: 9, color: AppColors.muted))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
