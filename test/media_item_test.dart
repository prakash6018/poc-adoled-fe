import 'package:flutter_test/flutter_test.dart';
import 'package:ad_kiosk_player/models/media_item.dart';

void main() {
  test('MediaItem.fromJson parses relative URL and fields', () {
    final json = {
      'title': 'Sample Ad',
      'duration': 15,
      'country': 'IN',
      'city': 'Shimla',
      'file': {
        'url': '/uploads/sample.mp4',
        'mime': 'video/mp4',
      },
      'advertiser': {'id': 42, 'name': 'ACME'},
    };

    final item = MediaItem.fromJson(json);
    expect(item.title, 'Sample Ad');
    expect(item.duration, 15);
    expect(item.country, 'IN');
    expect(item.city, 'Shimla');
    expect(item.mime, 'video/mp4');
    expect(item.fileUrl.contains('http'), true);
    expect(item.advertiserId, '42');
    expect(item.advertiserName, 'ACME');
  });

  test('MediaItem.fromJson throws when file url missing', () {
    final json = {
      'title': 'Bad',
      'duration': 10,
      'file': {},
    };
    expect(() => MediaItem.fromJson(json), throwsA(isA<FormatException>()));
  });
}


