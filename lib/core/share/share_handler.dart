import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'package:save_links/core/utils/url_utils.dart';
import 'package:save_links/features/quick_save/quick_save_sheet.dart';

class ShareHandler {
  StreamSubscription<List<SharedMediaFile>>? _sub;
  bool _handling = false;
  String? _pendingText;

  Future<void> init(BuildContext context) async {
    if (_sub != null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);

    // Warm start: app already open. Subscribe first so nothing is missed
    // while the initial share (cold start) is being handled.
    _sub = ReceiveSharingIntent.instance.getMediaStream().listen((files) {
      if (!context.mounted) return;
      _handleShared(context, files, ScaffoldMessenger.maybeOf(context));
    });

    // Cold start: app launched by share intent.
    final initial = await ReceiveSharingIntent.instance.getInitialMedia();
    if (!context.mounted) return;
    // Not awaited: the sheet stays open until the user closes it.
    unawaited(_handleShared(context, initial, messenger));
  }

  Future<void> _handleShared(
    BuildContext context,
    List<SharedMediaFile> files,
    ScaffoldMessengerState? messenger,
  ) async {
    if (files.isEmpty) return;
    final text = files
        .map((f) => f.path)
        .where((p) => p.trim().isNotEmpty)
        .join(' ');

    if (extractUrl(text) == null) {
      await ReceiveSharingIntent.instance.reset();
      messenger?.showSnackBar(
        const SnackBar(content: Text('No encontré ningún link.')),
      );
      return;
    }

    if (_handling) {
      // Another share arrived while the quick-save sheet is open:
      // keep the latest one and open it as soon as the current one closes.
      _pendingText = text;
      await ReceiveSharingIntent.instance.reset();
      return;
    }

    _handling = true;
    try {
      String? next = text;
      while (next != null && context.mounted) {
        _pendingText = null;
        await QuickSaveSheet.show(context, initialText: next);
        next = _pendingText;
      }
    } finally {
      await ReceiveSharingIntent.instance.reset();
      _pendingText = null;
      _handling = false;
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}

final shareHandlerProvider = Provider<ShareHandler>((ref) {
  final handler = ShareHandler();
  ref.onDispose(handler.dispose);
  return handler;
});
