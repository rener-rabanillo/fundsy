import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Whether the device can reach the internet right now.
abstract interface class NetworkStatus {
  /// True only when the device has a network connection *and* it actually
  /// reaches the internet (a captive portal or a dead Wi-Fi counts as offline).
  Future<bool> hasInternet();

  /// Fires when the network interfaces change (e.g. Wi-Fi comes back). The
  /// value is only a hint: confirm with [hasInternet] before syncing.
  Stream<bool> get onConnectionChange;
}

/// [NetworkStatus] using connectivity_plus for the cheap interface check and
/// change events, and internet_connection_checker_plus for real reachability
/// (HTTP probes to several well-known hosts; one success is enough).
class DeviceNetworkStatus implements NetworkStatus {
  DeviceNetworkStatus({Connectivity? connectivity, InternetConnection? internet})
    : _connectivity = connectivity ?? Connectivity(),
      _internet = internet ?? InternetConnection();

  final Connectivity _connectivity;
  final InternetConnection _internet;

  /// The longest a check may take. Each probe already times out after 3 s;
  /// this also bounds the interface query, so callers never hang.
  static const Duration timeout = Duration(seconds: 5);

  @override
  Future<bool> hasInternet() async {
    try {
      return await _check().timeout(timeout, onTimeout: () => false);
    } catch (_) {
      return false;
    }
  }

  Future<bool> _check() async {
    final interfaces = await _connectivity.checkConnectivity();
    if (interfaces.every((result) => result == ConnectivityResult.none)) return false;
    return _internet.hasInternetAccess;
  }

  @override
  Stream<bool> get onConnectionChange => _connectivity.onConnectivityChanged.map(
    (interfaces) => interfaces.any((result) => result != ConnectivityResult.none),
  );
}
