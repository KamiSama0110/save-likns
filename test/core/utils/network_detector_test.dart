import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:save_links/core/utils/network_detector.dart';

void main() {
  group('SocialNetwork.fromUrl', () {
    test('detects main social networks by domain', () {
      expect(
        SocialNetwork.fromUrl('https://www.instagram.com/p/abc'),
        SocialNetwork.instagram,
      );
      expect(
        SocialNetwork.fromUrl('https://www.tiktok.com/@u/video/1'),
        SocialNetwork.tiktok,
      );
      expect(
        SocialNetwork.fromUrl('https://x.com/user/status/1'),
        SocialNetwork.x,
      );
      expect(
        SocialNetwork.fromUrl('https://www.youtube.com/watch?v=1'),
        SocialNetwork.youtube,
      );
      expect(
        SocialNetwork.fromUrl('https://www.facebook.com/posts/1'),
        SocialNetwork.facebook,
      );
      expect(
        SocialNetwork.fromUrl('https://www.reddit.com/r/flutter'),
        SocialNetwork.reddit,
      );
      expect(
        SocialNetwork.fromUrl('https://www.threads.net/@u/post/1'),
        SocialNetwork.threads,
      );
      expect(
        SocialNetwork.fromUrl('https://www.linkedin.com/posts/1'),
        SocialNetwork.linkedin,
      );
      expect(
        SocialNetwork.fromUrl('https://www.pinterest.com/pin/1'),
        SocialNetwork.pinterest,
      );
      expect(
        SocialNetwork.fromUrl('https://t.me/somechannel/1'),
        SocialNetwork.telegram,
      );
    });

    test('detects short and alternate domains', () {
      expect(
        SocialNetwork.fromUrl('https://instagr.am/p/abc'),
        SocialNetwork.instagram,
      );
      expect(
        SocialNetwork.fromUrl('https://vm.tiktok.com/ZMhxxxx'),
        SocialNetwork.tiktok,
      );
      expect(
        SocialNetwork.fromUrl('https://twitter.com/user/status/1'),
        SocialNetwork.x,
      );
      expect(
        SocialNetwork.fromUrl('https://t.co/abc'),
        SocialNetwork.x,
      );
      expect(
        SocialNetwork.fromUrl('https://youtu.be/dQw4w9WgXcQ'),
        SocialNetwork.youtube,
      );
      expect(
        SocialNetwork.fromUrl('https://m.youtube.com/watch?v=1'),
        SocialNetwork.youtube,
      );
      expect(
        SocialNetwork.fromUrl('https://fb.watch/abc'),
        SocialNetwork.facebook,
      );
      expect(
        SocialNetwork.fromUrl('https://redd.it/abc'),
        SocialNetwork.reddit,
      );
      expect(
        SocialNetwork.fromUrl('https://threads.com/@u'),
        SocialNetwork.threads,
      );
      expect(
        SocialNetwork.fromUrl('https://lnkd.in/abc'),
        SocialNetwork.linkedin,
      );
      expect(
        SocialNetwork.fromUrl('https://pin.it/abc'),
        SocialNetwork.pinterest,
      );
    });

    test('returns other for unknown or invalid urls', () {
      expect(
        SocialNetwork.fromUrl('https://example.com/something'),
        SocialNetwork.other,
      );
      expect(SocialNetwork.fromUrl('not a url'), SocialNetwork.other);
    });

    test('exposes label, color and icon for networks', () {
      expect(SocialNetwork.instagram.label, 'Instagram');
      expect(SocialNetwork.instagram.color, const Color(0xFFFF6B9D));
      expect(SocialNetwork.instagram.icon, 'IG');
      expect(SocialNetwork.other.label, 'Otro');
      expect(SocialNetwork.x.icon, 'X');
    });
  });
}
