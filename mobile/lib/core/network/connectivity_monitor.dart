import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityMonitor {
  Future<bool> get isOnline;
  Stream<bool> get onOnline;
}

class ConnectivityPlusMonitor implements ConnectivityMonitor {
  ConnectivityPlusMonitor({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    return _hasNetwork(results);
  }

  @override
  Stream<bool> get onOnline =>
      _connectivity.onConnectivityChanged.map(_hasNetwork);

  bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
