import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/providers/core_providers.dart';

/// Whether the device can reach the internet, as last checked.
enum ConnectionStatus {
  /// The first check since launch hasn't finished yet.
  checking,

  /// Connected to a network that reaches the internet.
  online,

  /// No network, or a network that doesn't reach the internet (captive portal,
  /// Wi-Fi without service).
  offline,
}

/// Keeps [ConnectionStatus] current while the app is open, so nothing has to
/// wait on a network probe to know whether it is online:
/// - checks once at launch (when first read);
/// - checks again whenever the network interfaces change, and goes offline
///   right away when the last one drops;
/// - re-checks every [onlineInterval] while online and every
///   [offlineInterval] while offline, only while the app is in the
///   foreground (and once more when it returns to it).
///
/// The app is offline-first: being offline only delays uploading.
class ConnectionMonitor extends Notifier<ConnectionStatus> {
  static const Duration onlineInterval = Duration(seconds: 60);
  static const Duration offlineInterval = Duration(seconds: 15);
  static const Duration _settle = Duration(milliseconds: 500);

  Timer? _poll;
  Timer? _settling;
  StreamSubscription<bool>? _changes;
  AppLifecycleListener? _lifecycle;
  Future<bool>? _inFlight;
  bool _inForeground = true;

  @override
  ConnectionStatus build() {
    final network = ref.watch(networkStatusProvider);
    _changes = network.onConnectionChange.listen((connected) {
      if (!connected) {
        _settling?.cancel();
        _set(ConnectionStatus.offline);
        return;
      }
      // Interfaces flap while a network comes up: check once it settles.
      _settling?.cancel();
      _settling = Timer(_settle, check);
    });
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _inForeground = true;
        check();
      },
      onPause: () {
        _inForeground = false;
        _poll?.cancel();
      },
    );
    ref.onDispose(() {
      _poll?.cancel();
      _settling?.cancel();
      _changes?.cancel();
      _lifecycle?.dispose();
    });
    Future.microtask(check);
    return ConnectionStatus.checking;
  }

  /// Checks now (joining a check already running) and returns whether the
  /// device is online. Bounded by [NetworkStatus.hasInternet]'s timeout.
  Future<bool> check() => _inFlight ??= _check().whenComplete(() => _inFlight = null);

  /// Whether the device is online, from the last check. Waits only while the
  /// first check since launch is still running.
  Future<bool> isOnline() async => switch (state) {
    ConnectionStatus.online => true,
    ConnectionStatus.offline => false,
    ConnectionStatus.checking => check(),
  };

  Future<bool> _check() async {
    var online = false;
    try {
      online = await ref.read(networkStatusProvider).hasInternet();
    } catch (_) {
      online = false;
    }
    if (!ref.mounted) return online;
    _set(online ? ConnectionStatus.online : ConnectionStatus.offline);
    _schedulePoll();
    return online;
  }

  void _set(ConnectionStatus status) {
    if (state != status) state = status;
  }

  void _schedulePoll() {
    _poll?.cancel();
    if (!_inForeground) return;
    _poll = Timer(state == ConnectionStatus.online ? onlineInterval : offlineInterval, check);
  }
}

final connectionMonitorProvider = NotifierProvider<ConnectionMonitor, ConnectionStatus>(ConnectionMonitor.new);

/// A [NetworkStatus] answered from [ConnectionMonitor]'s last check instead
/// of a fresh probe, for work that runs while the app is open.
class MonitoredNetworkStatus implements NetworkStatus {
  const MonitoredNetworkStatus(this._monitor, this._network);

  final ConnectionMonitor _monitor;
  final NetworkStatus _network;

  @override
  Future<bool> hasInternet() => _monitor.isOnline();

  @override
  Stream<bool> get onConnectionChange => _network.onConnectionChange;
}
