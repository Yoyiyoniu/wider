import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

final locationPermissionProvider =
    FutureProvider<PermissionStatus>((ref) async {
  final status = await Permission.location.request();
  return status;
});

final permissionStatusProvider = StateProvider<PermissionStatus?>((ref) {
  return null;
});
