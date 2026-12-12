import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/network/network_status.dart';
import 'package:fundsy/core/settings/currency_settings.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final currencySettingsProvider = Provider<CurrencySettings>((ref) => CurrencySettings());

/// The app-wide currency. Invalidate it after changing the setting.
final currencyProvider = FutureProvider<Currency>((ref) => ref.watch(currencySettingsProvider).getCurrency());

/// Whether the device can reach the internet (used before syncing).
final networkStatusProvider = Provider<NetworkStatus>((ref) => DeviceNetworkStatus());
