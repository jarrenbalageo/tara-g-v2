import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/offline/outbox_processor.dart';

class SyncCoordinator with WidgetsBindingObserver {
  SyncCoordinator({
    required this.connectivity,
    required this.outbox,
    required this.gpsQueue,
    this.uploadGps,
    this.syncSaves,
    this.currentUserId,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  final ConnectivityMonitor connectivity;
  final OutboxProcessor outbox;
  final GpsQueue gpsQueue;
  final Future<void> Function(GpsCapture capture)? uploadGps;
  final Future<void> Function()? syncSaves;
  final Future<String?> Function()? currentUserId;
  final DateTime Function() now;

  StreamSubscription<bool>? _subscription;
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _subscription = connectivity.onOnline.listen((online) {
      if (online) {
        unawaited(refresh());
      }
    });
  }

  Future<void> stop() async {
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> refresh() async {
    if (!await connectivity.isOnline) return;
    String? userId;
    if (currentUserId != null) {
      userId = await currentUserId!();
      if (userId == null || userId.isEmpty) return;
    }
    await gpsQueue.dropExpired(now: now());
    await outbox.processPending();
    try {
      await syncSaves?.call();
    } catch (error) {
      debugPrint('Saved destinations sync failed: $error');
    }
    final upload = uploadGps;
    if (upload == null) return;
    final pending = await gpsQueue.pending(now: now(), userId: userId);
    for (final capture in pending) {
      try {
        await upload(capture);
        await gpsQueue.remove(capture.idempotencyKey);
      } catch (error) {
        debugPrint('GPS upload failed for ${capture.idempotencyKey}: $error');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refresh());
    }
  }
}
