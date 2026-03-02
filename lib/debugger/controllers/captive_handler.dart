import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:wider/debugger/controllers/wifi_forcer.dart';

class CaptiveHandler {
  static final Connectivity _connectivity = Connectivity();
  static final NetworkInfo _networkInfo = NetworkInfo();

  HttpClient httpClient = HttpClient();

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
      final haveWifiData = await WifiForcer.sendRequest(() async {
        final req = await httpClient.getUrl(Uri.parse(redirectUrl));
        final res = await req.close();
        return res.statusCode == 204;
      });

      if (!haveWifiData) {
        return NetworkState.mobileConnectionRequireAuth;
      }
      return NetworkState.mobileConnection;
    }

    if (connectivityResult.isEmpty ||
        connectivityResult.contains(ConnectivityResult.none)) {
      return NetworkState.invalidConnection;
    }

    return NetworkState.invalidConnection;
  }

  /// Detects if a captive portal is present in the current network connection.
  ///
  /// Makes an HTTP request to [redirectUrl] and checks the response status:
  /// - **204 No Content**: No captive portal present → returns `null`
  /// - **Other status codes**: Captive portal detected → returns the redirect URL
  ///
  /// On Android, the request is forced through WiFi to avoid the captive portal
  /// from blocking the request. On iOS, the request is made normally.
  ///
  /// Returns:
  /// - `null` if no captive portal is detected
  /// - A [String] containing the redirect URL (e.g., "cautiveporta.com") if a captive portal is present
  /// - `null` if any exception occurs during the request
  Future<String?> getCaptivePortalPresent() async {
    try {
      //? On android need to force wifi to avoid the captive portal to block the request, on iOS it works without forcing wifi
      if (platform == 'Android') {
        final forceRes = await WifiForcer.sendRequest(() async {
          final req = await httpClient.getUrl(Uri.parse(redirectUrl));
          final res = await req.close();
          return res;
        });

        if (forceRes.statusCode == 204) {
          return null;
        }

        final redirectLocation = forceRes.headers['location']?.first ?? '';
        return redirectLocation;
      } else {
        final request = await httpClient.getUrl(Uri.parse(redirectUrl));
        final response = await request.close();

        if (response.statusCode == 204) {
          return null;
        } else {
          final redirectLocation = response.headers['location']?.first ?? '';
          return redirectLocation;
        }
      }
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
