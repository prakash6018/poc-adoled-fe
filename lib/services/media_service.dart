import 'dart:convert';

import '../core/config.dart';
import '../core/http_client.dart';
import '../models/media_item.dart';

class MediaService {
  MediaService({HttpClient? httpClient}) : _http = httpClient ?? HttpClient();

  final HttpClient _http;

  Future<List<MediaItem>> fetchByLocation({required String country, required String city}) async {
    final uri = Uri.parse('$baseUrl${ApiPaths.mediasByLocation}')
        .replace(queryParameters: {
      'country': country,
      'city': city,
    });

    try {
      final resp = await _http.get(uri);
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to fetch medias: ${resp.statusCode} ${resp.body}');
      }
      final decoded = jsonDecode(resp.body);
      if (decoded is! List) {
        throw Exception('Unexpected response format');
      }
      final List<MediaItem> items = [];
      for (final item in decoded) {
        try {
          final media = MediaItem.fromJson(Map<String, dynamic>.from(item as Map), baseUrl);
          if (media.fileUrl == null || media.fileUrl!.isEmpty) {
            // ignore: avoid_print
            print('Skipping media with missing file URL');
            continue;
          }
          items.add(media);
        } catch (e) {
          // ignore: avoid_print
          print('Skipping malformed media item: $e');
        }
      }
      return items;
    } catch (e) {
      // ignore: avoid_print
      print('Media fetch error: $e');
      rethrow;
    }
  }
}


