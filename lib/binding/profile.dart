import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ProfileController extends GetxController {
  final tempStorage = GetStorage();
  final user = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  void _loadUserData() {
    final storedUser = tempStorage.read('user');
    if (storedUser != null && storedUser is Map) {
      user.assignAll(Map<String, dynamic>.from(storedUser));
    }
  }

  void logout() {
    // Hapus token dan data user dari penyimpanan lokal
    tempStorage.remove('token');
    tempStorage.remove('user');
    
    // Arahkan kembali ke halaman login dan hapus riwayat rute
    Get.offAllNamed('/login');
  }
}