import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Connectivity state
enum ConnectivityStatus { online, offline }

/// Connectivity provider
final connectivityProvider = StreamProvider<ConnectivityStatus>((ref) async* {
  final connectivity = Connectivity();

  // Check initial connectivity
  final initialResult = await connectivity.checkConnectivity();
  yield _mapConnectivityResult(initialResult);

  // Listen to connectivity changes
  await for (final result in connectivity.onConnectivityChanged) {
    yield _mapConnectivityResult(result);
  }
});

ConnectivityStatus _mapConnectivityResult(List<ConnectivityResult> results) {
  // If any connection type is available (wifi, mobile, ethernet), consider online
  if (results.contains(ConnectivityResult.wifi) ||
      results.contains(ConnectivityResult.mobile) ||
      results.contains(ConnectivityResult.ethernet)) {
    return ConnectivityStatus.online;
  }
  return ConnectivityStatus.offline;
}

/// Helper to check if currently online
final isOnlineProvider = Provider<bool>((ref) {
  final connectivityAsync = ref.watch(connectivityProvider);
  return connectivityAsync.when(
    data: (status) => status == ConnectivityStatus.online,
    loading: () => true, // Assume online while loading
    error: (_, _) => true, // Assume online on error
  );
});
