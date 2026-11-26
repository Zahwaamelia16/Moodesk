
import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../models/task.dart';
import '../widgets/moodesk_widgets.dart';
import 'task_form_screen.dart';
import 'task_detail_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    required this.controller,
  });

  final MoodeskController controller;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _filter = 'Semua';
  String _keyword = '';

  static const List<String> _filters = [
    'Semua',
    'Belum Selesai',
    'Selesai',
    'Terlewat',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // =========================================
  // OPEN TASK FORM
  // =========================================

  Future<void> _openForm([Task? task]) async {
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
  // Menghapus tugas melalui backend
  // =========================================

  Future<void> _confirmDelete(Task task) async {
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
          'Tugas "${task.title}" akan dihapus dari daftar demo.',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.muted,
            height: 1.5,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: AppColors.muted,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    // Kirim permintaan penghapusan ke backend.
    final result = await widget.controller.deleteTask(task.id);

    if (!mounted) return;

    // Tampilkan hasil penghapusan.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['success'] == true
              ? 'Tugas berhasil dihapus.'
              : result['message']?.toString() ??
                  'Gagal menghapus tugas.',
        ),
      ),
    );
  }

  // =========================================
  // FILTER TASKS
  // =========================================

  List<Task> _filteredTasks(List<Task> tasks) {
    return tasks.where((task) {
      final matchesKeyword =
          task.title.toLowerCase().contains(_keyword) ||
          task.subject.toLowerCase().contains(_keyword);

      final matchesFilter = switch (_filter) {
        'Belum Selesai' => !task.isDone && !task.isOverdue,
        'Selesai' => task.isDone,
        'Terlewat' => task.isOverdue,
        _ => true,
      };

      return matchesKeyword && matchesFilter;
    }).toList();
  }

  // =========================================
  // CLEAR SEARCH
  // =========================================

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _keyword = '';
    });
  }

  // =========================================
  // MAIN BUILD
  // =========================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        final searchFillColor =
            isDark ? colors.surfaceContainerHighest : Colors.white;
        final searchTextColor =
            isDark ? colors.onSurface : AppColors.ink;
        final searchHintColor =
            isDark ? colors.onSurfaceVariant : AppColors.muted;
        final searchBorderColor =
            isDark ? colors.outlineVariant : AppColors.border;

        final visibleTasks = _filteredTasks(
          widget.controller.tasks,
        );

        return SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              // PAGE HEADING
              const PageHeading(
                title: 'Daftar Tugas',
                subtitle:
                    'Atur dan pantau semua tugas yang perlu kamu selesaikan.',
              ),

              const SizedBox(height: 23),

              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _keyword = value.trim().toLowerCase();
                  });
                },
                textInputAction: TextInputAction.search,
                cursorColor: colors.primary,
                style: TextStyle(
                  color: searchTextColor,
                  fontSize: 12,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau mata kuliah...',
                  hintStyle: TextStyle(
                    color: searchHintColor,
                    fontSize: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.primary,
                    size: 21,
                  ),
                  suffixIcon: _keyword.isNotEmpty
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: Icon(
                            Icons.close_rounded,
                            color: searchHintColor,
                            size: 19,
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: searchFillColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: searchBorderColor,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: colors.primary,
                      width: 1.3,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 21),

              // FILTER SECTION
              const _SmallSectionLabel(
                title: 'Status tugas',
                icon: Icons.filter_list_rounded,
              ),

              const SizedBox(height: 11),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _filters.map((filter) {
                    final selected = _filter == filter;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _filter = filter;
                          });
                        },
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppColors.muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                        backgroundColor: Colors.white,
                        selectedColor: AppColors.primary,
                        side: BorderSide(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // ADD TASK BUTTON
              PrimaryButton(
                label: 'Tambah Tugas',
                icon: Icons.add_rounded,
                onPressed: () => _openForm(),
              ),

              const SizedBox(height: 23),

              // TASK LIST HEADING
              Row(
                children: [
                  const Text(
                    'Semua aktivitas',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${visibleTasks.length} tugas',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              // TASK LIST
              if (visibleTasks.isEmpty)
                const SoftCard(
                  child: EmptyState(
                    title: 'Tugas tidak ditemukan',
                    description:
                        'Coba ubah kata kunci atau filter yang kamu pilih.',
                  ),
                )
              else
                ...visibleTasks.map(
                  (task) => TaskListTile(
                    task: task,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(
                            controller: widget.controller,
                            task: task,
                          ),
                        ),
                      );
                    },
                    onToggle: () => widget.controller.toggleTask(task.id),
                    onEdit: () => _openForm(task),
                    onDelete: () => _confirmDelete(task),
                  ),
                ),

              const SizedBox(height: 15),

              // FOOTNOTE
              Center(
                child: Text(
                  'Data pada halaman ini masih berupa contoh (dummy).',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.muted.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =============================================
// SMALL SECTION LABEL
// =============================================

class _SmallSectionLabel extends StatelessWidget {
  const _SmallSectionLabel({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: AppColors.primary,
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
