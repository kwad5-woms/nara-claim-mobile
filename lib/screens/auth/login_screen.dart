import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/account.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../home_shell.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Shared yellow logo panel ("Panel identitas E-Claim").
class LogoPanel extends StatelessWidget {
  const LogoPanel({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/images/logo_eclaim.png',
            width: 242,
            height: 91,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'ASURANSI KENDARAAN  /  CLAIMANT',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
      ],
    ),
  );
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  bool _obscure = true;
  bool _remember = true;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // Prototype: any valid input logs in with the mock account.
    ref.read(profileProvider.notifier).signIn(_id.text.trim());
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LogoPanel(),
              const SizedBox(height: 21),
              const PageHeading(
                title: 'Selamat datang',
                subtitle:
                    'Masuk untuk mengajukan dan memantau klaim kendaraan Anda.',
              ),
              const SizedBox(height: 21),
              const FieldLabel('Nomor HP atau email'),
              TextFormField(
                controller: _id,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Masukkan nomor HP atau email',
                  prefixIcon: Icon(Icons.mail_outline, size: 18),
                ),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  final isPhone = RegExp(r'^(\+62|0)8\d{7,12}$')
                      .hasMatch(value);
                  final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value);
                  return isPhone || isEmail
                      ? null
                      : 'Masukkan nomor HP atau email yang valid.';
                },
              ),
              const SizedBox(height: 12),
              const FieldLabel('Password'),
              TextFormField(
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: 'Masukkan password',
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v ?? '').length < 8
                    ? 'Password minimal 8 karakter.'
                    : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _remember,
                      onChanged: (v) => setState(() => _remember = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Ingat Saya', style: TextStyle(fontSize: 13)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordScreen(),
                      ),
                    ),
                    child: const Text(
                      'Lupa Password?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Masuk',
                icon: Icons.chevron_right,
                onPressed: _submit,
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Daftar Akun',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
              ),
              const SizedBox(height: 22),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Data Anda terlindungi',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
