import 'package:get/get.dart';

class MainWrapperController extends GetxController {
  // Menyimpan index tab yang sedang aktif
  var selectedIndex = 0.obs;

  // Fungsi untuk mengubah tab
  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}