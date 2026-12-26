import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';

Future<T> onlineOnly<T>({
  required ConnectivityMonitor connectivity,
  required Future<T> Function() call,
}) async {
  if (!await connectivity.isOnline) {
    throw const Failure(code: 'offline', message: 'No network connection');
  }
  return call();
}
