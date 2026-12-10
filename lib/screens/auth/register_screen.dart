import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _obscure = true;

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Wajib diisi.' : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    showSnack(context, 'Akun berhasil dibuat. Silakan masuk.');
    Navigator.of(context).pop();
  }

  Widget _field(
    String label,
    String hint,
    IconData icon, {
    TextInputType? type,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        TextFormField(
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 18),
          ),
          validator: validator ?? _required,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const TitleBar(title: 'Daftar Akun'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      color: AppColors.soft,
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.person_add_alt_outlined,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Buat akun E-Claim',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Daftar untuk melaporkan kejadian dan mengikuti perkembangan klaim Anda.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _field(
                      'Nama lengkap',
                      'Masukkan nama lengkap',
                      Icons.person_outline,
                    ),
                    _field(
                      'Nomor HP',
                      'Masukkan nomor HP',
                      Icons.phone_outlined,
                      type: TextInputType.phone,
                    ),
                    _field(
                      'Email',
                      'Masukkan email',
                      Icons.mail_outline,
                      type: TextInputType.emailAddress,
                    ),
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
                          ? 'Gunakan minimal 8 karakter.'
                          : null,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gunakan minimal 8 karakter.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Daftar Akun',
                      icon: Icons.chevron_right,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      label: 'Kembali ke Masuk',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
