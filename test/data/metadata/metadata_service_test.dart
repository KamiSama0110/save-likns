import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:save_links/data/metadata/metadata_service.dart';

void main() {
  group('MetadataService.parse', () {
    test('extracts og tags and resolves relative image', () {
      final service = MetadataService(client: MockClient((_) async => http.Response('', 200)));
      final metadata = service.parse(
        '''
        <html><head>
          <meta property="og:title" content="Título OG" />
          <meta property="og:description" content="Desc" />
          <meta property="og:image" content="/img/thumb.jpg" />
          <meta name="author" content="Autor" />
        </head></html>
        ''',
        baseUrl: Uri.parse('https://example.com/post/1'),
      );
      expect(metadata.title, 'Título OG');
      expect(metadata.description, 'Desc');
      expect(metadata.author, 'Autor');
      expect(metadata.thumbnailUrl, 'https://example.com/img/thumb.jpg');
      service.dispose();
    });

    test('falls back to twitter tags and title element', () {
      final service = MetadataService(client: MockClient((_) async => http.Response('', 200)));
      final metadata = service.parse(
        '''
        <html><head>
          <meta name="twitter:title" content="Título Twitter" />
          <meta name="twitter:image" content="https://cdn.test/a.jpg" />
          <title>Fallback title</title>
        </head></html>
        ''',
        baseUrl: Uri.parse('https://example.com'),
      );
      expect(metadata.title, 'Título Twitter');
      expect(metadata.thumbnailUrl, 'https://cdn.test/a.jpg');
      service.dispose();
    });

    test('falls back to document title when no og/twitter title', () {
      final service = MetadataService(client: MockClient((_) async => http.Response('', 200)));
      final metadata = service.parse(
        '<html><head><title>Solo título</title></head></html>',
        baseUrl: Uri.parse('https://example.com'),
      );
      expect(metadata.title, 'Solo título');
      expect(metadata.thumbnailUrl, isNull);
      service.dispose();
    });
  });

  group('MetadataService.fetch', () {
    test('returns metadata on successful response', () async {
      final service = MetadataService(
        client: MockClient((request) async {
          expect(request.headers['User-Agent'], isNotEmpty);
          return http.Response(
            '<html><head><meta property="og:title" content="Ok" /></head></html>',
            200,
          );
        }),
      );
      final metadata = await service.fetch('https://example.com/a');
      expect(metadata?.title, 'Ok');
      service.dispose();
    });

    test('returns null on http error or exception', () async {
      final failing = MetadataService(
        client: MockClient((_) async => http.Response('nope', 500)),
      );
      expect(await failing.fetch('https://example.com/a'), isNull);
      failing.dispose();

      final throwing = MetadataService(
        client: MockClient((_) async => throw Exception('offline')),
      );
      expect(await throwing.fetch('https://example.com/a'), isNull);
      throwing.dispose();
    });
  });
}
