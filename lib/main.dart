import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/auth/login_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');
  runApp(const ProviderScope(child: EClaimApp()));
}

class EClaimApp extends StatelessWidget {
  const EClaimApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'E-Claim',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: const LoginScreen(),
  );
}
