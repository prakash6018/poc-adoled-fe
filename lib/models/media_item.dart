class MediaItem {
  final String title;
  final int? duration;
  final String? country;
  final String? city;
  final String? fileUrl;
  final String? mime;

  MediaItem({required this.title, this.duration, this.country, this.city, this.fileUrl, this.mime});

  factory MediaItem.fromJson(Map<String, dynamic> j, String baseUrl) {
    final file = j['file'] as Map<String, dynamic>?;
    final url = file?['url'] as String?;
    String? absoluteUrl;
    if (url != null) {
      absoluteUrl = url.startsWith('http') ? url : _joinBase(baseUrl, url);
    }
    return MediaItem(
      title: (j['title'] ?? '').toString(),
      duration: (j['duration'] as num?)?.toInt(),
      country: j['country'] as String?,
      city: j['city'] as String?,
      fileUrl: absoluteUrl,
      mime: file?['mime'] as String?,
    );
  }

  static String _joinBase(String base, String path) {
    final b = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final p = path.startsWith('/') ? path : '/$path';
    return '$b$p';
  }
}


