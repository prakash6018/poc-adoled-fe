import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ad_models.dart';
import '../core/config.dart';

class ApiService {
  // Adjusted to match Strapi collection type for ads
  static const String apiEndpoint = '$baseUrl/api/ads?populate[advertiser]=true&populate[file]=true';
  static const Duration defaultTimeout = Duration(seconds: 30);

  static Future<List<AdMedia>> fetchAds() async {
    try {
      print('Fetching ads from: $apiEndpoint');
      
      final response = await http.get(
        Uri.parse(apiEndpoint),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(defaultTimeout);

      print('Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print('API Response received: ${jsonData['data'].length} ads');
        
        final apiResponse = ApiResponse.fromJson(jsonData);
        
        // Filter only video files
        final videoAds = apiResponse.data.where((ad) => 
          ad.file.mime.startsWith('video/')).toList();
        
        print('Filtered ${videoAds.length} video ads');
        
        return videoAds;
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load ads: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching ads: $e');
      throw Exception('Failed to fetch ads: $e');
    }
  }

  static String getVideoUrl(AdMedia ad) {
    return '$baseUrl${ad.file.url}';
  }

  // Device registration on startup
  static Future<Map<String, dynamic>> registerDevice({
    required String deviceId,
    String? ipAddress,
    String? appVersion,
    double? latitude,
    double? longitude,
    String? authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/devices/actions/register');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };
    final body = <String, dynamic>{
      'deviceId': deviceId,
      if (ipAddress != null) 'ipAddress': ipAddress,
      if (appVersion != null) 'appVersion': appVersion,
      if (latitude != null && longitude != null)
        'location': {
          'lat': latitude,
          'lng': longitude,
        },
    };

    try {
      final response = await http
          .post(uri, headers: headers, body: json.encode(body))
          .timeout(defaultTimeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      throw Exception('Device register failed: ${response.statusCode} - ${response.body}');
    } catch (e) {
      throw Exception('Device register error: $e');
    }
  }

  // Device heartbeat to update lastSeen, IP, diagnostics
  static Future<Map<String, dynamic>> heartbeat({
    required String deviceId,
    String? ipAddress,
    String? appVersion,
    Map<String, dynamic>? diagnostics,
    String? authToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/devices/heartbeat');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };
    final body = <String, dynamic>{
      'deviceId': deviceId,
      if (ipAddress != null) 'ipAddress': ipAddress,
      if (appVersion != null) 'appVersion': appVersion,
      if (diagnostics != null) 'diagnostics': diagnostics,
    };

    try {
      final response = await http
          .post(uri, headers: headers, body: json.encode(body))
          .timeout(defaultTimeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      throw Exception('Heartbeat failed: ${response.statusCode} - ${response.body}');
    } catch (e) {
      throw Exception('Heartbeat error: $e');
    }
  }

  // Fetch ads by geolocation (server-side filtering in Strapi)
  static Future<List<AdMedia>> fetchAdsNear({
    required double latitude,
    required double longitude,
    double? radiusMeters,
    DateTime? atTime,
    String? authToken,
  }) async {
    final params = <String, String>{
      'lat': latitude.toString(),
      'lng': longitude.toString(),
      if (radiusMeters != null) 'radius': radiusMeters.toString(),
      if (atTime != null) 'at': atTime.toUtc().toIso8601String(),
      // populate advertiser and file like existing endpoint
      'populate[advertiser]': 'true',
      'populate[file]': 'true',
    };

    final uri = Uri.parse('$baseUrl/api/ads/near').replace(queryParameters: params);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };

    try {
      final response = await http.get(uri, headers: headers).timeout(defaultTimeout);
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        final apiResponse = ApiResponse.fromJson(jsonData);
        final videoAds = apiResponse.data
            .where((ad) => ad.file.mime.startsWith('video/'))
            .toList();
        return videoAds;
      }
      throw Exception('fetchAdsNear failed: ${response.statusCode} - ${response.body}');
    } catch (e) {
      throw Exception('fetchAdsNear error: $e');
    }
  }

  // Fetch ads assigned for a device from Strapi
  static Future<List<AdMedia>> fetchAdsForDevice({
    required String deviceId,
    String? authToken,
  }) async {
    final params = <String, String>{
      'populate[advertiser]': 'true',
      'populate[file]': 'true',
    };
    final uri = Uri.parse('$baseUrl/api/ads/for-device/$deviceId').replace(queryParameters: params);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };

    try {
      final response = await http.get(uri, headers: headers).timeout(defaultTimeout);
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as Map<String, dynamic>;
        final apiResponse = ApiResponse.fromJson(jsonData);
        final videoAds = apiResponse.data
            .where((ad) => ad.file.mime.startsWith('video/'))
            .toList();
        return videoAds;
      }
      throw Exception('fetchAdsForDevice failed: ${response.statusCode} - ${response.body}');
    } catch (e) {
      throw Exception('fetchAdsForDevice error: $e');
    }
  }
}

class AdPlaylist {
  final List<AdMedia> ads;
  int currentIndex = 0;

  AdPlaylist(this.ads);

  AdMedia? get currentAd => ads.isEmpty ? null : ads[currentIndex];

  void next() {
    if (ads.isNotEmpty) {
      currentIndex = (currentIndex + 1) % ads.length;
    }
  }

  void previous() {
    if (ads.isNotEmpty) {
      currentIndex = currentIndex == 0 ? ads.length - 1 : currentIndex - 1;
    }
  }

  bool get isEmpty => ads.isEmpty;
  int get length => ads.length;

  void shuffle() {
    ads.shuffle();
    currentIndex = 0;
  }

  String getCurrentVideoUrl() {
    if (currentAd == null) return '';
    return ApiService.getVideoUrl(currentAd!);
  }
}