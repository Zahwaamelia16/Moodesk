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

  static const List<_MoodOption> _moods = [
    _MoodOption(
      label: 'Semangat',
      assetPath: 'assets/images/mood_happy.png',
      description: 'Senang dengarnya. Jaga ritmemu!',
    ),
    _MoodOption(
      label: 'Biasa aja',
      assetPath: 'assets/images/mood_neutral.png',
      description: 'Jalani dengan ritmemu sendiri.',
    ),
    _MoodOption(
      label: 'Kesal',
      assetPath: 'assets/images/mood_frustrated.png',
      description: 'Pelan-pelan juga nggak apa-apa.',
    ),
  ];

  static const List<_EnergyOption> _energies = [
    _EnergyOption(
      label: 'Rendah',
      description: 'Pilih tugas yang lebih ringan.',
      level: 1,
    ),
    _EnergyOption(
      label: 'Sedang',
      description: 'Cukup untuk beberapa tugas.',
      level: 2,
    ),
    _EnergyOption(
      label: 'Tinggi',
      description: 'Siap untuk tugas menantang.',
      level: 3,
    ),
  ];

  void _selectMood(String mood) {
    setState(() => _selectedMood = mood);
  }

  void _selectEnergy(String energy) {
    setState(() => _selectedEnergy = energy);
  }

  void _continue() {
    if (_selectedMood == null || _selectedEnergy == null) return;

    widget.controller.saveCheckIn(
      mood: _selectedMood!,
      energy: _selectedEnergy!,
    );

    if (widget.isInitial) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainShell(controller: widget.controller),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _selectedMood != null && _selectedEnergy != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  MoodeskMark(size: 40),
                  SizedBox(width: 9),
                  Text(
                    'Moodesk',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const Text(
                'Gimana keadaanmu\nhari ini?',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 25,
                  height: 1.16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.65,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Yuk, kenali kondisi dirimu sebelum menentukan tugas.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.45,
                  letterSpacing: 0.05,
                ),
              ),
              const SizedBox(height: 31),
              const _StepLabel(number: '01', title: 'MOOD CHECK-IN'),
              const SizedBox(height: 11),
              const Text(
                'Lagi ngerasa gimana?',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < _moods.length; index++) ...[
                    Expanded(
                      child: _MoodChoiceCard(
                        option: _moods[index],
                        selected: _selectedMood == _moods[index].label,
                        onTap: () => _selectMood(_moods[index].label),
                      ),
                    ),
                    if (index != _moods.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 27),
              const _StepLabel(number: '02', title: 'ENERGY CHECK-IN'),
              const SizedBox(height: 11),
              const Text(
                'Seberapa banyak energimu?',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 13),
              for (final energy in _energies) ...[
                _EnergyChoiceCard(
                  option: energy,
                  selected: _selectedEnergy == energy.label,
                  onTap: () => _selectEnergy(energy.label),
                ),
                const SizedBox(height: 9),
              ],
              const SizedBox(height: 13),
              _CheckInButton(
                enabled: canContinue,
                onTap: canContinue ? _continue : null,
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Jawabanmu digunakan untuk menyesuaikan saran tugas hari ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodOption {
  const _MoodOption({
    required this.label,
    required this.assetPath,
    required this.description,
  });

  final String label;
  final String assetPath;
  final String description;
}

class _EnergyOption {
  const _EnergyOption({
    required this.label,
    required this.description,
    required this.level,
  });

  final String label;
  final String description;
  final int level;
}

class _MoodChoiceCard extends StatelessWidget {
  const _MoodChoiceCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _MoodOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Mood ${option.label}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 230),
          curve: Curves.easeOutCubic,
          height: 145,
          padding: const EdgeInsets.fromLTRB(7, 10, 7, 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.10),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  AnimatedScale(
                    scale: selected ? 1.08 : 0.96,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.elasticOut,
                    child: Image.asset(
                      option.assetPath,
                      width: 67,
                      height: 67,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.sentiment_satisfied_alt_rounded,
                          color: AppColors.primary,
                          size: 55,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: Center(
                      child: Text(
                        option.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 8.2,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 190),
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 19,
                    height: 19,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnergyChoiceCard extends StatelessWidget {
  const _EnergyChoiceCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _EnergyOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Energi ${option.label}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 210),
          curve: Curves.easeOutCubic,
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.blueSoft : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: _EnergyBarsIcon(
                  level: option.level,
                  selected: selected,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      option.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.radioBorder,
                    width: selected ? 1.8 : 1.7,
                  ),
                  color: Colors.white,
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 170),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnergyBarsIcon extends StatelessWidget {
  const _EnergyBarsIcon({required this.level, required this.selected});

  final int level;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    const heights = [8.0, 13.0, 18.0];
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFE4EEFF) : const Color(0xFFF0F3F8),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var index = 0; index < heights.length; index++) ...[
              AnimatedContainer(
                duration: Duration(milliseconds: 170 + (index * 45)),
                curve: Curves.easeOutCubic,
                width: 5,
                height: heights[index],
                decoration: BoxDecoration(
                  color: index < level
                      ? AppColors.primary
                      : AppColors.energyInactive,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
              if (index != heights.length - 1) const SizedBox(width: 3),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckInButton extends StatelessWidget {
  const _CheckInButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: 53,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: enabled
            ? const LinearGradient(
                colors: [AppColors.buttonStart, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: enabled ? null : AppColors.buttonDisabled,
        borderRadius: BorderRadius.circular(16),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.20),
                  blurRadius: 15,
                  offset: const Offset(0, 7),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: enabled ? Colors.white : AppColors.disabledText,
              ),
              const SizedBox(width: 10),
              Text(
                'Lihat Rekomendasi',
                style: TextStyle(
                  color: enabled ? Colors.white : AppColors.disabledText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
          decoration: BoxDecoration(
            color: AppColors.blueSoft,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.muted,
            letterSpacing: 1.35,
            fontSize: 8.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
