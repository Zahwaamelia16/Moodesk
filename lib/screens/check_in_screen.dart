import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../widgets/moodesk_widgets.dart';
import 'main_shell.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key, required this.controller, this.isInitial = false});

  final MoodeskController controller;
  final bool isInitial;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  String? _selectedMood;
  String? _selectedEnergy;

  final List<_MoodOption> _moods = const [
    _MoodOption(label: 'Semangat', emoji: '😄', description: 'Siap menjalani aktivitas'),
    _MoodOption(label: 'Biasa aja', emoji: '😐', description: 'Menjalani hari seperti biasa'),
    _MoodOption(label: 'Kesal', emoji: '😣', description: 'Perlu waktu untuk rehat'),
  ];

  final List<_EnergyOption> _energies = const [
    _EnergyOption(label: 'Rendah', description: 'Pilih tugas yang lebih ringan', icon: Icons.battery_1_bar_rounded),
    _EnergyOption(label: 'Sedang', description: 'Cukup untuk beberapa tugas', icon: Icons.battery_4_bar_rounded),
    _EnergyOption(label: 'Tinggi', description: 'Siap untuk tugas menantang', icon: Icons.battery_full_rounded),
  ];

  void _continue() {
    if (_selectedMood == null || _selectedEnergy == null) return;
    widget.controller.saveCheckIn(mood: _selectedMood!, energy: _selectedEnergy!);
    if (widget.isInitial) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainShell(controller: widget.controller)),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  MoodeskMark(size: 34),
                  SizedBox(width: 10),
                  Text('Moodesk', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.ink)),
                ],
              ),
              const SizedBox(height: 29),
              Text('Gimana keadaanmu\nhari ini?', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 27, height: 1.15)),
              const SizedBox(height: 9),
              const Text('Yuk, kenali kondisi dirimu sebelum menentukan tugas.', style: TextStyle(color: AppColors.muted, height: 1.45)),
              const SizedBox(height: 28),
              const _StepLabel(number: '01', title: 'MOOD CHECK-IN'),
              const SizedBox(height: 10),
              const Text('Lagi ngerasa gimana?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 12),
              Row(
                children: _moods.map((mood) {
                  final selected = _selectedMood == mood.label;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedMood = mood.label),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        margin: EdgeInsets.only(right: mood == _moods.last ? 0 : 9),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.8 : 1),
                          boxShadow: selected ? [BoxShadow(color: AppColors.primary.withOpacity(0.10), blurRadius: 15, offset: const Offset(0, 5))] : null,
                        ),
                        child: Column(
                          children: [
                            Text(mood.emoji, style: const TextStyle(fontSize: 30)),
                            const SizedBox(height: 8),
                            Text(mood.label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.ink, fontWeight: selected ? FontWeight.w800 : FontWeight.w700)),
                            const SizedBox(height: 5),
                            Text(mood.description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 8, color: AppColors.muted, height: 1.3)),
                            const SizedBox(height: 7),
                            Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, size: 16, color: selected ? AppColors.primary : const Color(0xFFD4DCEB)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 27),
              const _StepLabel(number: '02', title: 'ENERGY CHECK-IN'),
              const SizedBox(height: 10),
              const Text('Seberapa banyak energimu?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 12),
              ..._energies.map((energy) {
                final selected = _selectedEnergy == energy.label;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEnergy = energy.label),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.6 : 1),
                    ),
                    child: Row(
                      children: [
                        Icon(energy.icon, color: selected ? AppColors.primary : AppColors.muted, size: 25),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(energy.label, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 13)),
                              const SizedBox(height: 3),
                              Text(energy.description, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                            ],
                          ),
                        ),
                        Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.primary : const Color(0xFFD4DCEB), size: 20),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Lihat Rekomendasi', icon: Icons.arrow_forward_rounded, onPressed: _selectedMood != null && _selectedEnergy != null ? _continue : null),
              const SizedBox(height: 10),
              const Center(child: Text('Jawabanmu digunakan untuk menyesuaikan saran tugas hari ini.', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.muted))),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodOption {
  const _MoodOption({required this.label, required this.emoji, required this.description});
  final String label;
  final String emoji;
  final String description;
}

class _EnergyOption {
  const _EnergyOption({required this.label, required this.description, required this.icon});
  final String label;
  final String description;
  final IconData icon;
}

class _StepLabel extends StatelessWidget {
  const _StepLabel({required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 25,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(7)),
          child: Text(number, style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(color: AppColors.muted, letterSpacing: 1.1, fontSize: 9, fontWeight: FontWeight.w900)),
      ],
    );
  }
}
