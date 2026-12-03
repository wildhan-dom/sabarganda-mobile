import 'package:get/get.dart';
import 'package:kosong/binding/mainwrapper_controller.dart';
import 'package:kosong/binding/profile.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart';


class MainWrapperBinding extends Bindings {
  @override
  void dependencies() {
    // BARIS INI YANG PALING PENTING UNTUK MENGATASI ERROR TERSEBUT:
    Get.lazyPut<MainWrapperController>(() => MainWrapperController());
    
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}