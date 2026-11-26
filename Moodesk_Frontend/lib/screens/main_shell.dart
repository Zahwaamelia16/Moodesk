import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../widgets/moodesk_widgets.dart';

import 'check_in_screen.dart';
import 'home_screen.dart';
import 'priority_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'tasks_screen.dart';
import 'task_detail_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
  });

  final MoodeskController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.loadTasks();
    widget.controller.loadProfile();
    widget.controller.loadLatestCheckIn();
    widget.controller.loadPriorities();
  }

  void _openCheckIn() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckInScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            controller: widget.controller,

            // Membuka daftar seluruh tugas.
            onOpenTasks: () {
              setState(() => _selectedIndex = 1);
            },

            // Membuka detail tugas yang dipilih dari Homepage.
            onOpenTaskDetail: (task) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TaskDetailScreen(
                    controller: widget.controller,
                    task: task,
                  ),
                ),
              );
            },

            onOpenProgress: () {
              setState(() => _selectedIndex = 3);
            },

            onCheckIn: _openCheckIn,
          ),
          TasksScreen(
            controller: widget.controller,
          ),
          PriorityScreen(
            controller: widget.controller,
          ),
          ProgressScreen(
            controller: widget.controller,
          ),
          ProfileScreen(
            controller: widget.controller,
            onCheckIn: _openCheckIn,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 73,
          backgroundColor: colors.surface,
          indicatorColor: isDark ? const Color(0xFF334155) : AppColors.blueSoft,
          elevation: 0,
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
            (states) {
              final selected = states.contains(WidgetState.selected);

              return TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              );
            },
          ),
          iconTheme: MaterialStateProperty.resolveWith<IconThemeData?>(
            (states) {
              final selected = states.contains(MaterialState.selected);

              return IconThemeData(
                  size: 23,
                  color: selected ? colors.primary : colors.onSurfaceVariant);
            },
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.checklist_outlined),
              selectedIcon: Icon(Icons.checklist_rounded),
              label: 'Tugas',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_rounded),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Prioritas',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Progres',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
