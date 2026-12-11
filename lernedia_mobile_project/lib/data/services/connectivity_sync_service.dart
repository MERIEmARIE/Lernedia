import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'sync_service.dart';

class ConnectivitySyncService {
  ConnectivitySyncService._();

  static final ConnectivitySyncService instance =
      ConnectivitySyncService._();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _wasDisconnected = true;
  bool _syncStarted = false;

  Future<void> initialize() async {
    await _handleCurrentConnection();

    await _subscription?.cancel();
    _subscription = Connectivity().onConnectivityChanged.listen(
      (results) {
        final connected = results.any(
          (result) => result != ConnectivityResult.none,
        );

        if (connected) {
          if (_wasDisconnected) {
            _wasDisconnected = false;
            unawaited(_sync());
          }
        } else {
          _wasDisconnected = true;
        }
      },
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _handleCurrentConnection() async {
    final results = await Connectivity().checkConnectivity();
    final connected = results.any(
      (result) => result != ConnectivityResult.none,
    );

    _wasDisconnected = !connected;
    if (connected) {
      await _sync();
    }
  }

  Future<void> _sync() async {
    if (_syncStarted) return;

    _syncStarted = true;
    try {
      await SyncService.instance.syncAll();
    } finally {
      _syncStarted = false;
    }
  }
}
