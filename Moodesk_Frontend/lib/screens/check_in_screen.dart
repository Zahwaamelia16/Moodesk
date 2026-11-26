import 'package:flutter/material.dart';
import '../services/check_in_service.dart';

import '../core/moodesk_controller.dart';
import '../widgets/moodesk_widgets.dart';
import 'main_shell.dart';

// =====================================================
// MOODESK TYPOGRAPHY
// Acuan ukuran font untuk halaman Check-in
// =====================================================

class _MoodeskTypography {
  static const double brand = 19;
  static const double pageTitle = 29;
  static const double body = 14;
  static const double sectionTitle = 17;
  static const double moodTitle = 13;
  static const double moodDescription = 10;
  static const double energyTitle = 14;
  static const double energyDescription = 12;
  static const double button = 15;
  static const double caption = 11;
}

// =====================================================
// CHECK-IN SCREEN
// =====================================================

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({
    super.key,
    required this.controller,
    this.isInitial = false,
  });

  final MoodeskController controller;
  final bool isInitial;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  String? _selectedMood;
  String? _selectedEnergy;
  bool _isLoading = false;

  static const List<_MoodOption> _moods = [
    _MoodOption(
      label: 'Semangat',
      assetPath: 'assets/images/mood_happy.png',
      description: 'Senang dengarnya. Jaga moodmu!',
    ),
    _MoodOption(
      label: 'Biasa aja',
      assetPath: 'assets/images/mood_neutral.png',
      description: 'Jalani dengan moodmu sendiri',
    ),
    _MoodOption(
      label: 'Kesal',
      assetPath: 'assets/images/mood_frustrated.png',
      description: 'Pelan-pelan juga nggak apa-apa',
    ),
  ];

  static const List<_EnergyOption> _energies = [
    _EnergyOption(
      label: 'Rendah',
      description: 'Pilih tugas yang lebih ringan',
      level: 1,
    ),
    _EnergyOption(
      label: 'Sedang',
      description: 'Cukup untuk beberapa tugas',
      level: 2,
    ),
    _EnergyOption(
      label: 'Tinggi',
      description: 'Siap untuk tugas menantang',
      level: 3,
    ),
  ];

  void _selectMood(String mood) {
    setState(() {
      _selectedMood = mood;
    });
  }

  void _selectEnergy(String energy) {
    setState(() {
      _selectedEnergy = energy;
    });
  }

  Future<void> _continue() async {
    if (_selectedMood == null || _selectedEnergy == null) {
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Menyesuaikan penulisan mood dengan backend
    final mood = _selectedMood == 'Biasa aja'
        ? 'Biasa Aja'
        : _selectedMood!;

    final result = await CheckInService.createCheckIn(
      mood: mood,
      energyLevel: _selectedEnergy!,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Gagal menyimpan check-in.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Perbarui data check-in lokal.
widget.controller.saveCheckIn(
  mood: mood,
  energy: _selectedEnergy!,
);

// Ambil kembali check-in terbaru dari backend.
await widget.controller.loadLatestCheckIn();

// Perbarui rekomendasi prioritas dari backend.
await widget.controller.loadPriorities();

    ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(
      result['message']?.toString() ??
          'Check-in berhasil disimpan!',
    ),
    behavior: SnackBarBehavior.floating,
  ),
);

    if (widget.isInitial) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainShell(
            controller: widget.controller,
          ),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }


  // ===================================================
  // MAIN BUILD
  // ===================================================

  @override
  Widget build(BuildContext context) {
    final canContinue = _selectedMood != null && _selectedEnergy != null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(21, 18, 21, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // BRAND HEADER
              Row(
                children: [
                  // TOMBOL KEMBALI
                  if (!widget.isInitial) ...[
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 19,
                          color: MoodeskThemeColors.text(context),
                        ),
                        tooltip: 'Kembali',
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],

                  const MoodeskMark(size: 43),
                  const SizedBox(width: 5),

                  Text(
                    'Moodesk',
                    style: TextStyle(
                      color: MoodeskThemeColors.text(context),
                      fontSize: _MoodeskTypography.brand,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const Spacer(),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'Daily Check-in',
                      style: TextStyle(
                        color: AppColors.background,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 31),

              // MAIN HEADING
              Text(
                'Gimana keadaanmu\nhari ini?',
                style: TextStyle(
                  color: MoodeskThemeColors.text(context),
                  fontSize: _MoodeskTypography.pageTitle,
                  height: 1.17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Yuk, kenali kondisi dirimu sebelum menentukan tugas.',
                style: TextStyle(
                  color: MoodeskThemeColors.muted(context),
                  fontSize: _MoodeskTypography.body,
                  height: 1.55,
                  letterSpacing: -0.15,
                ),
              ),

              const SizedBox(height: 22),

              // MOOD SECTION
              const _StepLabel(
                title: 'Mood check-in',
                icon: Icons.mood_rounded,
              ),

              const SizedBox(height: 16),

              Text(
                'Lagi ngerasa gimana?',
                style: TextStyle(
                  color: MoodeskThemeColors.text(context),
                  fontSize: _MoodeskTypography.sectionTitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),

              const SizedBox(height: 15),

              // MOOD CARDS
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < _moods.length; index++) ...[
                    Expanded(
                      child: _MoodChoiceCard(
                        option: _moods[index],
                        selected: _selectedMood == _moods[index].label,
                        onTap: () {
                          _selectMood(_moods[index].label);
                        },
                      ),
                    ),
                    if (index != _moods.length - 1) const SizedBox(width: 9),
                  ],
                ],
              ),

              const SizedBox(height: 32),

              // ENERGY SECTION
              const _StepLabel(
                title: 'Energy check-in',
                icon: Icons.battery_charging_full_rounded,
              ),

              const SizedBox(height: 16),

              Text(
                'Seberapa banyak energimu?',
                style: TextStyle(
                  color: MoodeskThemeColors.text(context),
                  fontSize: _MoodeskTypography.sectionTitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),

              const SizedBox(height: 15),

              // ENERGY CARDS
              for (final energy in _energies) ...[
                _EnergyChoiceCard(
                  option: energy,
                  selected: _selectedEnergy == energy.label,
                  onTap: () {
                    _selectEnergy(energy.label);
                  },
                ),
                const SizedBox(height: 11),
              ],

              const SizedBox(height: 16),

              // RECOMMENDATION BUTTON
              _CheckInButton(
                enabled: canContinue && !_isLoading,
                isLoading: _isLoading,
                onTap: canContinue && !_isLoading ? _continue : null,
              ),

              const SizedBox(height: 17),

              Center(
                child: Text(
                  'Jawabanmu digunakan untuk menyesuaikan\n'
                  'saran tugas berdasarkan kondisi hari ini',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: MoodeskThemeColors.muted(context),
                    fontSize: _MoodeskTypography.caption,
                    height: 1.55,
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

// =====================================================
// MOOD OPTION MODEL
// =====================================================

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

// =====================================================
// ENERGY OPTION MODEL
// =====================================================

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

// =====================================================
// MOOD CHOICE CARD
// =====================================================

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
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          height: 174,
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
          decoration: BoxDecoration(
            color: selected
                ? MoodeskThemeColors.softBlue(context)
                : MoodeskThemeColors.surface(context),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : MoodeskThemeColors.border(context),
              width: selected ? 1.7 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.09),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: MoodeskThemeColors.text(context).withValues(
                        alpha: 0.025,
                      ),
                      blurRadius: 7,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 2),

                  // ANIMATED MOOD ILLUSTRATION
                  AnimatedScale(
                    scale: selected ? 1.10 : 0.96,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: Image.asset(
                      option.assetPath,
                      width: 66,
                      height: 66,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          width: 66,
                          height: 66,
                          child: Icon(
                            Icons.sentiment_satisfied_alt_rounded,
                            color: AppColors.primary,
                            size: 48,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 7),

                  // MOOD NAME
                  Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MoodeskThemeColors.text(context),
                      fontSize: _MoodeskTypography.moodTitle,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // MOOD DESCRIPTION
                  Expanded(
                    child: Center(
                      child: Text(
                        option.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: MoodeskThemeColors.muted(context),
                          fontSize: _MoodeskTypography.moodDescription,
                          height: 1.35,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // ANIMATED CHECK MARK
              Positioned(
                top: 0,
                right: 0,
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 21,
                    height: 21,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 13,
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

// =====================================================
// ENERGY CHOICE CARD
// =====================================================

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
          duration: const Duration(milliseconds: 230),
          curve: Curves.easeOutCubic,
          height: 78,
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? MoodeskThemeColors.softBlue(context)
                : MoodeskThemeColors.surface(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : MoodeskThemeColors.border(context),
              width: selected ? 1.6 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // ENERGY ICON
              AnimatedScale(
                scale: selected ? 1.07 : 1,
                duration: const Duration(milliseconds: 230),
                curve: Curves.easeOutBack,
                child: _EnergyBarsIcon(
                  level: option.level,
                  selected: selected,
                ),
              ),

              const SizedBox(width: 14),

              // ENERGY DESCRIPTION
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: TextStyle(
                        color: MoodeskThemeColors.text(context),
                        fontSize: _MoodeskTypography.energyTitle,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: MoodeskThemeColors.muted(context),
                        fontSize: _MoodeskTypography.energyDescription,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // RADIO INDICATOR
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : MoodeskThemeColors.border(context),
                    width: selected ? 2 : 1.6,
                  ),
                  color: MoodeskThemeColors.surface(context),
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 11,
                      height: 11,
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

// =====================================================
// ENERGY BARS ICON
// =====================================================

class _EnergyBarsIcon extends StatelessWidget {
  const _EnergyBarsIcon({
    required this.level,
    required this.selected,
  });

  final int level;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    const heights = [10.0, 17.0, 24.0];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: selected
            ? MoodeskThemeColors.softBlue(context)
            : MoodeskThemeColors.border(context),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var index = 0; index < heights.length; index++) ...[
              AnimatedContainer(
                duration: Duration(
                  milliseconds: 170 + (index * 45),
                ),
                curve: Curves.easeOutCubic,
                width: 6,
                height: heights[index],
                decoration: BoxDecoration(
                  color: index < level
                      ? AppColors.primary
                      : MoodeskThemeColors.muted(context),
                  borderRadius: BorderRadius.circular(4),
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

// =====================================================
// CONTINUE BUTTON
// =====================================================

class _CheckInButton extends StatelessWidget {
  const _CheckInButton({
    required this.enabled,
    required this.onTap,
    this.isLoading = false,
  });

  final bool enabled;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 230),
      curve: Curves.easeOutCubic,
      height: 58,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: enabled
            ? const LinearGradient(
                colors: [
                  AppColors.buttonStart,
                  AppColors.primary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: enabled ? null : MoodeskThemeColors.surface(context),
        borderRadius: BorderRadius.circular(18),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.19),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Menyimpan...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _MoodeskTypography.button,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ] else ...[
                Text(
                  'Lihat Rekomendasi',
                  style: TextStyle(
                    color: enabled
                        ? Colors.white
                        : MoodeskThemeColors.muted(context),
                    fontSize: _MoodeskTypography.button,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(width: 11),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: enabled
                      ? Colors.white
                      : MoodeskThemeColors.muted(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


// =====================================================
// STEP LABEL
// =====================================================

class _StepLabel extends StatelessWidget {
  const _StepLabel({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // GARIS AKSEN
          Container(
            width: 4,
            height: 23,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(5),
            ),
          ),

          const SizedBox(width: 11),

          // ICON
          Icon(
            icon,
            size: 20,
            color: Colors.white,
          ),

          const SizedBox(width: 10),

          // JUDUL
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
