import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:save_links/core/utils/network_detector.dart';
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

  group('MetadataService.parseOEmbed', () {
    test('lee titulo, autor y miniatura', () {
      final service = MetadataService(client: MockClient((_) async => http.Response('', 200)));
      final data = service.parseOEmbed(
        jsonEncode({
          'title': 'Video',
          'author_name': 'Canal',
          'thumbnail_url': 'https://i.ytimg.com/vi/x/hq.jpg',
        }),
        SocialNetwork.youtube,
      );
      expect(data?.title, 'Video');
      expect(data?.author, 'Canal');
      expect(data?.thumbnailUrl, 'https://i.ytimg.com/vi/x/hq.jpg');
      service.dispose();
    });

    test('en X usa el texto del tweet como titulo', () {
      final service = MetadataService(client: MockClient((_) async => http.Response('', 200)));
      final data = service.parseOEmbed(
        jsonEncode({
          'author_name': 'Ana',
          'html': '<blockquote class="twitter-tweet"><p lang="es" dir="ltr">Hola mundo</p>&mdash; Ana</blockquote>',
        }),
        SocialNetwork.x,
      );
      expect(data?.title, 'Hola mundo');
      expect(data?.author, 'Ana');
      service.dispose();
    });

    test('devuelve null con JSON invalido', () {
      final service = MetadataService(client: MockClient((_) async => http.Response('', 200)));
      expect(service.parseOEmbed('no es json', SocialNetwork.youtube), isNull);
      expect(service.parseOEmbed('[]', SocialNetwork.youtube), isNull);
      service.dispose();
    });
  });

  group('MetadataService.fetch (redes sociales)', () {
    test('YouTube usa oEmbed y no pide la pagina', () async {
      final hosts = <String>[];
      final service = MetadataService(
        client: MockClient((request) async {
          hosts.add(request.url.host);
          return http.Response(
            jsonEncode({
              'title': 'Video',
              'author_name': 'Canal',
              'thumbnail_url': 'https://i.ytimg.com/vi/x/hq.jpg',
            }),
            200,
          );
        }),
      );
      final data = await service.fetch('https://www.youtube.com/watch?v=abc');
      expect(data?.title, 'Video');
      expect(data?.thumbnailUrl, isNotNull);
      expect(hosts, ['www.youtube.com']);
      expect(hosts.length, 1);
      service.dispose();
    });

    test('Instagram prueba otro User-Agent si el primero no da datos', () async {
      final agents = <String>[];
      final service = MetadataService(
        client: MockClient((request) async {
          final agent = request.headers['User-Agent'] ?? '';
          agents.add(agent);
          if (agent.startsWith('facebookexternalhit')) {
            return http.Response('<html><head><title>Instagram</title></head></html>', 200);
          }
          return http.Response(
            '<html><head>'
            '<meta property="og:title" content="Post de Ana" />'
            '<meta property="og:image" content="https://cdn.test/a.jpg" />'
            '</head></html>',
            200,
          );
        }),
      );
      final data = await service.fetch('https://www.instagram.com/p/abc/');
      expect(data?.title, 'Post de Ana');
      expect(data?.thumbnailUrl, 'https://cdn.test/a.jpg');
      expect(agents.length, 2);
      service.dispose();
    });

    test('descarta pantallas de login de Facebook', () async {
      final service = MetadataService(
        client: MockClient(
          (_) async => http.Response(
            '<html><head>'
            '<title>Facebook - log in or sign up</title>'
            '<meta property="og:image" content="https://static.test/logo.png" />'
            '</head></html>',
            200,
          ),
        ),
      );
      expect(await service.fetch('https://www.facebook.com/share/p/abc'), isNull);
      service.dispose();
    });

    test('en sitios normales no repite la peticion si ya hay datos', () async {
      var requests = 0;
      final service = MetadataService(
        client: MockClient((_) async {
          requests++;
          return http.Response(
            '<html><head><meta property="og:title" content="Solo titulo" /></head></html>',
            200,
          );
        }),
      );
      final data = await service.fetch('https://example.com/a');
      expect(data?.title, 'Solo titulo');
      expect(requests, 1);
      service.dispose();
    });

    test('decodifica UTF-8 aunque el servidor no indique charset', () async {
      final service = MetadataService(
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode('<html><head><meta property="og:title" content="Canción ñandú" /></head></html>'),
            200,
            headers: {'content-type': 'text/html'},
          ),
        ),
      );
      final data = await service.fetch('https://example.com/a');
      expect(data?.title, 'Canción ñandú');
      service.dispose();
    });
  });
}
