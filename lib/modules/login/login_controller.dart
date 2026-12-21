import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:kosong/services/api_service.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;
  final tempStorage = GetStorage();

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Validasi',
        'Email dan password wajib diisi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final response = await ApiService.post(
        '/login',
        auth: false,
        body: {
          'email': email,
          'password': password,
        },
      );

      final responseBody = ApiService.decodeBody(response);

      if (response.statusCode == 200) {
        final userMap = responseBody['user'] is Map
            ? Map<String, dynamic>.from(responseBody['user'])
            : <String, dynamic>{};
        final role = (userMap['role'] ?? '').toString().trim().toLowerCase();

        if (!['spv', 'supervisor', 'owner'].contains(role)) {
          Get.snackbar(
            'Akses Ditolak',
            'Aplikasi mobile hanya untuk SPV dan Owner.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        tempStorage.write('user', userMap);
        tempStorage.write('token', responseBody['access_token'] ?? '');

        Get.snackbar(
          'Login Berhasil',
          'Selamat datang, ${userMap['name'] ?? 'User'}!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.offAllNamed('/main');
      } else {
        Get.snackbar(
          response.statusCode == 403 ? 'Akses Ditolak' : 'Login Gagal',
          ApiService.extractMessage(
            response,
            'Periksa kembali email dan password Anda.',
          ),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat terhubung ke server (${ApiService.baseUrl}).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint('Login error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}