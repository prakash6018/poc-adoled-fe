import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../core/http_client.dart';

class DeviceService {
  DeviceService({HttpClient? httpClient}) : _http = httpClient ?? HttpClient();

  final HttpClient _http;

  static const String _prefsDeviceIdKey = 'device_id';

  Future<String> _resolveDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        final idCandidate = android.id; // Build.ID (may not be unique)
        if ((idCandidate).isNotEmpty) return idCandidate;
      } else if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        if ((ios.identifierForVendor ?? '').isNotEmpty) return ios.identifierForVendor!;
      }
    } catch (_) {
      // ignore and fallback
    }

    final prefs = await SharedPreferences.getInstance();
    var persisted = prefs.getString(_prefsDeviceIdKey);
    if (persisted == null || persisted.isEmpty) {
      persisted = _generateUuid();
      await prefs.setString(_prefsDeviceIdKey, persisted);
    }
    return persisted;
  }

  // Expose device id for API calls that are device-scoped
  Future<String> getDeviceId() async {
    return _resolveDeviceId();
  }

  String _generateUuid() {
    // Simple UUID v4-ish fallback
    return '${DateTime.now().microsecondsSinceEpoch}-${100000 + (DateTime.now().millisecondsSinceEpoch % 899999)}';
  }

  Future<void> registerDevice({required String country, required String city}) async {
    final deviceId = await _resolveDeviceId();
    final uri = Uri.parse('$baseUrl${ApiPaths.registerDevice}');
    try {
      final resp = await _http.post(uri, body: {
        'deviceId': deviceId,
        'name': 'Flutter Player',
        'locationCountry': country,
        'locationCity': city,
      });
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Device registration failed: ${resp.statusCode} ${resp.body}');
      }
    } catch (e) {
      // ignore: avoid_print
      print('Device registration error: $e');
      // Do not block media loading; log and continue.
    }
  }
}


