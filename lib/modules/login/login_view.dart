import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'login_controller.dart';
import '../../routes/app_routes.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // Design system
  static const Color _navy = Color(0xFF22396F);
  static const Color _yellow = Color(0xFFFDC732);
  static const Color _background = Color(0xFFF8F9FB);
  static const Color _fieldFill = Color(0xFFF1F3F6);

  // Controller lama (backend) dipakai apa adanya
  final LoginController controller = Get.find<LoginController>();

  // State khusus tampilan (tidak menyentuh controller)
  bool _isPasswordHidden = true;
  bool _isLoading = false;

  Future<void> _onLoginPressed() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final isEmpty = controller.emailController.text.trim().isEmpty ||
        controller.passwordController.text.isEmpty;

    // Field kosong: serahkan ke validasi di controller, tanpa spinner
    if (isEmpty) {
      controller.login();
      return;
    }

    setState(() => _isLoading = true);
    try {
      await Future.sync(() => controller.login());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: _navy.withOpacity(0.7),
        fontWeight: FontWeight.w400,
      ),
      floatingLabelStyle: const TextStyle(
        color: _navy,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: _fieldFill,
      prefixIcon: Icon(prefixIcon, color: _navy),
      suffixIcon: suffixIcon,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: _border(Colors.transparent),
      enabledBorder: _border(Colors.transparent),
      focusedBorder: _border(_navy, width: 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [

          // ===== Konten Utama =====
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 56),

                          // ===== Header =====
                          const Text(
                            'Selamat Datang\nKembali!',
                            style: TextStyle(
                              fontSize: 34,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                              color: _navy,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Masuk untuk melanjutkan ke akun kamu.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: _navy.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 40),

                          // ===== Form Input =====
                          TextField(
                            controller: controller.emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(color: _navy),
                            cursorColor: _navy,
                            decoration: _inputDecoration(
                              label: 'Email',
                              prefixIcon: Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: controller.passwordController,
                            obscureText: _isPasswordHidden,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _onLoginPressed(),
                            style: const TextStyle(color: _navy),
                            cursorColor: _navy,
                            decoration: _inputDecoration(
                              label: 'Password',
                              prefixIcon: Icons.lock_outline,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _isPasswordHidden = !_isPasswordHidden,
                                ),
                                icon: Icon(
                                  _isPasswordHidden
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: _navy,
                                ),
                              ),
                            ),
                          ),

                          // ===== Lupa Password =====
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                Get.snackbar(
                                  'Lupa Password',
                                  'Fitur ini belum tersedia.',
                                  snackPosition: SnackPosition.BOTTOM,
                                  margin: const EdgeInsets.all(16),
                                );
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: _navy,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text(
                                'Lupa Password?',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ===== Tombol Login =====
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _onLoginPressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _yellow,
                                disabledBackgroundColor: _yellow,
                                foregroundColor: _navy,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(_navy),
                                      ),
                                    )
                                  : const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                            ),
                          ),

                          const Spacer(),

                          // ===== Footer =====
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Belum punya akun? ',
                                    style: TextStyle(
                                      color: _navy.withOpacity(0.7),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Get.toNamed(Routes.REGISTER),
                                    child: const Text(
                                      'Daftar di sini',
                                      style: TextStyle(
                                        color: _navy,
                                        fontWeight: FontWeight.w900,
                                      ),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
