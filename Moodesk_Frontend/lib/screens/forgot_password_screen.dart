
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/moodesk_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _isSuccess = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // =========================================
  // KIRIM LINK RESET PASSWORD
  // =========================================

  Future<void> _sendResetLink() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    await _requestResetLink();
  }

  // =========================================
  // PROSES PERMINTAAN RESET PASSWORD
  // =========================================

  Future<void> _requestResetLink() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await AuthService.forgotPassword(
        email: _emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isSuccess = result['success'] == true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Terjadi kesalahan.',
            style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w500,
          ),
          ),  
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat terhubung ke server. Periksa koneksi.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
        ),
      );
    }
  }

  // =========================================
  // BUILD SCREEN
  // =========================================

  @override
  Widget build(BuildContext context) {
  // DETEKSI TEMA
  final isDark = Theme.of(context).brightness == Brightness.dark;

  // WARNA BACKGROUND
  final pageBackground = isDark
      ? const Color(0xFF111827)
      : AppColors.background;

  // WARNA INPUT
  final inputBackground = isDark
      ? const Color(0xFF1F2937)
      : Colors.white;

  // WARNA TEKS UTAMA
  final headingColor = isDark
      ? const Color(0xFFF3F4F6)
      : AppColors.ink;

  // WARNA TEKS SEKUNDER
  final secondaryTextColor = isDark
      ? const Color(0xFF9CA3AF)
      : AppColors.muted;

  // WARNA BORDER
  final fieldBorderColor = isDark
      ? const Color(0xFF374151)
      : AppColors.border;

  // WARNA BACKGROUND ICON
  final softSurfaceColor = isDark
      ? const Color(0xFF302D4F)
      : AppColors.purpleSoft;
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: headingColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 35, 25, 30),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ICON
                Center(
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: softSurfaceColor,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(
                      _isSuccess
                          ? Icons.mark_email_read_rounded
                          : Icons.lock_reset_rounded,
                      size: 39,
                      color: AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // JUDUL
                Text(
                  _isSuccess
                      ? 'Periksa Emailmu!'
                      : 'Lupa Kata Sandi?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: headingColor,
                  ),
                ),

                const SizedBox(height: 12),

                // DESKRIPSI
                Text(
                  _isSuccess
                      ? 'Jika email terdaftar, link untuk mengatur ulang kata sandi akan dikirim. Periksa kotak masuk emailmu.'
                      : 'Jangan khawatir! Masukkan email yang terhubung dengan akun Moodesk untuk menerima link reset kata sandi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.7,
                    color: secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 35),

                if (!_isSuccess) ...[
                  // LABEL EMAIL
                  Text(
                    'Email',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: headingColor,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // INPUT EMAIL
                  TextFormField(
                    controller: _emailController,

                    style: TextStyle(
                      color: headingColor,
                      fontSize: 14,
                    ),

                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _sendResetLink(),

                    decoration: InputDecoration(
                      hintText: 'nama@email.com',

                      hintStyle: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 14,
                      ),

                      prefixIcon: Icon(
                        Icons.mail_outline_rounded,
                        color: secondaryTextColor,
                      ),

                      filled: true,
                      fillColor: inputBackground,

                      errorStyle: TextStyle(
                        color: isDark
                            ? const Color(0xFFFF8A8A)
                            : AppColors.red,
                        fontSize: 12,
                      ),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(17),
                        borderSide: BorderSide(
                          color: fieldBorderColor,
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
                          width: 1.5,
                        ),
                      ),
                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email wajib diisi';
                      }

                      if (!RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(value.trim())) {
                        return 'Masukkan email yang benar';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 25),

                  // TOMBOL KIRIM LINK
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed:
                          _isLoading ? null : _sendResetLink,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Kirim Link Reset Password',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ] else ...[
                  // TOMBOL KIRIM ULANG LINK
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : _requestResetLink,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Kirim Ulang Link',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                // KEMBALI KE LOGIN
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Kembali ke halaman masuk',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
