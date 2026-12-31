import 'package:flutter_test/flutter_test.dart';

import 'package:club_10_10/config/config.dart';

void main() {
  test('exposes the configured backend API URL', () {
    expect(AppConfig.baseUrl, 'https://84.21.171.5');
    expect(AppConfig.apiBaseUrl, 'https://84.21.171.5/api/goep/v1');
  });

  test('builds storage URLs for backend files', () {
    expect(AppConfig.getImageUrl('profile/photo.png'),
        'https://84.21.171.5/storage/profile/photo.png');
    expect(AppConfig.getImageUrl('https://84.21.171.5/storage/photo.png'),
        'https://84.21.171.5/storage/photo.png');
  });
}
