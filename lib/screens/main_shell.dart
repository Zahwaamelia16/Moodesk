import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import 'check_in_screen.dart';
import 'home_screen.dart';
import 'priority_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'tasks_screen.dart';
import '../widgets/moodesk_widgets.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.controller});

  final MoodeskController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _openCheckIn() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckInScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            controller: widget.controller,
            onOpenTasks: () => setState(() => _selectedIndex = 1),
            onOpenProgress: () => setState(() => _selectedIndex = 3),
            onCheckIn: _openCheckIn,
          ),
          TasksScreen(controller: widget.controller),
          PriorityScreen(controller: widget.controller),
          ProgressScreen(controller: widget.controller),
          ProfileScreen(controller: widget.controller, onCheckIn: _openCheckIn),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.blueSoft,
        elevation: 0,
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist_rounded), label: 'Tugas'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), selectedIcon: Icon(Icons.tune_rounded), label: 'Prioritas'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart_rounded), label: 'Progres'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}
