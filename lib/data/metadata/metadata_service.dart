import 'dart:convert';
import 'dart:developer' as developer;

import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

import 'package:save_links/core/utils/network_detector.dart';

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
  static const _deadline = Duration(seconds: 15);
  static const _maxBodyBytes = 2 * 1024 * 1024;

  static const _browserUa =
      'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';
  // User-Agents used by link-preview crawlers. Many sites serve Open Graph
  // tags to them even when regular browsers get a login wall.
  static const _facebookBotUa =
      'facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)';
  static const _whatsappUa = 'WhatsApp/2.23.20.0';
  static const _twitterBotUa = 'Twitterbot/1.0';

  static const _socialNetworks = {
    SocialNetwork.instagram,
    SocialNetwork.facebook,
    SocialNetwork.threads,
    SocialNetwork.tiktok,
    SocialNetwork.x,
  };

  /// Titles that social networks return on login walls; they are useless.
  static const _genericTitles = {
    'instagram',
    'facebook',
    'tiktok',
    'threads',
    'x',
    'twitter',
    'log in to facebook',
    'facebook - log in or sign up',
    'facebook – log in or sign up',
  };

  /// Tries, in order: the network's official oEmbed endpoint, then Open Graph
  /// tags with different User-Agents. Returns `null` when nothing useful is
  /// found. Never throws.
  Future<LinkMetadata?> fetch(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme) return null;
      final network = SocialNetwork.fromUrl(url);
      final isSocial = _socialNetworks.contains(network);
      final clock = Stopwatch()..start();

      LinkMetadata? result;
      bool complete() => result?.title != null && result?.thumbnailUrl != null;

      result = _merge(result, await _fetchOEmbed(uri, network));
      if (complete()) return result;

      for (final userAgent in _userAgentsFor(network)) {
        if (clock.elapsed >= _deadline) break;
        result = _merge(
          result,
          await _fetchOpenGraph(uri, userAgent, network),
        );
        if (complete()) break;
        // Regular sites: one good response is enough.
        if (!isSocial && result != null) break;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  List<String> _userAgentsFor(SocialNetwork network) {
    switch (network) {
      case SocialNetwork.instagram:
      case SocialNetwork.facebook:
      case SocialNetwork.threads:
        return const [_facebookBotUa, _whatsappUa, _browserUa];
      case SocialNetwork.x:
        return const [_twitterBotUa, _facebookBotUa, _browserUa];
      default:
        return const [_browserUa, _facebookBotUa];
    }
  }

  Uri? _oEmbedUri(Uri target, SocialNetwork network) {
    final encoded = Uri.encodeQueryComponent(target.toString());
    switch (network) {
      case SocialNetwork.youtube:
        return Uri.parse('https://www.youtube.com/oembed?url=$encoded&format=json');
      case SocialNetwork.tiktok:
        return Uri.parse('https://www.tiktok.com/oembed?url=$encoded');
      case SocialNetwork.x:
        return Uri.parse('https://publish.twitter.com/oembed?url=$encoded&omit_script=true');
      case SocialNetwork.reddit:
        return Uri.parse('https://www.reddit.com/oembed?url=$encoded');
      default:
        return null;
    }
  }

  Future<LinkMetadata?> _fetchOEmbed(Uri target, SocialNetwork network) async {
    final endpoint = _oEmbedUri(target, network);
    if (endpoint == null) return null;
    try {
      final response = await _client.get(
        endpoint,
        headers: {'User-Agent': _browserUa, 'Accept': 'application/json'},
      ).timeout(_timeout);
      if (response.statusCode != 200) {
        _log('oembed ${endpoint.host} -> ${response.statusCode}');
        return null;
      }
      final data = parseOEmbed(
        utf8.decode(response.bodyBytes, allowMalformed: true),
        network,
      );
      _log('oembed ${endpoint.host} -> 200 title=${data?.title != null} '
          'image=${data?.thumbnailUrl != null}');
      return data;
    } catch (e) {
      _log('oembed ${endpoint.host} failed: $e');
      return null;
    }
  }

  Future<LinkMetadata?> _fetchOpenGraph(
    Uri uri,
    String userAgent,
    SocialNetwork network,
  ) async {
    final agentName = userAgent.split('/').first;
    try {
      final response = await _client.get(
        uri,
        headers: {
          'User-Agent': userAgent,
          'Accept': 'text/html,application/xhtml+xml',
          'Accept-Language': 'es,en;q=0.8',
        },
      ).timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 400) {
        _log('og [$agentName] ${uri.host} -> ${response.statusCode}');
        return null;
      }
      if (response.bodyBytes.length > _maxBodyBytes ||
          _isNonHtml(response.headers['content-type'])) {
        return null;
      }
      final parsed = parse(
        _decodeBody(response),
        baseUrl: response.request?.url ?? uri,
      );
      final cleaned = _clean(parsed, network);
      _log('og [$agentName] ${uri.host} -> ${response.statusCode} '
          'title=${cleaned?.title != null} image=${cleaned?.thumbnailUrl != null}');
      return cleaned;
    } catch (e) {
      _log('og [$agentName] ${uri.host} failed: $e');
      return null;
    }
  }

  bool _isNonHtml(String? contentType) {
    if (contentType == null) return false;
    final type = contentType.toLowerCase();
    return type.startsWith('image/') ||
        type.startsWith('video/') ||
        type.startsWith('audio/') ||
        type.contains('pdf') ||
        type.contains('octet-stream');
  }

  /// `http` decodes as latin1 when the server sends no charset, which breaks
  /// accents and emojis. Decode as UTF-8 unless another charset is declared.
  String _decodeBody(http.Response response) {
    final contentType = response.headers['content-type']?.toLowerCase() ?? '';
    final charset =
        RegExp(r'charset=([^;\s]+)').firstMatch(contentType)?.group(1);
    if (charset != null && charset != 'utf-8' && charset != 'utf8') {
      return response.body;
    }
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  /// Drops login-wall results (generic title) for social networks, so they do
  /// not replace a useful preview and the link can be retried later.
  LinkMetadata? _clean(LinkMetadata data, SocialNetwork network) {
    final title = data.title;
    if (title != null &&
        _socialNetworks.contains(network) &&
        _isGenericTitle(title)) {
      return null;
    }
    if (title == null &&
        data.description == null &&
        data.author == null &&
        data.thumbnailUrl == null) {
      return null;
    }
    return data;
  }

  bool _isGenericTitle(String title) {
    final t = title.trim().toLowerCase();
    if (_genericTitles.contains(t)) return true;
    return t.startsWith('log in') ||
        t.startsWith('login') ||
        t.startsWith('iniciar sesión') ||
        t.startsWith('inicia sesión') ||
        t.contains('log in or sign up') ||
        t.contains('inicia sesión o regístrate') ||
        t.contains('iniciar sesión o regístrate');
  }

  LinkMetadata? _merge(LinkMetadata? current, LinkMetadata? next) {
    if (next == null) return current;
    if (current == null) return next;
    return LinkMetadata(
      title: current.title ?? next.title,
      description: current.description ?? next.description,
      author: current.author ?? next.author,
      thumbnailUrl: current.thumbnailUrl ?? next.thumbnailUrl,
    );
  }

  LinkMetadata? parseOEmbed(String body, SocialNetwork network) {
    try {
      final json = jsonDecode(body);
      if (json is! Map) return null;
      var title = _textOrNull(json['title'] as String?);
      final author = _textOrNull(json['author_name'] as String?);
      final thumbnail = _textOrNull(json['thumbnail_url'] as String?);
      if (title == null && network == SocialNetwork.x) {
        final htmlText = json['html'];
        if (htmlText is String) title = _tweetText(htmlText);
      }
      if (title == null && author == null && thumbnail == null) return null;
      return LinkMetadata(title: title, author: author, thumbnailUrl: thumbnail);
    } catch (_) {
      return null;
    }
  }

  String? _tweetText(String htmlText) {
    final fragment = html_parser.parseFragment(htmlText);
    final text = _textOrNull(fragment.querySelector('blockquote p')?.text);
    if (text == null) return null;
    return text.length > 140 ? '${text.substring(0, 140)}…' : text;
  }

  void _log(String message) {
    developer.log(message, name: 'metadata');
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
