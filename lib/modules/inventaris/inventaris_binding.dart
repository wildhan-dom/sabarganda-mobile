import 'package:get/get.dart';
import 'package:kosong/modules/inventaris/inventaris_controller.dart';

class InventarisBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventarisController>(() => InventarisController());
  }
}
