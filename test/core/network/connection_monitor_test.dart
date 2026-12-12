import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/providers/core_providers.dart';

class _FakeNetwork implements NetworkStatus {
  bool online = true;
  Object? error;
  int checks = 0;
  Completer<void>? gate;
  final changes = StreamController<bool>.broadcast();

  @override
  Future<bool> hasInternet() async {
    checks++;
    await gate?.future;
    if (error != null) throw error!;
    return online;
  }

  @override
  Stream<bool> get onConnectionChange => changes.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeNetwork network;
  late ProviderContainer container;

  setUp(() {
    network = _FakeNetwork();
    container = ProviderContainer(overrides: [networkStatusProvider.overrideWithValue(network)]);
  });

  tearDown(() => container.dispose());

  ConnectionStatus status() => container.read(connectionMonitorProvider);
  ConnectionMonitor monitor() => container.read(connectionMonitorProvider.notifier);
  Future<void> settle([Duration time = Duration.zero]) => Future<void>.delayed(time);

  test('checks at launch', () async {
    expect(status(), ConnectionStatus.checking);
    await settle();
    expect(status(), ConnectionStatus.online);
    expect(network.checks, 1);
  });

  test('a connected network without internet is offline', () async {
    network.online = false;
    status();
    await settle();
    expect(status(), ConnectionStatus.offline);
  });

  test('a failing or throwing check counts as offline', () async {
    network.error = StateError('probe failed');
    status();
    await settle();
    expect(status(), ConnectionStatus.offline);
  });

  test('isOnline waits only for the first check, then answers from the last result', () async {
    network.gate = Completer<void>();
    status();
    final first = monitor().isOnline();
    network.gate!.complete();
    expect(await first, isTrue);

    network.gate = Completer<void>(); // a probe that would hang
    expect(await monitor().isOnline(), isTrue);
    expect(network.checks, 1);
  });

  test('concurrent checks share one probe', () async {
    status();
    await Future.wait([monitor().check(), monitor().check(), monitor().check()]);
    expect(network.checks, 1);
  });

  test('losing the network goes offline at once; regaining it re-checks', () async {
    status();
    await settle();

    network.changes.add(false);
    await settle();
    expect(status(), ConnectionStatus.offline);
    final checksBefore = network.checks;

    network.changes.add(true);
    await settle(const Duration(milliseconds: 700));
    expect(network.checks, checksBefore + 1);
    expect(status(), ConnectionStatus.online);
  });

  test('MonitoredNetworkStatus answers from the monitor without probing', () async {
    status();
    await settle();
    final monitored = MonitoredNetworkStatus(monitor(), network);
    expect(await monitored.hasInternet(), isTrue);
    expect(network.checks, 1);
  });
}
