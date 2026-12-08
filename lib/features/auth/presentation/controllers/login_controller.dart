import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:marinerslearninng/common/utils/SessionManager.dart';
import 'package:marinerslearninng/common/utils/log_utils.dart';
import 'package:marinerslearninng/features/auth/data/datasource/AuthDataSource.dart';
import 'package:marinerslearninng/features/auth/domain/repositories/auth_repository.dart';
import 'package:marinerslearninng/features/auth/presentation/screen/home_screen.dart';
import 'package:marinerslearninng/injector.dart';

class LoginController extends GetxController{
  var isLoading=false.obs;

  SessionManager sessionManager=getIt<SessionManager>();
  AuthRepository repo=getIt<AuthRepository>();

  TextEditingController tec_username=TextEditingController();
  TextEditingController tec_password=TextEditingController();

  var isVisible=true.obs;

  Future<String> getDeviceId() async{
    String deviceIdentifier = '';
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (kIsWeb) {
      final WebBrowserInfo webInfo = await deviceInfo.webBrowserInfo;
      deviceIdentifier = webInfo.vendor! +
          webInfo.userAgent! +
          webInfo.hardwareConcurrency.toString();
    } else {
      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        deviceIdentifier = androidInfo.id;
      } else if (Platform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        deviceIdentifier = iosInfo.identifierForVendor!;
      } else if (Platform.isLinux) {
        final LinuxDeviceInfo linuxInfo = await deviceInfo.linuxInfo;
        deviceIdentifier = linuxInfo.machineId!;
      }
    }
    return deviceIdentifier;
  }
  void doLogin(String username,String password)async{
    try {
      String device_id= await getDeviceId();
      isLoading.value = true;
      String _message = '';
      Map<String,String> raw_data={"username": username, "password": password,
        "device_id":device_id,
        "method":"candidatelogin"};
      var _body =null;
      var res = await repo.Login(_body,raw_data);
      // bool status = res['d']['bStatus'];
      // String message = res['d']['cError'];
      // print("rawData:${raw_data}");
      // print("res:${res}");
      if (res['status'] == API_STATUS.SUCCESS) {
        if(res['data']['error_code']==1) {
          sessionManager.storeUserDetails(res['data']['candidate_data']);
          GetSnackBar(title: "Info",
            message: 'Login Success', duration: Duration(seconds: 3),).show();
          Get.offAll(HomeScreen());
        }
        else{
          GetSnackBar(title: "Info",
            message: '${res['data']['msg']}', duration: Duration(seconds: 3),).show();
        }
      } else {
        //print(res['message']);
        _message = res['message'];
        // Get.to();
        GetSnackBar(title: "Message",
          message: '_message',
          duration: Duration(seconds: 2),).show();
      }
      Map<String, dynamic> res_map = {
        'message': _message,
        'data': ''
      };

      isLoading.value = false;
    }catch(e){
      Log_Utils.prinLog(e);
      isLoading.value = false;
    }
  }
}