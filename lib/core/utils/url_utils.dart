final RegExp _urlRegex = RegExp(r'https?://[^\s]+');
const Set<String> _trackingParams = {
  'fbclid',
  'igsh',
  'igshid',
  'si',
  'feature',
};
const Set<String> _xTrackingParams = {'s', 't'};

String? extractUrl(String text) {
  final match = _urlRegex.firstMatch(text);
  if (match == null) return null;
  var url = match.group(0)!;
  url = url.replaceAll(RegExp(r'[.,;)!?\]]+$'), '');
  return url.isEmpty ? null : url;
}

String normalizeUrl(String url) {
  final trimmed = url.trim();
  final uri = Uri.tryParse(trimmed);
  if (uri == null || uri.host.isEmpty) {
    return trimmed.toLowerCase();
  }

  var host = uri.host.toLowerCase();
  if (host.startsWith('www.')) {
    host = host.substring(4);
  }

  var path = uri.path;
  if (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  if (path == '/') {
    path = '';
  }

  final params = Map<String, String>.from(uri.queryParameters);
  final isXHost = host == 'x.com' || host == 'twitter.com';
  params.removeWhere((key, _) {
    final lower = key.toLowerCase();
    if (lower.startsWith('utm_')) return true;
    if (_trackingParams.contains(lower)) return true;
    if (isXHost && _xTrackingParams.contains(lower)) return true;
    return false;
  });

  final sortedKeys = params.keys.toList()..sort();
  final query = sortedKeys
      .map((k) => '${Uri.encodeQueryComponent(k)}=${Uri.encodeQueryComponent(params[k]!)}')
      .join('&');

  final buffer = StringBuffer(host)..write(path);
  if (query.isNotEmpty) {
    buffer
      ..write('?')
      ..write(query);
  }
  return buffer.toString();
}
