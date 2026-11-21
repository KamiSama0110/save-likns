import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'package:save_links/core/utils/url_utils.dart';
import 'package:save_links/features/quick_save/quick_save_sheet.dart';

class ShareHandler {
  StreamSubscription<List<SharedMediaFile>>? _sub;
  bool _handling = false;

  Future<void> init(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    // Cold start: app launched by share intent.
    final initial = await ReceiveSharingIntent.instance.getInitialMedia();
    if (!context.mounted) return;
    await _handleShared(context, initial, messenger);

    // Warm start: app already open.
    _sub = ReceiveSharingIntent.instance.getMediaStream().listen((files) {
      if (!context.mounted) return;
      _handleShared(context, files, ScaffoldMessenger.maybeOf(context));
    });
  }

  Future<void> _handleShared(
    BuildContext context,
    List<SharedMediaFile> files,
    ScaffoldMessengerState? messenger,
  ) async {
    if (_handling || files.isEmpty) return;
    final text = files
        .map((f) => f.path)
        .where((p) => p.trim().isNotEmpty)
        .join(' ');
    final url = extractUrl(text);
    if (url == null) {
      await ReceiveSharingIntent.instance.reset();
      messenger?.showSnackBar(
        const SnackBar(content: Text('No encontré ningún link.')),
      );
      return;
    }

    _handling = true;
    try {
      if (context.mounted) {
        await QuickSaveSheet.show(context, initialText: text);
      }
    } finally {
      await ReceiveSharingIntent.instance.reset();
      _handling = false;
    }
  }

  void dispose() {
    _sub?.cancel();
  }
}

final shareHandlerProvider = Provider<ShareHandler>((ref) {
  final handler = ShareHandler();
  ref.onDispose(handler.dispose);
  return handler;
});
