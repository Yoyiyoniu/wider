import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:wider/debugger/controllers/captive_handler.dart';

final networkInfoProvider = Provider<NetworkInfo>((ref) => NetworkInfo());

final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

final wifiNameProvider = FutureProvider<String?>((ref) async {
  final networkInfo = ref.watch(networkInfoProvider);
  // Watch connectivity to trigger rebuilds on network changes
  ref.watch(connectivityProvider);
  final wifiName = await networkInfo.getWifiName();
  return wifiName;
});

final captiveHandlerProvider = Provider<CaptiveHandler>((ref) {
  return CaptiveHandler('http://www.gstatic.com/generate_204');
});

final captivePortalCheckProvider = FutureProvider<String?>((ref) async {
  debugPrint('📡 [captivePortalCheckProvider] Iniciando provider');
  final handler = ref.watch(captiveHandlerProvider);
  // Watch for network changes
  ref.watch(connectivityProvider);
  debugPrint(
    '📡 [captivePortalCheckProvider] Llamando getCaptivePortalPresent()',
  );
  final result = await handler.getCaptivePortalPresent();
  debugPrint('📡 [captivePortalCheckProvider] Resultado del handler: $result');
  debugPrint('📡 [captivePortalCheckProvider] Tipo: ${result.runtimeType}');
  debugPrint('📡 [captivePortalCheckProvider] Es null: ${result == null}');
  debugPrint('📡 [captivePortalCheckProvider] Es vacío: ${result?.isEmpty}');
  return result;
});

final networkStateProvider = FutureProvider<NetworkState>((ref) async {
  final handler = ref.watch(captiveHandlerProvider);
  final state = await handler.checkNetworkState();
  return state;
});
