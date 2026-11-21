import 'package:flutter_test/flutter_test.dart';
import 'package:save_links/core/utils/url_utils.dart';

void main() {
  group('extractUrl', () {
    test('extracts first url from plain text', () {
      const text = 'Mira esto https://instagram.com/p/abc123 increíble';
      expect(extractUrl(text), 'https://instagram.com/p/abc123');
    });

    test('returns null when there is no url', () {
      expect(extractUrl('solo texto sin enlaces'), isNull);
    });

    test('takes the first url when multiple are present', () {
      const text = 'https://x.com/a y también https://tiktok.com/b';
      expect(extractUrl(text), 'https://x.com/a');
    });

    test('strips trailing punctuation', () {
      expect(extractUrl('Mira (https://example.com/path).'), 'https://example.com/path');
      expect(extractUrl('Link: https://example.com/a,b!'), 'https://example.com/a,b');
    });

    test('extracts short links from captions', () {
      const text = 'Caption largo #tag https://youtu.be/dQw4w9WgXcQ?si=abc';
      expect(
        extractUrl(text),
        'https://youtu.be/dQw4w9WgXcQ?si=abc',
      );
    });
  });

  group('normalizeUrl', () {
    test('lowercases host, removes www, fragment and trailing slash', () {
      expect(
        normalizeUrl('https://WWW.Instagram.com/p/AbC/'),
        'instagram.com/p/AbC',
      );
      expect(
        normalizeUrl('https://example.com/path/#section'),
        'example.com/path',
      );
    });

    test('removes common tracking parameters', () {
      expect(
        normalizeUrl(
          'https://www.instagram.com/reel/xyz/?utm_source=ig&igsh=abc&fbclid=1&keep=ok',
        ),
        'instagram.com/reel/xyz?keep=ok',
      );
    });

    test('removes si and feature tracking params', () {
      expect(
        normalizeUrl('https://youtu.be/dQw4w9WgXcQ?si=TOKEN&feature=share'),
        'youtu.be/dQw4w9WgXcQ',
      );
    });

    test('removes s and t params only for x.com and twitter.com', () {
      expect(
        normalizeUrl('https://x.com/user/status/1?s=20&t=abc'),
        'x.com/user/status/1',
      );
      expect(
        normalizeUrl('https://twitter.com/user/status/1?s=20&t=abc&ref=1'),
        'twitter.com/user/status/1?ref=1',
      );
      expect(
        normalizeUrl('https://example.com/post?s=20&t=abc'),
        'example.com/post?s=20&t=abc',
      );
    });

    test('normalizes short/tiktok vm links and keeps path', () {
      expect(
        normalizeUrl('https://vm.tiktok.com/ZMhxxxx/?utm_medium=share'),
        'vm.tiktok.com/ZMhxxxx',
      );
      expect(
        normalizeUrl('https://redd.it/abc123/'),
        'redd.it/abc123',
      );
    });
  });
}
