import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_data.dart';
import '../data/models.dart';

/// The signed-in customer's personal data (Informasi Pribadi).
final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() => currentUser;

  /// Prototype login: keep the email or phone number the user typed.
  void signIn(String id) => state = id.contains('@')
      ? state.copyWith(email: id)
      : state.copyWith(phone: id);

  void save(UserProfile profile) => state = profile;
}

/// The customer's registered vehicles (Kendaraan Terdaftar).
final vehiclesProvider = NotifierProvider<VehiclesNotifier, List<Vehicle>>(
  VehiclesNotifier.new,
);

class VehiclesNotifier extends Notifier<List<Vehicle>> {
  @override
  List<Vehicle> build() => vehicles;

  /// Adds [vehicle], or replaces the one with the same id.
  void save(Vehicle vehicle) => state = state.any((v) => v.id == vehicle.id)
      ? [for (final v in state) v.id == vehicle.id ? vehicle : v]
      : [...state, vehicle];
}
