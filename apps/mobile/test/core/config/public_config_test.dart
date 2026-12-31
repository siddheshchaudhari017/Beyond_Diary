import 'package:beyond_diary/core/config/public_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PublicConfig parse(String url, {bool isRelease = false}) =>
      PublicConfig.parse(apiBaseUrl: url, isRelease: isRelease);

  test('accepts a local address in development', () {
    expect(parse('http://10.0.2.2:3000').apiBaseUrl.port, 3000);
  });

  for (final url in ['', 'api.example.com', 'ftp://example.com', 'https://']) {
    test('rejects "$url"', () {
      expect(() => parse(url), throwsFormatException);
    });
  }

  test('accepts public https in release', () {
    expect(
      parse('https://api.example.com', isRelease: true).apiBaseUrl.host,
      'api.example.com',
    );
  });

  for (final url in [
    'http://api.example.com',
    'https://localhost',
    'https://10.0.2.2',
  ]) {
    test('rejects "$url" in release', () {
      expect(() => parse(url, isRelease: true), throwsFormatException);
    });
  }
}
