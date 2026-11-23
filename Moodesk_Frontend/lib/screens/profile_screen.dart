import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/moodesk_controller.dart';
import '../core/theme_controller.dart';
import '../widgets/moodesk_widgets.dart';
import '../services/auth_service.dart';
import '../services/api_config.dart';
import '../services/check_in_service.dart';
import 'change_password_screen.dart';
import 'login_register_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onCheckIn,
  });

  final MoodeskController controller;
  final VoidCallback onCheckIn;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoggingOut = false;

  Map<String, dynamic>? _todayCheckIn;
  bool _isLoadingTodayCheckIn = true;
  bool _isFetchingTodayCheckIn = false;
  String? _checkInError;
  Object? _lastCheckInSnapshot;

  Future<void> _loadTodayCheckIn() async {
    if (_isFetchingTodayCheckIn) return;

    _isFetchingTodayCheckIn = true;

    try {
      final result = await CheckInService.getLatestCheckIn();

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() {
          _checkInError = result['message']?.toString() ??
              'Gagal mengambil data check-in.';
          _isLoadingTodayCheckIn = false;
        });
        return;
      }

      final rawData = result['data'];
      Map<String, dynamic>? todayData;

      if (rawData is Map) {
        final parsedDate = DateTime.tryParse(
          rawData['checkin_at']?.toString() ?? '',
        );

        if (parsedDate != null) {
          final date = parsedDate.toLocal();
          final now = DateTime.now();
          final isToday = date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;

          if (isToday) {
            todayData = Map<String, dynamic>.from(rawData);
          }
        }
      }

      setState(() {
        _todayCheckIn = todayData;
        _checkInError = null;
        _isLoadingTodayCheckIn = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _checkInError = 'Tidak dapat mengambil data check-in.';
        _isLoadingTodayCheckIn = false;
      });
    } finally {
      _isFetchingTodayCheckIn = false;
    }
  }

  @override
  void initState() {
    super.initState();

    _lastCheckInSnapshot = widget.controller.checkIn;
    widget.controller.addListener(_refreshProfile);
    widget.controller.loadProfile();
    widget.controller.loadSettings();
    _loadTodayCheckIn();
  }

  void _refreshProfile() {
    if (!mounted) return;

    setState(() {});

    final currentCheckIn = widget.controller.checkIn;
    if (!identical(currentCheckIn, _lastCheckInSnapshot)) {
      _lastCheckInSnapshot = currentCheckIn;
      _loadTodayCheckIn();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refreshProfile);
    super.dispose();
  }

  // =========================================
  // EDIT PROFILE
  // =========================================

  Future<void> _editProfile() async {
    String editedName = widget.controller.fullName;
    String editedEmail = widget.controller.email;

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          'Edit profil',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: MoodeskThemeColors.text(dialogContext),
          ),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Perbarui informasi profilmu di sini.',
                style: TextStyle(
                  fontSize: 12,
                  color: MoodeskThemeColors.muted(dialogContext),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: editedName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                onChanged: (value) {
                  editedName = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama lengkap wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                initialValue: editedEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email kampus',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                onChanged: (value) {
                  editedEmail = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email wajib diisi.';
                  }

                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                      .hasMatch(value.trim())) {
                    return 'Format email tidak valid.';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) {
                return;
              }

              Navigator.pop(
                dialogContext,
                [
                  editedName.trim(),
                  editedEmail.trim(),
                ],
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;

    final updateResult = await widget.controller.updateProfile(
      fullName: result[0],
      email: result[1],
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updateResult['message'] ?? 'Gagal memperbarui profil.',
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        size: 19,
        color: MoodeskThemeColors.muted(context),
      ),
      filled: true,
      fillColor: MoodeskThemeColors.isDark(context)
          ? Theme.of(context).colorScheme.surface
          : AppColors.background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: MoodeskThemeColors.border(context),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: MoodeskThemeColors.border(context),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.3,
        ),
      ),
    );
  }

  // =========================================
  // ABOUT MOODESK
  // =========================================

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Moodesk',
      applicationVersion: '1.0.0',
      applicationIcon: const MoodeskMark(size: 42),
      children: const [
        Text(
          'Moodesk membantu mahasiswa mengelola tugas dan '
          'menentukan prioritas dengan mempertimbangkan energi, '
          'mood, kompleksitas tugas, serta deadline.',
        ),
        SizedBox(height: 10),
        Text(
          'Moodesk merupakan aplikasi produktivitas mahasiswa '
          'dengan sistem pengelolaan tugas dan check-in mood harian.',
        ),
      ],
    );
  }

  // =========================================
  // LOGOUT
  // =========================================

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun Moodesk?',
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AuthService.logout();

      widget.controller.clearSessionData();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => LoginRegisterScreen(
            controller: widget.controller,
          ),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal keluar dari akun. Coba kembali.'),
        ),
      );
    }
  }

