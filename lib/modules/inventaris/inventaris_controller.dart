import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart';
import 'package:kosong/services/api_service.dart';

class InventarisController extends GetxController {
  final searchController = TextEditingController();
  final keteranganController = TextEditingController();

  final items = <JsonMap>[].obs;
  final selectedItem = <String, dynamic>{}.obs;
  final selectedKondisiFilter = ''.obs;
  final formKondisi = 'Baik'.obs;

  final isLoading = false.obs;
  final isLoadingDetail = false.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInventaris();
  }

  Future<void> fetchInventaris() async {
    isLoading.value = true;
    try {
      final response = await ApiService.get('/inventaris', query: {
        'per_page': '50',
        'search': searchController.text.trim(),
        'kondisi': selectedKondisiFilter.value,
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
        items.assignAll(result);
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Gagal memuat data inventaris.',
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
      final response = await ApiService.get('/inventaris/$id');
      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
        if (rawData is Map) {
          final data = Map<String, dynamic>.from(rawData);
          selectedItem.assignAll(data);
          formKondisi.value = (data['kondisi'] ?? 'Baik').toString();
          keteranganController.text = (data['keterangan'] ?? '').toString();
        }
      }
    } catch (_) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail inventaris.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> submitAudit(int id) async {
    if (!ApiService.isSpv || isSubmitting.value) return;
    isSubmitting.value = true;

    try {
      final response = await ApiService.patch(
        '/inventaris/$id',
        body: {
          'kondisi': formKondisi.value,
          'keterangan': keteranganController.text.trim().isEmpty
              ? null
              : keteranganController.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
        if (rawData is Map) {
          selectedItem.assignAll(Map<String, dynamic>.from(rawData));
        }
        await fetchInventaris();
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchDashboardData(showLoader: false);
        }
        Get.snackbar(
          'Berhasil',
          'Audit kondisi inventaris berhasil disimpan.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal menyimpan audit.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat menyimpan hasil audit.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    keteranganController.dispose();
    super.onClose();
  }
}