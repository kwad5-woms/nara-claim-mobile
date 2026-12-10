import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    showSnack(context, 'Tautan reset password telah dikirim ke email Anda.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const TitleBar(title: 'Lupa Password'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppCard(
                      color: AppColors.soft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lock_reset,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Atur ulang password',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Masukkan email yang Anda daftarkan. Kami akan mengirim tautan untuk mengatur ulang password Anda.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const FieldLabel('Email'),
                    TextFormField(
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Masukkan email',
                        prefixIcon: Icon(Icons.mail_outline, size: 18),
                      ),
                      validator: (v) =>
                          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(v?.trim() ?? '')
                          ? null
                          : 'Masukkan email yang valid.',
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      label: 'Kirim Tautan Reset',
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
