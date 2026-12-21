import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kosong/services/api_service.dart';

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

  Future<void> logout() async {
    try {
      if (ApiService.token.isNotEmpty) {
        await ApiService.post('/logout');
      }
    } catch (_) {
      // Tetap lanjut hapus sesi lokal meski server sedang offline
    } finally {
      ApiService.clearSession();
      Get.offAllNamed('/login');
    }
  }
}