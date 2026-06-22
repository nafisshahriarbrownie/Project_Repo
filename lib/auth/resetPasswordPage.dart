import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'loginPage.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool loading = false;

  final Color darkGreen = const Color(0xFF0B5A2A);
  final Color lightGreen = const Color(0xFFEFF4EA);
  final Color textGrey = const Color(0xFF555555);
  final Color pageBg = const Color(0xFFFCFCFA);

  final passwordRegex = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*?&]{6,}$',
  );

  Future<void> updatePassword() async {
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill both password fields')),
      );
      return;
    }

    if (!passwordRegex.hasMatch(password)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password must be at least 6 characters with letter and number',
          ),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );

      await Supabase.instance.client.auth.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully.')),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password update failed. Please open the reset link again.',
          ),
        ),
      );
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Widget inputBox({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isConfirm,
  }) {
    final obscure = isConfirm ? hideConfirmPassword : hidePassword;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      height: 57,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(
          fontSize: 15.5,
          color: Color(0xFF333333),
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(
            icon,
            color: Colors.grey.shade700,
            size: 22,
          ),
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                if (isConfirm) {
                  hideConfirmPassword = !hideConfirmPassword;
                } else {
                  hidePassword = !hidePassword;
                }
              });
            },
            icon: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: Colors.grey.shade700,
              size: 22,
            ),
          ),
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 14.5,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w400,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  Widget bottomShape() {
    return Positioned(
      bottom: -22,
      left: 0,
      right: 0,
      child: Opacity(
        opacity: 0.24,
        child: Container(
          height: 112,
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(95),
              topRight: Radius.circular(175),
            ),
          ),
        ),
      ),
    );
  }

  Widget titleSection() {
    return Column(
      children: [
        const SizedBox(height: 70),
        Image.asset(
          'assets/images/jorom_icon_transparent_clean.png',
          height: 82,
          width: 82,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          isAntiAlias: true,
        ),
        const SizedBox(height: 28),
        Text(
          'Set New Password',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: darkGreen,
            height: 1.05,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Create a new password for\nyour Jorom account',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.38,
            color: textGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget resetForm() {
    return Column(
      children: [
        const SizedBox(height: 32),
        inputBox(
          controller: passwordController,
          hint: 'New Password',
          icon: Icons.lock_outline,
          isConfirm: false,
        ),
        inputBox(
          controller: confirmPasswordController,
          hint: 'Confirm New Password',
          icon: Icons.lock_outline,
          isConfirm: true,
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 58,
          child: ElevatedButton(
            onPressed: loading ? null : updatePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: darkGreen,
              elevation: 5,
              shadowColor: darkGreen.withOpacity(0.28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: loading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.6,
                    ),
                  )
                : const Text(
                    'Update Password',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          },
          child: Text(
            'Back to Login',
            style: TextStyle(
              color: darkGreen,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 390,
            child: Stack(
              children: [
                bottomShape(),
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        titleSection(),
                        resetForm(),
                        const SizedBox(height: 54),
                      ],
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