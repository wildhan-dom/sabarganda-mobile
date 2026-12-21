import 'package:get/get.dart';
import 'package:kosong/modules/unit/unit_controller.dart';

class UnitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UnitController>(() => UnitController());
  }
}