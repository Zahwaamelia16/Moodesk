
import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../core/theme_controller.dart';
import '../widgets/moodesk_widgets.dart';
import 'change_password_screen.dart';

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
  String _name = 'Zahwa Amelia';
  String _email = 'mahasiswa@unesa.ac.id';

  bool _reminderEnabled = true;

  // =========================================
  // EDIT PROFILE
  // =========================================

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _name);
    final emailController = TextEditingController(text: _email);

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
        content: Column(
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

            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration(
                label: 'Nama lengkap',
                icon: Icons.person_outline_rounded,
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration(
                label: 'Email kampus',
                icon: Icons.email_outlined,
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Batal',
              style: TextStyle(color: MoodeskThemeColors.muted(dialogContext)),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                [
                  nameController.text.trim(),
                  emailController.text.trim(),
                ],
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    nameController.dispose();
    emailController.dispose();

    if (!mounted || result == null) return;

    if (result.first.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama lengkap tidak boleh kosong.'),
        ),
      );
      return;
    }

    setState(() {
      _name = result.first;

      if (result.length > 1 && result[1].isNotEmpty) {
        _email = result[1];
      }
    });
  }

  InputDecoration _inputDecoration({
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
        borderSide: BorderSide(color: MoodeskThemeColors.border(context))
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
      applicationVersion: '1.0.0 (Prototype)',
      applicationIcon: const MoodeskMark(size: 42),
      children: const [
        Text(
          'Moodesk membantu mahasiswa mengelola tugas dan '
          'menentukan prioritas dengan mempertimbangkan energi, '
          'mood, kompleksitas tugas, serta deadline.',
        ),
        SizedBox(height: 10),
        Text(
          'Versi ini merupakan prototype frontend dengan data '
          'contoh. Belum terhubung ke REST API atau database.',
        ),
      ],
    );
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
          'Semua perubahan tugas dan check-in akan dikembalikan '
          'ke data contoh awal.',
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
              style: TextStyle(color: MoodeskThemeColors.muted(dialogContext)),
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
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          // HERO PROFIL FULL WIDTH
          _ProfileIdentityCard(
            name: _name,
            email: _email,
            initials: _initials(_name),
            onEdit: _editProfile,
          ),

          const SizedBox(height: 10),

          // BAGIAN MENU TETAP MENGGUNAKAN KOMPONEN ASLI
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ACCOUNT & PREFERENCES
                const SectionHeading(
                  title: 'Akun & Preferensi',
                ),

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
                            builder: (context) => const ChangePasswordScreen(),
                          ),
                        );
                      },
                    ),

                      const _MenuDivider(),

                      _ProfileMenuTile(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Mood & energi',
                        subtitle: 'Perbarui check-in hari ini',
                        onTap: widget.onCheckIn,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // APPLICATION SETTINGS
                const SectionHeading(
                  title: 'Pengaturan aplikasi',
                ),

                const SizedBox(height: 11),

                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ReminderTile(
                        enabled: _reminderEnabled,
                        onChanged: (value) {
                          setState(() {
                            _reminderEnabled = value;
                          });
                        },
                      ),

                      const _MenuDivider(),

                      // PENGATURAN MODE TAMPILAN
                      const _ThemeModeTile(),

                      const _MenuDivider(),

                      _ProfileMenuTile(
                        icon: Icons.info_outline_rounded,
                        title: 'Tentang Moodesk',
                        subtitle: 'Versi 1.0.0 · Frontend prototype',
                        onTap: _showAbout,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // DATA MANAGEMENT
                const SectionHeading(
                  title: 'Manajemen data',
                ),

                const SizedBox(height: 11),

                SoftCard(
                  padding: EdgeInsets.zero,
                  child: _ProfileMenuTile(
                    icon: Icons.restart_alt_rounded,
                    title: 'Reset data demo',
                    subtitle: 'kembalikan semua data ke contoh awal',
                    onTap: _resetDemo,
                    isDanger: true,
                  ),
                ),

                const SizedBox(height: 28),

                // FOOTER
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
        '${parts.last.substring(0, 1)}'.toUpperCase();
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
    required this.onEdit,
  });

  final String name;
  final String email;
  final String initials;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isDark = MoodeskThemeColors.isDark(context);
    final colors = Theme.of(context).colorScheme;

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final extraHeight = ((textScale - 1.0) * 80)
        .clamp(0.0, 64.0)
        .toDouble();

    final cardHeight = 352.0 + extraHeight;

return SizedBox(
  width: double.infinity,
  height: cardHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ilustrasi hero landscape, dibuat memenuhi lebar layar.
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

          // Judul diberi latar transparan agar tetap terbaca di atas ilustrasi.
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

          // Panel putih menyatu dengan lebar halaman.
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
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: MoodeskThemeColors.muted(context),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    InkWell(
                      onTap: onEdit,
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
                ],
              ),
            ),
          ),

          // Foto profil menumpuk di atas panel putih dan background.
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
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/profile_user.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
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
                          initials,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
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
// PROFILE MENU TILE
// =============================================

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final textColor = MoodeskThemeColors.text(context);
    final mutedColor = MoodeskThemeColors.muted(context);

    final iconColor = isDanger ? AppColors.red : AppColors.primary;

    final iconBackground = isDanger
      ? AppColors.redSoft
      : MoodeskThemeColors.softBlue(context);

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
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
final colors = Theme.of(context).colorScheme;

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
                      ? 'Pengingat dalam tampilan demo aktif'
                      : 'Pengingat dalam tampilan demo nonaktif',
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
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


class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
        final isDark = ThemeController.instance.isDarkMode;
        final colors = Theme.of(context).colorScheme;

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
                  color: isDark
                      ? const Color(0xFF334155)
                      : AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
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
                      isDark
                          ? 'Mode gelap aktif'
                          : 'Mode terang aktif',
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              Switch(
                value: isDark,
                onChanged: ThemeController.instance.setDarkMode,
                activeColor: Colors.white,
                activeTrackColor: AppColors.primary,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: AppColors.energyInactive,
              ),
            ],
          ),
        );
      },
    );
  }
}
