import 'dart:io';

import 'package:network_info_plus/network_info_plus.dart';

class NetworkService {
  NetworkService() : _networkInfo = NetworkInfo();

  final NetworkInfo _networkInfo;

  Future<String?> getLocalIpAddress() async {
    var wifi = await _networkInfo.getWifiIP();
    if (wifi != null) return wifi;

    var interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    );
    for (var iface in interfaces) {
      for (var addr in iface.addresses) {
        return addr.address;
      }
    }
    return null;
  }
}
