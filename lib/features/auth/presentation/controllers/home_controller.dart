import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:marinerslearninng/common/theme/theme.dart';
import 'package:marinerslearninng/common/utils/SessionManager.dart';
import 'package:marinerslearninng/common/utils/log_utils.dart';
import 'package:marinerslearninng/features/auth/data/datasource/AuthDataSource.dart';
import 'package:marinerslearninng/features/auth/domain/model/BatchModel.dart';
import 'package:marinerslearninng/features/auth/domain/repositories/auth_repository.dart';
import 'package:marinerslearninng/features/auth/presentation/screen/batches_tab.dart';
import 'package:marinerslearninng/features/auth/presentation/screen/home_tab.dart';
import 'package:marinerslearninng/features/auth/presentation/screen/login_screen.dart';
import 'package:marinerslearninng/features/auth/presentation/screen/profile_tab.dart';
import 'package:marinerslearninng/injector.dart';

import 'batch_tab_controller.dart';
import 'home_tab_controller.dart';
import 'profile_tab_controller.dart';

class HomeController extends GetxController {
  AuthRepository repo = getIt();
  var list_pages = <Widget>[HomeTab(), BatchesTab(), ProfileTab()].obs;
  var current_page = 0.obs;

  @override
  void onInit() {
    //updateFCM("update_fcm_on_login", "fcm_id");
    super.onInit();
  }

  void updateFCM(String method, String fcm_id) async {
    try {
      String _message = '';
      SessionManager sessionManager = getIt();
      Map<String?, String?>? user_map = await sessionManager.getUserDetails();
      Map<String, String> raw_data = {
        "method": method,
        "fcm_id": fcm_id,
        "user_id": user_map!['${SessionManager.KEY_USER_ID}']!
      };
      var _body = null;
      //print('raw_data:$raw_data');
      var res = await repo.GetFcm(_body, raw_data);
      // bool status = res['d']['bStatus'];
      // String message = res['d']['cError'];
      if (res['status'] == API_STATUS.SUCCESS) {
        if (res['data']['error_code'] == 1) {
          try {
            var res_obj = res['data']['data'];
            String fcm_id = res_obj['fcm_id'];
          } catch (ex) {
            //print('Error in FCM Update List : $ex');
          }
        } else {
          // Get.showSnackbar(GetSnackBar(
          //   title: "Info",
          //   message: '${res['data']['msg']}',
          //   duration: Duration(seconds: 3),
          // ));
        }
      } else {
        //print(res['message']);
        _message = res['message'];
        // Get.to();
         GetSnackBar(
          title: "Message",
          message: '_message',
          duration: Duration(seconds: 2),
        ).show();
      }
      Map<String, dynamic> res_map = {'message': _message, 'data': ''};
    } catch (e) {
      Log_Utils.prinLog(e);
    }
  }

  void logout(BuildContext context) {
    Get.defaultDialog(

      title: "Alert",
      titleStyle: TextStyle(color: isLightTheme(context)?Colors.black87:Colors.white),
      content: Text("Do you want to logout?",style: TextStyle(color: isLightTheme(context)?Colors.black87:Colors.white),),
      cancel: OutlinedButton(
        onPressed: () {
          SessionManager sessionManager = getIt();
          sessionManager.logout();
          Get.back();
          // Get.deleteAll(force: true);
          try {
            Get.delete<HomeController>();
          }catch(e){
            Log_Utils.prinLog("Error On Delete Controller : HomeController");
          }
          try {
            Get.delete<HomeTabController>();
          }catch(e){
              Log_Utils.prinLog( "Error On Delete Controller : HomeTabController");

          }
          try {
            Get.delete<BatchTabController>();
          }catch(e){
                Log_Utils.prinLog( "Error On Delete Controller : BatchTabController");

          }
          try {
            Get.delete<ProfileTabController>();
          }catch(e){
            print("Error On Delete Controller : ProfileTabController");

          }
          Get.offAll(LoginScreen());
        }, child:  Text("OK"),
      ),
      confirm: OutlinedButton(
        onPressed: () {

          Get.back();

        },
        child: Text("Cancel"),
      ),
    );
  }
}
