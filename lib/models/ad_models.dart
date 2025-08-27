class ApiResponse {
  final List<AdMedia> data;
  final Meta meta;

  ApiResponse({
    required this.data,
    required this.meta,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      data: (json['data'] as List)
          .map((item) => AdMedia.fromJson(item))
          .toList(),
      meta: Meta.fromJson(json['meta']),
    );
  }
}

class AdMedia {
  final int id;
  final String documentId;
  final String title;
  final int duration;
  final String createdAt;
  final String updatedAt;
  final String publishedAt;
  final Advertiser advertiser;
  final MediaFile file;

  AdMedia({
    required this.id,
    required this.documentId,
    required this.title,
    required this.duration,
    required this.createdAt,
    required this.updatedAt,
    required this.publishedAt,
    required this.advertiser,
    required this.file,
  });

  factory AdMedia.fromJson(Map<String, dynamic> json) {
    return AdMedia(
      id: json['id'],
      documentId: json['documentId'],
      title: json['title'],
      duration: json['duration'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      publishedAt: json['publishedAt'],
      advertiser: Advertiser.fromJson(json['advertiser']),
      file: MediaFile.fromJson(json['file']),
    );
  }

  String getVideoUrl(String baseUrl) {
    return '$baseUrl${file.url}';
  }
}

class Advertiser {
  final int id;
  final String documentId;
  final String name;
  final String email;
  final String? company;
  final String? phone;
  final String createdAt;
  final String updatedAt;
  final String publishedAt;

  Advertiser({
    required this.id,
    required this.documentId,
    required this.name,
    required this.email,
    this.company,
    this.phone,
    required this.createdAt,
    required this.updatedAt,
    required this.publishedAt,
  });

  factory Advertiser.fromJson(Map<String, dynamic> json) {
    return Advertiser(
      id: json['id'],
      documentId: json['documentId'],
      name: json['name'],
      email: json['email'],
      company: json['company'],
      phone: json['phone'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      publishedAt: json['publishedAt'],
    );
  }
}

class MediaFile {
  final int id;
  final String documentId;
  final String name;
  final String? alternativeText;
  final String? caption;
  final int? width;
  final int? height;
  final Map<String, dynamic>? formats;
  final String hash;
  final String ext;
  final String mime;
  final double size;
  final String url;
  final String? previewUrl;
  final String provider;
  final Map<String, dynamic>? providerMetadata;
  final String createdAt;
  final String updatedAt;
  final String publishedAt;

  MediaFile({
    required this.id,
    required this.documentId,
    required this.name,
    this.alternativeText,
    this.caption,
    this.width,
    this.height,
    this.formats,
    required this.hash,
    required this.ext,
    required this.mime,
    required this.size,
    required this.url,
    this.previewUrl,
    required this.provider,
    this.providerMetadata,
    required this.createdAt,
    required this.updatedAt,
    required this.publishedAt,
  });

  factory MediaFile.fromJson(Map<String, dynamic> json) {
    return MediaFile(
      id: json['id'],
      documentId: json['documentId'],
      name: json['name'],
      alternativeText: json['alternativeText'],
      caption: json['caption'],
      width: json['width'],
      height: json['height'],
      formats: json['formats'],
      hash: json['hash'],
      ext: json['ext'],
      mime: json['mime'],
      size: json['size'].toDouble(),
      url: json['url'],
      previewUrl: json['previewUrl'],
      provider: json['provider'],
      providerMetadata: json['provider_metadata'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      publishedAt: json['publishedAt'],
    );
  }
}

class Meta {
  final Pagination pagination;

  Meta({required this.pagination});

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class Pagination {
  final int page;
  final int pageSize;
  final int pageCount;
  final int total;

  Pagination({
    required this.page,
    required this.pageSize,
    required this.pageCount,
    required this.total,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'],
      pageSize: json['pageSize'],
      pageCount: json['pageCount'],
      total: json['total'],
    );
  }
}