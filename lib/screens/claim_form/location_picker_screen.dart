import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class PickedLocation {
  const PickedLocation(this.latitude, this.longitude, this.address);
  final double latitude;
  final double longitude;
  final String? address;
}

/// Map screen opened by "Gunakan Lokasi Kejadian": tap the map (or use the
/// device GPS) to drop a pin, then confirm. The address is reverse-geocoded
/// and can still be edited manually on the form. Tiles: OpenStreetMap (free,
/// no API key; keep traffic light per the OSM tile usage policy).
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initialLat, this.initialLng});
  final double? initialLat;
  final double? initialLng;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const _jakarta = LatLng(-6.2088, 106.8456);

  final _map = MapController();
  LatLng? _pin;
  String? _address;
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLat != null && widget.initialLng != null) {
      _setPin(LatLng(widget.initialLat!, widget.initialLng!));
    } else {
      _useMyLocation();
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) {
          showSnack(
            context,
            'GPS tidak aktif. Pilih titik secara manual di peta.',
          );
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          showSnack(
            context,
            'Izin lokasi ditolak. Pilih titik secara manual di peta.',
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final here = LatLng(pos.latitude, pos.longitude);
      _map.move(here, 17);
      _setPin(here);
    } catch (_) {
      if (mounted) {
        showSnack(
          context,
          'Gagal mengambil lokasi. Pilih titik secara manual di peta.',
        );
      }
    }
  }

  Future<void> _setPin(LatLng point) async {
    setState(() {
      _pin = point;
      _resolving = true;
    });
    String? address;
    try {
      final places = await Geocoding(locale: const Locale('id', 'ID'))
          .placemarkFromCoordinates(point.latitude, point.longitude);
      if (places.isNotEmpty) {
        final p = places.first;
        address = [p.street, p.subLocality, p.locality, p.subAdministrativeArea]
            .whereType<String>()
            .where((s) => s.trim().isNotEmpty)
            .toSet()
            .join(', ');
      }
    } catch (_) {
      // Reverse geocoding needs network; the user can type the address.
    }
    if (!mounted || _pin != point) return;
    setState(() {
      _address = (address?.isEmpty ?? true) ? null : address;
      _resolving = false;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const TitleBar(title: 'Lokasi Kejadian'),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _pin ?? _jakarta,
                    initialZoom: _pin == null ? 12 : 17,
                    onTap: (_, point) => _setPin(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.nara.claim',
                    ),
                    if (_pin != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _pin!,
                            width: 40,
                            height: 40,
                            alignment: Alignment.topCenter,
                            child: const Icon(
                              Icons.location_on,
                              size: 40,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap contributors',
                      alignment: Alignment.bottomLeft,
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.small(
                    heroTag: null,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.accent,
                    onPressed: _useMyLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 72,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'Ketuk peta untuk menandai titik kejadian.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          BottomActionBar(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _pin == null
                            ? 'Belum ada titik dipilih.'
                            : _resolving
                            ? 'Mencari alamat...'
                            : _address ??
                                  'Alamat tidak ditemukan, isi manual di form.',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Gunakan Titik Ini',
                  icon: Icons.check,
                  onPressed: _pin == null || _resolving
                      ? null
                      : () => Navigator.of(context).pop(
                          PickedLocation(
                            _pin!.latitude,
                            _pin!.longitude,
                            _address,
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
