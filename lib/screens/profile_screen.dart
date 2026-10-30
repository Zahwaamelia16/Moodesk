import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../widgets/moodesk_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller, required this.onCheckIn});
  final MoodeskController controller;
  final VoidCallback onCheckIn;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Zahwa Amelia';
  String _email = 'mahasiswa@unesa.ac.id';
  bool _reminderEnabled = true;

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: _name);
    final emailController = TextEditingController(text: _email);
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nama')),
            const SizedBox(height: 12),
            TextField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email kampus')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, [nameController.text.trim(), emailController.text.trim()]), child: const Text('Simpan')),
        ],
      ),
    );
    nameController.dispose();
    emailController.dispose();
    if (result != null && result.first.isNotEmpty) {
      setState(() {
        _name = result.first;
        if (result.length > 1 && result[1].isNotEmpty) _email = result[1];
      });
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Moodesk',
      applicationVersion: '1.0.0 (Prototype)',
      applicationIcon: const MoodeskMark(size: 42),
      children: const [
        Text('Moodesk membantu mahasiswa mengelola tugas dan menentukan prioritas dengan mempertimbangkan energi, mood, kompleksitas tugas, serta deadline.'),
        SizedBox(height: 10),
        Text('Versi ini merupakan prototype frontend dengan data contoh. Belum terhubung ke REST API atau database.'),
      ],
    );
  }

  Future<void> _resetDemo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset data demo?'),
        content: const Text('Semua perubahan tugas dan check-in akan dikembalikan ke data contoh awal.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed == true) {
      widget.controller.resetDemoData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data demo berhasil direset.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const PageHeading(title: 'Profil & Pengaturan', subtitle: 'Atur preferensi Moodesk milikmu.'),
          const SizedBox(height: 17),
          SoftCard(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Color(0xFF8DC9FF), Color(0xFF9A8BF5)]),
                  ),
                  child: Center(child: Text(_initials(_name), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900))),
                ),
                const SizedBox(width: 13),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_name, style: const TextStyle(fontSize: 14, color: AppColors.ink, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(_email, style: const TextStyle(fontSize: 10, color: AppColors.muted)), const SizedBox(height: 7), const InfoPill(label: 'Mahasiswa SI 2024 A', color: AppColors.primary, background: AppColors.blueSoft)])),
                IconButton(onPressed: _editProfile, icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 19)),
              ],
            ),
          ),
          const SizedBox(height: 21),
          const _GroupLabel('AKUN & PREFERENSI'),
          const SizedBox(height: 8),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileMenuTile(icon: Icons.person_outline_rounded, title: 'Edit profil', subtitle: 'Ubah nama dan email kampus', onTap: _editProfile),
                const Divider(height: 1, indent: 54, color: AppColors.border),
                _ProfileMenuTile(icon: Icons.wb_sunny_outlined, title: 'Mood & energi', subtitle: 'Perbarui check-in hari ini', onTap: widget.onCheckIn),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const _GroupLabel('APLIKASI'),
          const SizedBox(height: 8),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  value: _reminderEnabled,
                  onChanged: (value) => setState(() => _reminderEnabled = value),
                  activeColor: AppColors.primary,
                  secondary: const _MenuIcon(icon: Icons.notifications_none_rounded),
                  title: const Text('Pengingat deadline', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  subtitle: const Text('Pengaturan tampilan demo (belum mengirim notifikasi)', style: TextStyle(fontSize: 9, color: AppColors.muted)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                const Divider(height: 1, indent: 54, color: AppColors.border),
                _ProfileMenuTile(icon: Icons.info_outline_rounded, title: 'Tentang Moodesk', subtitle: 'Versi 1.0.0 · Frontend prototype', onTap: _showAbout),
                const Divider(height: 1, indent: 54, color: AppColors.border),
                _ProfileMenuTile(icon: Icons.restart_alt_rounded, title: 'Reset data demo', subtitle: 'Kembalikan tugas ke contoh awal', onTap: _resetDemo),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(15)),
            child: const Row(children: [Icon(Icons.info_outline_rounded, color: AppColors.red, size: 17), SizedBox(width: 9), Expanded(child: Text('Profil dan pengaturan pada versi ini hanya contoh tampilan, belum disimpan ke server.', style: TextStyle(fontSize: 10, color: AppColors.ink, height: 1.4))) ]),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(label, style: const TextStyle(fontSize: 9, letterSpacing: 1, color: AppColors.muted, fontWeight: FontWeight.w900));
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon({required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(width: 34, height: 34, decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: AppColors.primary, size: 18));
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      leading: _MenuIcon(icon: icon),
      title: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ink)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 9, color: AppColors.muted)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 19),
    );
  }
}
