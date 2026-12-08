
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../flavours.dart';
import 'app_config.dart';

class AppUrlConfig implements AppConfig{
  @override
  String get baseUrl =>getUrl();

 String getUrl() {
   switch(F.appFlavour){

     case Flavour.DEMO:
        return dotenv.env['BASE_URL']!;
     case Flavour.LIVE:
       return    dotenv.env['BASE_URL']!;
       default:
         return dotenv.env['BASE_URL']!;   }
 }

}