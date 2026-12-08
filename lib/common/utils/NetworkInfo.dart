import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  Future<bool> get isConnected;
}

class NetworkInfoImpl implements NetworkInfo {
  @override
  Future<bool> get isConnected => _isConnectToInternet();

  Future<bool> _isConnectToInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();

    // It now returns a List<ConnectivityResult>
    if (connectivityResult.contains(ConnectivityResult.mobile) ||
        connectivityResult.contains(ConnectivityResult.wifi)) {

      try {
        final result = await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 3));
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          return true;
        } else {
          return false;
        }
      } on SocketException {
        return false;
      } on Exception {
        return false;
      }
    } else {
      return false;
    }
  }
}
// abstract class NetworkInfo{
//   Future<bool> get isConnected;
// }
// class NetworkInfoImpl implements NetworkInfo{
//   @override
//   Future<bool> get isConnected => isConnectToInternet();
//
//   Future<bool> isConnectToInternet()async {
//     var connectivityResult=await ((Connectivity().checkConnectivity()));
//     if(connectivityResult==ConnectivityResult.mobile){
//       return true;
//     }
//     else if(connectivityResult==ConnectivityResult.wifi){
//       return true;
//     }
//     return false;
//   }
//
// }