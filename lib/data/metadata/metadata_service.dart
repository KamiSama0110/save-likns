import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

class LinkMetadata {
  const LinkMetadata({
    this.title,
    this.description,
    this.author,
    this.thumbnailUrl,
  });

  final String? title;
  final String? description;
  final String? author;
  final String? thumbnailUrl;
}

class MetadataService {
  MetadataService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 6);
  static const _userAgent =
      'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';

  Future<LinkMetadata?> fetch(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme) return null;
      final response = await _client
          .get(uri, headers: {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 400) {
        return null;
      }
      return parse(response.body, baseUrl: response.request?.url ?? uri);
    } catch (_) {
      return null;
    }
  }

  LinkMetadata parse(String html, {required Uri baseUrl}) {
    final document = html_parser.parse(html);

    String? meta(String property) {
      final byProperty = document
          .querySelector('meta[property="$property"]')
          ?.attributes['content'];
      if (_hasText(byProperty)) return byProperty!.trim();
      final byName = document
          .querySelector('meta[name="$property"]')
          ?.attributes['content'];
      if (_hasText(byName)) return byName!.trim();
      return null;
    }

    String? resolveUrl(String? raw) {
      if (!_hasText(raw)) return null;
      final value = raw!.trim();
      final parsed = Uri.tryParse(value);
      if (parsed == null) return null;
      final resolved = parsed.hasScheme ? parsed : baseUrl.resolveUri(parsed);
      if (!resolved.hasScheme) return null;
      return resolved.toString();
    }

    final title = meta('og:title') ??
        meta('twitter:title') ??
        _textOrNull(document.querySelector('title')?.text);
    final description = meta('og:description') ??
        meta('twitter:description') ??
        meta('description');
    final author = meta('author') ?? meta('article:author');
    final thumbnail = resolveUrl(meta('og:image') ?? meta('twitter:image'));

    return LinkMetadata(
      title: _textOrNull(title),
      description: _textOrNull(description),
      author: _textOrNull(author),
      thumbnailUrl: thumbnail,
    );
  }

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  String? _textOrNull(String? value) {
    if (!_hasText(value)) return null;
    return value!.trim();
  }

  void dispose() {
    _client.close();
  }
}
