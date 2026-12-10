import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_data.dart';

/// Email or phone number the user signed in with (shown on Profil).
final loginIdProvider = NotifierProvider<LoginIdNotifier, String>(
  LoginIdNotifier.new,
);

class LoginIdNotifier extends Notifier<String> {
  @override
  String build() => currentUser.email;

  void set(String id) => state = id;
}
