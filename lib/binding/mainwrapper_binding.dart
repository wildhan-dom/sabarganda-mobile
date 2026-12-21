import 'package:get/get.dart';
import 'package:kosong/binding/mainwrapper_controller.dart';
import 'package:kosong/binding/profile.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart';
import 'package:kosong/modules/inventaris/inventaris_controller.dart';
import 'package:kosong/modules/maintenance/maintenance_controller.dart';
import 'package:kosong/modules/unit/unit_controller.dart';

class MainWrapperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainWrapperController>(() => MainWrapperController());

    Get.lazyPut<DashboardController>(() => DashboardController(), fenix: true);
    Get.lazyPut<MaintenanceController>(() => MaintenanceController(), fenix: true);
    Get.lazyPut<UnitController>(() => UnitController(), fenix: true);
    Get.lazyPut<InventarisController>(() => InventarisController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
  }
}