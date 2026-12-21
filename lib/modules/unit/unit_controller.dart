import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart' show JsonMap;
import 'package:kosong/services/api_service.dart';

class UnitController extends GetxController {
  final searchController = TextEditingController();
  final units = <JsonMap>[].obs;
  final selectedUnit = <String, dynamic>{}.obs;
  final selectedJenis = ''.obs;

  final isLoading = false.obs;
  final isLoadingDetail = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUnits();
  }

  Future<void> fetchUnits() async {
    isLoading.value = true;
    try {
      final response = await ApiService.get('/units', query: {
        'per_page': '50',
        'search': searchController.text.trim(),
        'jenis_unit': selectedJenis.value,
      });

      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawList = json['data'];
        final result = <JsonMap>[];
        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map) {
              result.add(Map<String, dynamic>.from(item));
            }
          }
        }
        units.assignAll(result);
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Gagal memuat data unit.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDetail(int id) async {
    isLoadingDetail.value = true;
    try {
      final response = await ApiService.get('/units/$id');
      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
        if (rawData is Map) {
          selectedUnit.assignAll(Map<String, dynamic>.from(rawData));
        }
      }
    } catch (_) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail unit.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingDetail.value = false;
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}