// =========================================
// RESET DATA DEMO
// =========================================

Future<void> _resetDemo() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: Text(
        'Reset data demo?',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: MoodeskThemeColors.text(dialogContext),
        ),
      ),
      content: Text(
        'Semua perubahan tugas dan check-in akan '
        'dikembalikan ke data contoh awal.',
        style: TextStyle(
          fontSize: 13,
          color: MoodeskThemeColors.muted(dialogContext),
          height: 1.5,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            'Batal',
            style: TextStyle(
              color: MoodeskThemeColors.muted(dialogContext),
            ),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Reset'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    widget.controller.resetDemoData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data demo berhasil direset.'),
      ),
    );
  }
}

  // =========================================
  // BUILD PROFILE PAGE
  // =========================================

  @override
  Widget build(BuildContext context) {
    final name = widget.controller.fullName;
    final email = widget.controller.email;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          _ProfileIdentityCard(
            name: name,
            email: email,
            initials: _initials(name),
            isLoading: widget.controller.isLoadingProfile,
            avatarUrl: widget.controller.avatarUrl,
            onEdit: _editProfile,
            onPhotoSelected: (photo) async {
              await widget.controller.uploadProfilePhoto(photo);

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Foto profil berhasil disimpan.'),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _TodayCheckInCard(
              data: _todayCheckIn,
              isLoading: _isLoadingTodayCheckIn,
              error: _checkInError,
              onRetry: _loadTodayCheckIn,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(title: 'Akun & Preferensi'),
                const SizedBox(height: 11),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ProfileMenuTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Ubah sandi',
                        subtitle: 'Perbarui kata sandi akunmu',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ChangePasswordScreen(),
                            ),
                          );
                        },
                      ),
                      const _MenuDivider(),
                      _ProfileMenuTile(
                        icon: Icons.mood_rounded,
                        customLeading: const _MoodEnergyMenuIcon(),
                        title: 'Mood & energi',
                        subtitle: 'Perbarui check-in hari ini',
                        onTap: widget.onCheckIn,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeading(title: 'Pengaturan aplikasi'),
                const SizedBox(height: 11),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ReminderTile(
                        enabled: widget.controller.reminderEnabled,
                        beforeMinutes:
                            widget.controller.reminderBeforeMinutes,
                        onChanged: (value) async {
                          final result =
                              await widget.controller.updateReminderSettings(
                            reminderEnabled: value,
                          );

                          if (!mounted) return;

                          if (result['success'] != true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['message']?.toString() ??
                                      'Gagal mengubah pengingat.',
                                ),
                              ),
                            );
                          }
                        },
                        onMinutesChanged: (minutes) async {
                          final result =
                              await widget.controller.updateReminderSettings(
                            reminderBeforeMinutes: minutes,
                          );

                          if (!mounted) return;

                          if (result['success'] != true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['message']?.toString() ??
                                      'Gagal mengubah waktu pengingat.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const _MenuDivider(),
                      const _ThemeModeTile(),
                      const _MenuDivider(),
                      _ProfileMenuTile(
                        icon: Icons.info_outline_rounded,
                        title: 'Tentang Moodesk',
                        subtitle: 'Versi 1.0.0 · Smart Task Planner',
                        onTap: _showAbout,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeading(title: 'Akun'),
                const SizedBox(height: 11),
                SoftCard(
  padding: EdgeInsets.zero,
  child: Column(
    children: [
      _ProfileMenuTile(
        icon: Icons.restart_alt_rounded,
        title: 'Reset data demo',
        subtitle: 'Kembalikan semua data ke contoh awal',
        onTap: _resetDemo,
        isDanger: true,
      ),
      const _MenuDivider(),
      _ProfileMenuTile(
        icon: Icons.logout_rounded,
        title: 'Keluar dari akun',
        subtitle: 'Keluar dan kembali ke halaman login',
        onTap: _logout,
        isDanger: true,
      ),
    ],
  ),
),
                const SizedBox(height: 28),
                Center(
                  child: Column(
                    children: [
                      const MoodeskMark(size: 34),
                      const SizedBox(height: 8),
                      const Text(
                        'Moodesk',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Smart Task Planner for Students',
                        style: TextStyle(
                          fontSize: 11,
                          color: MoodeskThemeColors.muted(context),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Version 1.0.0',
                        style: TextStyle(
                          fontSize: 10,
                          color: MoodeskThemeColors.muted(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // INITIALS
  // =========================================

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (name.trim().isEmpty || parts.first.isEmpty) {
      return 'M';
    }

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first.substring(0, 1)}'
            '${parts.last.substring(0, 1)}'
        .toUpperCase();
  }
}

// =============================================
// TODAY CHECK-IN CARD
// Ringkasan mood dan energi dengan ilustrasi seperti halaman check-in.
// =============================================

class _TodayCheckInCard extends StatelessWidget {
  const _TodayCheckInCard({
    required this.data,
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final Map<String, dynamic>? data;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  Widget _valueCard(
    BuildContext context, {
    required String title,
    required String value,
    required Widget illustration,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 145),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: MoodeskThemeColors.softBlue(context),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 72,
              child: Align(
                alignment: Alignment.centerLeft,
                child: illustration,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final mood = data?['mood']?.toString() ?? '';
    final energy = data?['energy_level']?.toString() ?? '';

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: MoodeskThemeColors.softBlue(context),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Check-in hari ini',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ringkasan mood dan energimu',
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (error != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    error!,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Coba lagi'),
                ),
              ],
            )
          else if (data == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum check-in hari ini',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Isi check-in melalui menu Mood & energi di bawah '
                  'untuk melihat ringkasan mood dan energimu.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _valueCard(
                  context,
                  title: 'Mood kamu',
                  value: mood,
                  illustration: _MoodMascot(mood: mood),
                ),
                const SizedBox(width: 10),
                _valueCard(
                  context,
                  title: 'Energi kamu',
                  value: energy,
                  illustration: _EnergyLevelGraphic(energy: energy),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// Ilustrasi mood memakai aset yang sama dengan halaman Check-in.
class _MoodMascot extends StatelessWidget {
  const _MoodMascot({required this.mood});

  final String mood;

  String get _assetPath {
    switch (mood.trim().toLowerCase()) {
      case 'semangat':
        return 'assets/images/mood_happy.png';
      case 'biasa aja':
        return 'assets/images/mood_neutral.png';
      case 'kesal':
        return 'assets/images/mood_frustrated.png';
      default:
        return 'assets/images/mood_neutral.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      height: 66,
      child: Image.asset(
        _assetPath,
        width: 66,
        height: 66,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.sentiment_satisfied_alt_rounded,
            color: AppColors.primary,
            size: 46,
          );
        },
      ),
    );
  }
}

// Indikator energi memakai bentuk dan warna batang yang sama
// dengan _EnergyBarsIcon pada halaman Check-in.
class _EnergyLevelGraphic extends StatelessWidget {
  const _EnergyLevelGraphic({required this.energy});

  final String energy;

  @override
  Widget build(BuildContext context) {
    final normalizedEnergy = energy.trim().toLowerCase();
    final activeBars = switch (normalizedEnergy) {
      'rendah' => 1,
      'sedang' => 2,
      'tinggi' => 3,
      _ => 0,
    };

    const heights = [10.0, 17.0, 24.0];

    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: MoodeskThemeColors.border(context),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var index = 0; index < heights.length; index++) ...[
              Container(
                width: 6,
                height: heights[index],
                decoration: BoxDecoration(
                  color: index < activeBars
                      ? AppColors.primary
                      : MoodeskThemeColors.muted(context),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              if (index != heights.length - 1)
                const SizedBox(width: 3),
            ],
          ],
        ),
      ),
    );
  }
}

// Ikon menu Mood & energi memakai ilustrasi mood dan batang energi biru.
class _MoodEnergyMenuIcon extends StatelessWidget {
  const _MoodEnergyMenuIcon();

  @override
  Widget build(BuildContext context) {
    const heights = [7.0, 11.0, 15.0];

    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: MoodeskThemeColors.softBlue(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/mood_neutral.png',
            width: 23,
            height: 23,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.sentiment_neutral_rounded,
                color: AppColors.primary,
                size: 21,
              );
            },
          ),
          const SizedBox(width: 1),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var index = 0; index < heights.length; index++) ...[
                Container(
                  width: 3,
                  height: heights[index],
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                if (index != heights.length - 1)
                  const SizedBox(width: 1.5),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================
// PROFILE IDENTITY CARD
// =============================================

class _ProfileIdentityCard extends StatelessWidget {
  const _ProfileIdentityCard({
    required this.name,
    required this.email,
    required this.initials,
    required this.isLoading,
    required this.onEdit,
    required this.avatarUrl,
    required this.onPhotoSelected,
  });

  final String name;
  final String email;
  final String initials;
  final bool isLoading;
  final VoidCallback onEdit;
  final String? avatarUrl;
  final Future<void> Function(File) onPhotoSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = MoodeskThemeColors.isDark(context);
    final colors = Theme.of(context).colorScheme;

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final extraHeight =
        ((textScale - 1.0) * 80).clamp(0.0, 64.0).toDouble();
    final cardHeight = 352.0 + extraHeight;

    return SizedBox(
      width: double.infinity,
      height: cardHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 215,
            child: Image.asset(
              'assets/images/hero_image.png',
              width: double.infinity,
              height: 215,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        AppColors.primaryDark,
                        AppColors.purple,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 14,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withOpacity(0.62),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.28),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withOpacity(0.16),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 177,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1F2937)
                    : AppColors.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(34),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (isLoading)
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isDark ? colors.onSurface : AppColors.ink,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    email.isEmpty ? 'Email belum tersedia' : email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: MoodeskThemeColors.muted(context),
                    ),
                  ),
                  const SizedBox(height: 9),
                  InkWell(
                    onTap: isLoading ? null : onEdit,
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'Edit Profile',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 112,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 124,
                height: 124,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: _ProfileAvatar(
                  initials: initials,
                  avatarUrl: avatarUrl,
                  onPhotoSelected: onPhotoSelected,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================
// PROFILE AVATAR & PHOTO UPLOAD
// =============================================

class _ProfileAvatar extends StatefulWidget {
  const _ProfileAvatar({
    required this.initials,
    required this.onPhotoSelected,
    this.avatarUrl,
  });

  final String initials;
  final String? avatarUrl;
  final Future<void> Function(File) onPhotoSelected;

  @override
  State<_ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<_ProfileAvatar> {
  File? _selectedPhoto;
  bool _isPickingPhoto = false;

  String _getImageUrl(String avatarUrl) {
    final serverUrl = ApiConfig.baseUrl.replaceFirst(
      RegExp(r'/api/?$'),
      '',
    );

    final photoPath = avatarUrl.startsWith('/')
        ? avatarUrl
        : '/$avatarUrl';

    return '$serverUrl$photoPath';
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto) return;

    setState(() {
      _isPickingPhoto = true;
    });

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (!mounted || pickedFile == null) return;

      final fileSize = await pickedFile.length();

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Ukuran foto maksimal 5 MB.');
        return;
      }

      final photo = File(pickedFile.path);
      await widget.onPhotoSelected(photo);

      if (!mounted) return;

      setState(() {
        _selectedPhoto = photo;
      });
    } catch (error) {
      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingPhoto = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.purple,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        widget.initials,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = widget.avatarUrl;

    Widget avatar;

    if (_selectedPhoto != null) {
      avatar = Image.file(
        _selectedPhoto!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (avatarUrl != null && avatarUrl.isNotEmpty) {
      avatar = Image.network(
        _getImageUrl(avatarUrl),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _defaultAvatar();
        },
      );
    } else {
      avatar = Image.asset(
        'assets/images/profile_user.jpeg',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _defaultAvatar();
        },
      );
    }

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ClipOval(child: avatar),
        Positioned(
          right: 2,
          bottom: 2,
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _isPickingPhoto ? null : _pickPhoto,
              customBorder: const CircleBorder(),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: _isPickingPhoto
                    ? const Padding(
                        padding: EdgeInsets.all(9),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =============================================
// PROFILE MENU TILE
// =============================================

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.customLeading,
    this.isDanger = false,
  });

  final IconData icon;
  final Widget? customLeading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final textColor = MoodeskThemeColors.text(context);
    final mutedColor = MoodeskThemeColors.muted(context);

    final iconColor = isDanger ? AppColors.red : AppColors.primary;
    final iconBackground =
        isDanger ? AppColors.redSoft : MoodeskThemeColors.softBlue(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          child: Row(
            children: [
              customLeading ??
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 21,
                    ),
                  ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isDanger ? AppColors.red : textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                color: isDanger ? AppColors.red : mutedColor,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================
// REMINDER SETTINGS TILE
// =============================================

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.enabled,
    required this.beforeMinutes,
    required this.onChanged,
    required this.onMinutesChanged,
  });

  final bool enabled;
  final int beforeMinutes;
  final ValueChanged<bool> onChanged;
  final ValueChanged<int> onMinutesChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const reminderOptions = [5, 10, 15, 30, 60, 1440];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: MoodeskThemeColors.softBlue(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengingat deadline',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  enabled
                      ? 'Pengingat otomatis aktif'
                      : 'Pengingat otomatis nonaktif',
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButton<int>(
                  value: reminderOptions.contains(beforeMinutes)
                      ? beforeMinutes
                      : 15,
                  isDense: true,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                  ),
                  items: reminderOptions.map((minutes) {
                    return DropdownMenuItem<int>(
                      value: minutes,
                      child: Text(
                        minutes == 1440
                            ? '1 hari sebelum deadline'
                            : '$minutes menit sebelum deadline',
                        style: const TextStyle(fontSize: 11),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      onMinutesChanged(value);
                    }
                  },
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppColors.primary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.energyInactive,
          ),
        ],
      ),
    );
  }
}

// =============================================
// DIVIDER
// =============================================

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 70,
      endIndent: 15,
      color: MoodeskThemeColors.border(context),
    );
  }
}

// =============================================
// THEME MODE TILE
// =============================================

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile();

  Future<void> _saveMode(BuildContext context, ThemeMode mode) async {
    final result = await ThemeController.instance.setThemeMode(mode);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['success'] == true
              ? 'Mode ${ThemeController.instance.themeModeLabel} berhasil disimpan.'
              : result['message']?.toString() ??
                  'Gagal menyimpan mode tampilan.',
        ),
      ),
    );
  }

  Widget _modeChip(
    BuildContext context, {
    required ThemeMode mode,
    required ThemeMode selectedMode,
    required String label,
    required IconData icon,
  }) {
    final selected = mode == selectedMode;
    final colors = Theme.of(context).colorScheme;

    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 15,
        color: selected ? AppColors.primary : colors.onSurfaceVariant,
      ),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => _saveMode(context, mode),
      selectedColor: AppColors.primary.withOpacity(0.13),
      backgroundColor: colors.surface,
      side: BorderSide(
        color: selected
            ? AppColors.primary
            : MoodeskThemeColors.border(context),
      ),
      labelStyle: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: selected ? AppColors.primary : colors.onSurface,
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
        final controller = ThemeController.instance;
        final colors = Theme.of(context).colorScheme;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 13,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: MoodeskThemeColors.softBlue(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.palette_outlined,
                      color: AppColors.primary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mode tampilan',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Aktif: ${controller.themeModeLabel}',
                          style: TextStyle(
                            fontSize: 10,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 55),
                child: Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    _modeChip(
                      context,
                      mode: ThemeMode.light,
                      selectedMode: controller.themeMode,
                      label: 'Terang',
                      icon: Icons.light_mode_rounded,
                    ),
                    _modeChip(
                      context,
                      mode: ThemeMode.dark,
                      selectedMode: controller.themeMode,
                      label: 'Gelap',
                      icon: Icons.dark_mode_rounded,
                    ),
                    _modeChip(
                      context,
                      mode: ThemeMode.system,
                      selectedMode: controller.themeMode,
                      label: 'Perangkat',
                      icon: Icons.brightness_auto_rounded,
                    ),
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
