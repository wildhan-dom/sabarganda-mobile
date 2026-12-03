import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart';
// Sesuaikan path import dengan struktur folder Anda


class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
  }
}