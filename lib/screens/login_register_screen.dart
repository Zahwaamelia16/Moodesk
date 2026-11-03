
import 'package:flutter/material.dart';

import '../core/moodesk_controller.dart';
import 'check_in_screen.dart';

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

class _LoginRegisterScreenState extends State<LoginRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _agreeTerms = false;

  static const Color primary = Color(0xFF2859DC);
  static const Color blue = Color(0xFF3979EA);
  static const Color ink = Color(0xFF303B4D);
  static const Color muted = Color(0xFF98A3B2);
  static const Color border = Color(0xFFE7EBF1);

  // Akun demo disimpan sementara selama aplikasi berjalan.
  static final Map<String, _DemoAccount> _accounts = {};

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _changeMode(bool login) {
    setState(() {
      _isLogin = login;
      _obscurePassword = true;
    });

    _formKey.currentState?.reset();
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
      ),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    if (_isLogin) {
      _login(email, password);
    } else {
      _register(email, password);
    }
  }

  void _register(String email, String password) {
    if (!_agreeTerms) {
      _showMessage(
        'Silakan setujui Syarat & Ketentuan terlebih dahulu.',
      );
      return;
    }

    if (_accounts.containsKey(email)) {
      _showMessage('Email sudah terdaftar. Silakan masuk.');
      return;
    }

    _accounts[email] = _DemoAccount(
      name: _nameController.text.trim(),
      email: email,
      password: password,
    );

    setState(() {
      _isLogin = true;
      _agreeTerms = false;
      _obscurePassword = true;
      _passwordController.clear();
    });

    _showMessage('Pendaftaran berhasil. Silakan masuk.');
  }

  void _login(String email, String password) {
    final account = _accounts[email];

    if (account == null) {
      _showMessage(
        'Akun belum terdaftar. Silakan daftar terlebih dahulu.',
      );
      return;
    }

    if (account.password != password) {
      _showMessage('Kata sandi yang kamu masukkan salah.');
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => CheckInScreen(
          controller: widget.controller,
          isInitial: true,
        ),
      ),
    );
  }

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
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isPassword && _obscurePassword,
          validator: validator,
          autocorrect: false,
          textCapitalization: TextCapitalization.none,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: muted,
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
                      color: muted,
                    ),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFFAFBFD),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: primary,
                width: 1.4,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            errorStyle: const TextStyle(fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F8),
        borderRadius: BorderRadius.circular(13),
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
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: selected ? primary : muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        _buildField(
          label: 'Email',
          hint: 'nama@email.com',
          icon: Icons.mail_outline_rounded,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        const SizedBox(height: 17),
        _buildField(
          label: 'Kata sandi',
          hint: 'Masukkan kata sandi',
          icon: Icons.lock_outline_rounded,
          controller: _passwordController,
          validator: _validatePassword,
          isPassword: true,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    activeColor: primary,
                    visualDensity: VisualDensity.compact,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                  ),
                  const Text(
                    'Ingat saya',
                    style: TextStyle(
                      fontSize: 10,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                _showMessage(
                  'Fitur lupa kata sandi belum tersedia.',
                );
              },
              child: const Text(
                'Lupa kata sandi?',
                style: TextStyle(
                  fontSize: 10,
                  color: primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        _buildSubmitButton(),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Belum punya akun? ',
              style: TextStyle(
                fontSize: 11,
                color: muted,
              ),
            ),
            GestureDetector(
              onTap: () => _changeMode(false),
              child: const Text(
                'Daftar gratis',
                style: TextStyle(
                  fontSize: 11,
                  color: primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      children: [
        _buildField(
          label: 'Nama lengkap',
          hint: 'Contoh: Amalia Putri',
          icon: Icons.person_outline_rounded,
          controller: _nameController,
          validator: _validateName,
        ),
        const SizedBox(height: 16),
        _buildField(
          label: 'Email',
          hint: 'nama@email.com',
          icon: Icons.mail_outline_rounded,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
        const SizedBox(height: 16),
        _buildField(
          label: 'Kata sandi',
          hint: 'Minimal 8 karakter',
          icon: Icons.lock_outline_rounded,
          controller: _passwordController,
          validator: _validatePassword,
          isPassword: true,
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Checkbox(
              value: _agreeTerms,
              activeColor: primary,
              visualDensity: VisualDensity.compact,
              onChanged: (value) {
                setState(() {
                  _agreeTerms = value ?? false;
                });
              },
            ),
            const Expanded(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontSize: 10,
                    color: muted,
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(text: 'Saya menyetujui '),
                    TextSpan(
                      text: 'Syarat & Ketentuan',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(text: ' dan '),
                    TextSpan(
                      text: 'Kebijakan Privasi.',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        _buildSubmitButton(),
        const SizedBox(height: 21),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Sudah punya akun? ',
              style: TextStyle(
                fontSize: 11,
                color: muted,
              ),
            ),
            GestureDetector(
              onTap: () => _changeMode(true),
              child: const Text(
                'Masuk di sini',
                style: TextStyle(
                  fontSize: 11,
                  color: primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [primary, blue],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.20),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _submit,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isLogin ? 'Masuk' : 'Buat akun',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _AuthHeader(isLogin: _isLogin),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 23, 24, 25),
                child: Column(
                  children: [
                    _buildTabs(),
                    const SizedBox(height: 25),
                    Form(
                      key: _formKey,
                      child: _isLogin
                          ? _buildLoginForm()
                          : _buildRegisterForm(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.isLogin});

  final bool isLogin;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: SizedBox(
        height: 268,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF2859DC),
                    Color(0xFF3979EA),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              top: -110,
              right: -45,
              child: Container(
                width: 205,
                height: 205,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -110,
              right: 75,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.06),
                    width: 18,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 28, 26, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.smart_toy_rounded,
                          color: Color(0xFF2859DC),
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'Moodesk',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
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
                      color: Color(0xFFD3DFFF),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isLogin ? 'Halo, kembali lagi!' : 'Buat akunmu',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 260,
                    child: Text(
                      isLogin
                          ? 'Masuk untuk melanjutkan progres dan rencana harianmu.'
                          : 'Daftar dan mulai atur harimu dengan lebih tenang.',
                      style: const TextStyle(
                        color: Color(0xFFD5E1FF),
                        fontSize: 11,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 23,
              bottom: 23,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.smart_toy_rounded,
                    color: Colors.white,
                    size: 69,
                  ),
                  Positioned(
                    top: -14,
                    right: 12,
                    child: Transform.rotate(
                      angle: 0.3,
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoAccount {
  const _DemoAccount({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;
}
