import 'dart:io';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:wider/debugger/controllers/wifi_forcer.dart';

class CaptiveHandler {
  static final Connectivity _connectivity = Connectivity();
  static final NetworkInfo _networkInfo = NetworkInfo();

  String redirectUrl = 'http://www.gstatic.com/generate_204';

  String platform = Platform.isAndroid
      ? 'Android'
      : Platform.isIOS
      ? 'iOS'
      : 'Unknown';

  CaptiveHandler(this.redirectUrl);

  Future<NetworkState> checkNetworkState() async {
    final currentWifiName = await _networkInfo.getWifiName();
    final connectivityResult = await _connectivity.checkConnectivity();

    if (connectivityResult.contains(ConnectivityResult.vpn) ||
        connectivityResult.contains(ConnectivityResult.wifi)) {
      if (currentWifiName == null || currentWifiName.isEmpty) {
        return NetworkState.invalidConnection;
      }
      return NetworkState.invalidConnection;
    }

    if (connectivityResult.contains(ConnectivityResult.mobile)) {
      final portalUrl = await getCaptivePortalPresent();
      if (portalUrl != null) {
        return NetworkState.haveCaptivePortal;
      }
      return NetworkState.mobileConnection;
    }

    if (connectivityResult.isEmpty ||
        connectivityResult.contains(ConnectivityResult.none)) {
      return NetworkState.invalidConnection;
    }

    return NetworkState.invalidConnection;
  }

  Future<String?> getCaptivePortalPresent() async {
    try {
      final ioClient = HttpClient();
      ioClient.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      ioClient.connectionTimeout = const Duration(seconds: 5);

      Future<HttpClientResponse> Function() makeRequest;

      if (platform == 'Android') {
        makeRequest = () async {
          return await WifiForcer.sendRequest(() async {
            final request = await ioClient.getUrl(Uri.parse(redirectUrl));
            request.followRedirects =
                false; // ← CRÍTICO: No seguir redirecciones automáticamente
            return await request.close();
          });
        };
      } else {
        makeRequest = () async {
          final request = await ioClient.getUrl(Uri.parse(redirectUrl));
          request.followRedirects =
              false; // ← CRÍTICO: No seguir redirecciones automáticamente
          return await request.close();
        };
      }

      final response = await makeRequest();

      // Sin portal cautivo
      if (response.statusCode == 204) {
        ioClient.close();
        return null;
      }

      // Portal detectado por redirección (301, 302, 307, 308)
      if (response.statusCode >= 300 && response.statusCode < 400) {
        final location = response.headers['location']?.first ?? '';
        ioClient.close();
        return location.isNotEmpty ? location : null;
      }

      // Portal detectado por respuesta directa (200 con HTML)
      if (response.statusCode == 200) {
        final body = await response.transform(const Utf8Decoder()).join();

        // Intentar extraer una URL de acción del formulario del portal (simplificado)
        final hasForm = body.toLowerCase().contains('action=');
        if (hasForm) {
          // Retornar el host como último recurso
          final portalUrl = Uri.parse(redirectUrl).host;
          ioClient.close();
          return portalUrl;
        }

        // Fallback: retornar el host del request
        try {
          final portalUrl = Uri.parse(redirectUrl).host;
          ioClient.close();
          return portalUrl;
        } catch (e) {
          ioClient.close();
          return 'portal';
        }
      }

      ioClient.close();
      return null;
    } catch (e) {
      return null;
    }
  }
}

enum NetworkState {
  fineConnection,
  haveCaptivePortal,
  invalidConnection,
  mobileConnection,
  mobileConnectionRequireAuth,
}
