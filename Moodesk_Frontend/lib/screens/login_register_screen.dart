import '../core/theme_controller.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import '../widgets/moodesk_widgets.dart';
import '../services/auth_service.dart';
import 'check_in_screen.dart';
import '../services/token_storage_service.dart';
import 'forgot_password_screen.dart';

// Ukuran tulisan mengikuti HomeScreen Moodesk
class _MoodeskTypography {
  static const double brand = 19;
  static const double pageTitle = 28;
  static const double secondary = 12;
  static const double caption = 11;
  static const double fieldLabel = 12;
  static const double fieldInput = 13;
  static const double tab = 13;
  static const double button = 14;
}

class LoginRegisterScreen extends StatefulWidget {
  const LoginRegisterScreen({
    super.key,
    required this.controller,
  });

  final MoodeskController controller;

  @override
  State<LoginRegisterScreen> createState() =>
      _LoginRegisterScreenState();
}

class _LoginRegisterScreenState extends State<LoginRegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _agreeTerms = false;
  bool _isLoading = false;

  late final AnimationController _entryController;
  late final AnimationController _floatController;
  late final Listenable _heroAnimation;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _heroAnimation = Listenable.merge([
      _entryController,
      _floatController,
    ]);

    _entryController.forward();
    _floatController.repeat();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _floatController.dispose();

    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // =========================
  // VALIDASI FORM
  // =========================

  void _changeMode(bool login) {
    if (_isLogin == login) return;

    setState(() {
      _isLogin = login;
      _obscurePassword = true;
      _agreeTerms = false;
    });

    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(value.trim())) {
      return 'Masukkan email yang benar';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }

    if (!_isLogin && value.length < 8) {
      return 'Kata sandi minimal 8 karakter';
    }

    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // =========================
  // PROSES LOGIN & REGISTER
  // =========================

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (!_isLogin && !_agreeTerms) {
      _showMessage(
        'Silakan setujui Syarat & Ketentuan terlebih dahulu',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    final result = _isLogin
        ? await AuthService.login(
            email: email,
            password: password,
          )
        : await AuthService.register(
            fullName: _nameController.text.trim(),
            email: email,
            password: password,
          );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] != true) {
      _showMessage(result['message'] ?? 'Terjadi kesalahan.');
      return;
    }

    if (!_isLogin) {
      // Register berhasil, tetapi pengguna tetap diarahkan
      // untuk masuk menggunakan akun yang baru dibuat.
      await AuthService.logout();

      if (!mounted) return;

      setState(() {
        _isLogin = true;
        _agreeTerms = false;
        _obscurePassword = true;
        _passwordController.clear();
      });

      _showMessage('Pendaftaran berhasil, silakan masuk.');
      return;
    }

    _showMessage('Login berhasil. Selamat datang!');
      final tokenExists = await TokenStorageService.hasToken();

      _showMessage(
        tokenExists
            ? 'Login berhasil. Token tersimpan!'
            : 'Login berhasil, tetapi token belum tersimpan.',
      );

    // Memuat mode tampilan milik akun dari database setelah login.
    await ThemeController.instance.loadThemeMode();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => CheckInScreen(
          controller: widget.controller,
          isInitial: true,
        ),
      ),
    );
  }


  // =========================
  // INPUT FIELD
  // =========================

  Widget _buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: _MoodeskTypography.fieldLabel,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          scrollPadding: const EdgeInsets.only(
            top: 24,
            bottom: 140,
          ),
          keyboardType: keyboardType,
          obscureText: isPassword && _obscurePassword,
          validator: validator,
          autocorrect: false,
          textCapitalization: TextCapitalization.none,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: _MoodeskTypography.fieldInput,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: _MoodeskTypography.secondary,
              color: AppColors.muted,
            ),
            prefixIcon: Icon(
              icon,
              size: 19,
              color: AppColors.muted,
            ),
            suffixIcon: isPassword
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19,
                      color: AppColors.muted,
                    ),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 19,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(
                color: AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(
                color: AppColors.red,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(
                color: AppColors.red,
                width: 1.3,
              ),
            ),
            errorStyle: const TextStyle(
              fontSize: _MoodeskTypography.caption,
            ),
          ),
        ),
      ],
    );
  }

  // =========================
  // TAB MASUK & DAFTAR
  // =========================

  Widget _buildTabs() {
    return Container(
      height: 53,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F8),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          _tabButton('Masuk', true),
          _tabButton('Daftar', false),
        ],
      ),
    );
  }

  Widget _tabButton(String title, bool login) {
    final selected = _isLogin == login;

    return Expanded(
      child: GestureDetector(
        onTap: () => _changeMode(login),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.08),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: _MoodeskTypography.tab,
              fontWeight: FontWeight.w800,
              color: selected
                  ? AppColors.primary
                  : AppColors.muted,
            ),
            child: Text(title),
          ),
        ),
      ),
    );
  }

  // =========================
  // FORM LOGIN
  // =========================

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildField(
          label: 'Email',
          hint: 'nama@email.com',
          icon: Icons.mail_outline_rounded,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        const SizedBox(height: 23),
        _buildField(
          label: 'Kata sandi',
          hint: 'Masukkan kata sandi',
          icon: Icons.lock_outline_rounded,
          controller: _passwordController,
          validator: _validatePassword,
          isPassword: true,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 30,
                    child: Checkbox(
                      value: _rememberMe,
                      activeColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      visualDensity: VisualDensity.compact,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'Ingat saya',
                    style: TextStyle(
                      fontSize: _MoodeskTypography.caption,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 5),
              ),
              child: const Text(
                'Lupa kata sandi?',
                style: TextStyle(
                  fontSize: _MoodeskTypography.caption,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildSubmitButton(),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Belum punya akun? ',
              style: TextStyle(
                fontSize: _MoodeskTypography.secondary,
                color: AppColors.muted,
              ),
            ),
            GestureDetector(
              onTap: () => _changeMode(false),
              child: const Text(
                'Daftar gratis',
                style: TextStyle(
                  fontSize: _MoodeskTypography.secondary,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================
  // FORM REGISTER
  // =========================

  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildField(
          label: 'Nama lengkap',
          hint: 'Contoh: Amalia Putri',
          icon: Icons.person_outline_rounded,
          controller: _nameController,
          validator: _validateName,
        ),
        const SizedBox(height: 19),
        _buildField(
          label: 'Email',
          hint: 'nama@email.com',
          icon: Icons.mail_outline_rounded,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        const SizedBox(height: 19),
        _buildField(
          label: 'Kata sandi',
          hint: 'Minimal 8 karakter',
          icon: Icons.lock_outline_rounded,
          controller: _passwordController,
          validator: _validatePassword,
          isPassword: true,
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: Checkbox(
                value: _agreeTerms,
                activeColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                visualDensity: VisualDensity.compact,
                onChanged: (value) {
                  setState(() {
                    _agreeTerms = value ?? false;
                  });
                },
              ),
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontSize: _MoodeskTypography.caption,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(text: 'Saya menyetujui '),
                    TextSpan(
                      text: 'Syarat & Ketentuan',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(text: ' dan '),
                    TextSpan(
                      text: 'Kebijakan Privasi.',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildSubmitButton(),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Sudah punya akun? ',
              style: TextStyle(
                fontSize: _MoodeskTypography.secondary,
                color: AppColors.muted,
              ),
            ),
            GestureDetector(
              onTap: () => _changeMode(true),
              child: const Text(
                'Masuk di sini',
                style: TextStyle(
                  fontSize: _MoodeskTypography.secondary,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================
  // TOMBOL SUBMIT
  // =========================

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.buttonStart,
              AppColors.primary,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.20),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: _isLoading ? null : _submit,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isLoading) ...[
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Text(
                    'Memproses...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: _MoodeskTypography.button,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ] else ...[
                  Text(
                    _isLogin ? 'Masuk' : 'Buat akun',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: _MoodeskTypography.button,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // BUILD HALAMAN UTAMA
  // =========================

  @override
  Widget build(BuildContext context) {
    // resizeToAvoidBottomInset false menjaga ukuran area body
    // agar header dan maskot tidak ikut bergeser saat keyboard muncul.
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Header menyesuaikan tinggi layar.
            final headerHeight = (constraints.maxHeight * 0.40)
                .clamp(230.0, 320.0)
                .toDouble();

            // Maskot menyesuaikan lebar dan tinggi layar.
            final mascotHeight = math.min<double>(
              constraints.maxWidth * 0.40,
              headerHeight * 0.48,
            ).clamp(110.0, 165.0).toDouble();

            final mascotWidth = (constraints.maxWidth * 0.82)
                .clamp(250.0, 340.0)
                .toDouble();

            // Posisi panel saat keyboard tertutup.
            final panelTop = headerHeight - 30;

            // Batas tertinggi panel ketika keyboard muncul.
            final minPanelTop =
                (headerHeight * 0.55).clamp(125.0, 175.0).toDouble();

            // Panel naik mengikuti keyboard, tetapi tidak melewati
            // batas minimum agar header dan maskot tetap terlihat.
            final keyboardPanelTop = (panelTop - keyboardInset * 0.35)
                .clamp(minPanelTop, panelTop)
                .toDouble();

            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // =========================
                // HEADER BIRU
                // =========================

                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: headerHeight,
                  child: _AuthHeader(isLogin: _isLogin),
                ),

                // =========================
                // MASKOT MOODESK
                // POSISI TETAP SAAT KEYBOARD MUNCUL
                // =========================

                Positioned(
                  top: headerHeight - mascotHeight - 10,
                  left: 0,
                  right: 0,
                  height: mascotHeight,
                  child: IgnorePointer(
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _heroAnimation,
                        child: Image.asset(
                          'assets/images/icon.png',
                          width: mascotWidth,
                          height: mascotHeight,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                        builder: (context, child) {
                          // Animasi masuk dari bawah.
                          final entry = Curves.easeOutCubic.transform(
                            _entryController.value,
                          );

                          // Animasi floating dan sway.
                          final sway = math.sin(
                            _floatController.value * math.pi * 2,
                          );

                          return Opacity(
                            opacity: _entryController.value,
                            child: Transform.translate(
                              offset: Offset(
                                sway * 9 * entry,
                                (1 - entry) * 145,
                              ),
                              child: Transform.rotate(
                                angle: sway * 0.035 * entry,
                                child: Transform.scale(
                                  scale: 0.94 + entry * 0.06,
                                  child: child,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // =========================
                // PANEL PUTIH
                // BERGERAK NAIK SAAT KEYBOARD MUNCUL
                // =========================

                AnimatedPositioned(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  top: keyboardPanelTop,
                  left: 0,
                  right: 0,
                  bottom: keyboardInset,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        24,
                        27,
                        24,
                        32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTabs(),
                          const SizedBox(height: 27),
                          Form(
                            key: _formKey,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: _isLogin
                                  ? KeyedSubtree(
                                      key: const ValueKey('login'),
                                      child: _buildLoginForm(),
                                    )
                                  : KeyedSubtree(
                                      key: const ValueKey('register'),
                                      child: _buildRegisterForm(),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// =========================
// HERO HEADER MOODESK
// =========================

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({
    required this.isLogin,
  });

  final bool isLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.buttonStart,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // DEKORASI LINGKARAN KANAN ATAS
          Positioned(
            top: -95,
            right: -45,
            child: Container(
              width: 205,
              height: 205,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // DEKORASI LINGKARAN BAGIAN BAWAH
          Positioned(
            bottom: -125,
            right: 65,
            child: Container(
              width: 205,
              height: 205,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.07),
                  width: 19,
                ),
              ),
            ),
          ),

          // SOFT BLUE LIGHT BLENDING
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 1.15),
                    radius: 1.25,
                    colors: [
                      const Color(0xFFA9E3FF).withOpacity(0.42),
                      const Color(0xFF91D6FF).withOpacity(0.22),
                      const Color(0xFF91D6FF).withOpacity(0.0),
                    ],
                    stops: const [
                      0.0,
                      0.45,
                      1.0,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // INFORMASI MOODESK
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 23, 25, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 43,
                      height: 43,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const MoodeskMark(size: 35),
                    ),
                    const SizedBox(width: 11),
                    const Text(
                      'Moodesk',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _MoodeskTypography.brand,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  isLogin
                      ? 'SELAMAT DATANG'
                      : 'MULAI PERJALANANMU',
                  style: const TextStyle(
                    color: Color(0xFFDCE7FF),
                    fontSize: _MoodeskTypography.caption,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  isLogin
                      ? 'Halo, kembali lagi!'
                      : 'Buat akunmu!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: _MoodeskTypography.pageTitle,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  width: 255,
                  child: Text(
                    isLogin
                        ? 'Masuk untuk melanjutkan progres dan rencana harianmu'
                        : 'Daftar dan mulai atur harimu dengan lebih terarah',
                    style: const TextStyle(
                      color: Color(0xFFDCE7FF),
                      fontSize: _MoodeskTypography.secondary,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}