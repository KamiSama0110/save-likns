import 'package:flutter/material.dart';

enum SocialNetwork {
  instagram(
    label: 'Instagram',
    color: Color(0xFFFF6B9D),
    icon: 'IG',
    domains: ['instagram.com', 'instagr.am'],
  ),
  tiktok(
    label: 'TikTok',
    color: Color(0xFF5CE1E6),
    icon: 'TT',
    domains: ['tiktok.com', 'vm.tiktok.com'],
  ),
  x(
    label: 'X',
    color: Color(0xFFFFFFFF),
    icon: 'X',
    domains: ['x.com', 'twitter.com', 't.co'],
  ),
  youtube(
    label: 'YouTube',
    color: Color(0xFFFF5C5C),
    icon: 'YT',
    domains: ['youtube.com', 'youtu.be', 'm.youtube.com'],
  ),
  facebook(
    label: 'Facebook',
    color: Color(0xFF4D96FF),
    icon: 'FB',
    domains: ['facebook.com', 'fb.watch', 'fb.me'],
  ),
  reddit(
    label: 'Reddit',
    color: Color(0xFFFF9F1C),
    icon: 'RD',
    domains: ['reddit.com', 'redd.it'],
  ),
  threads(
    label: 'Threads',
    color: Color(0xFFD4D4D4),
    icon: 'TH',
    domains: ['threads.net', 'threads.com'],
  ),
  linkedin(
    label: 'LinkedIn',
    color: Color(0xFF7AA7FF),
    icon: 'IN',
    domains: ['linkedin.com', 'lnkd.in'],
  ),
  pinterest(
    label: 'Pinterest',
    color: Color(0xFFFF8FA3),
    icon: 'PT',
    domains: ['pinterest.com', 'pin.it'],
  ),
  telegram(
    label: 'Telegram',
    color: Color(0xFF6EC6FF),
    icon: 'TG',
    domains: ['t.me'],
  ),
  other(
    label: 'Otro',
    color: Color(0xFFFFD93D),
    icon: '•',
    domains: [],
  );

  const SocialNetwork({
    required this.label,
    required this.color,
    required this.icon,
    required this.domains,
  });

  final String label;
  final Color color;
  final String icon;
  final List<String> domains;

  static SocialNetwork fromUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty) return SocialNetwork.other;
    var host = uri.host.toLowerCase();
    if (host.startsWith('www.')) {
      host = host.substring(4);
    }
    for (final network in SocialNetwork.values) {
      if (network == SocialNetwork.other) continue;
      for (final domain in network.domains) {
        if (host == domain || host.endsWith('.$domain')) {
          return network;
        }
      }
    }
    return SocialNetwork.other;
  }
}
