import 'dart:async';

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
  final searchQuery = ''.obs;
  final formKondisi = 'Baik'.obs;

  final isLoading = false.obs;
  final isLoadingDetail = false.obs;
  final isSubmitting = false.obs;

  Timer? _searchDebounce;
  int? _fetchRequestId = 0;

  @override
  void onInit() {
    super.onInit();
    fetchInventaris();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      fetchInventaris();
    });
  }

  void triggerSearchNow() {
    _searchDebounce?.cancel();
    searchQuery.value = searchController.text;
    FocusManager.instance.primaryFocus?.unfocus();
    fetchInventaris();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    fetchInventaris();
  }

  Future<void> fetchInventaris() async {
    _searchDebounce?.cancel();
    final requestId = (_fetchRequestId ?? 0) + 1;
    _fetchRequestId = requestId;
    isLoading.value = true;

    try {
      final query = <String, String>{'per_page': '50'};
      final search = searchController.text.trim();
      if (search.isNotEmpty) query['search'] = search;
      final kondisi = selectedKondisiFilter.value.trim();
      if (kondisi.isNotEmpty) query['kondisi'] = kondisi;

      final response = await ApiService.get('/inventaris', query: query);

      if (requestId != _fetchRequestId) return;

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
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal memuat data inventaris.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      if (requestId != _fetchRequestId) return;
      Get.snackbar(
        'Koneksi Gagal',
        'Gagal memuat data inventaris.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      if (requestId == _fetchRequestId) {
        isLoading.value = false;
      }
    }
  }

  Future<void> fetchDetail(int id, {bool showLoader = true}) async {
    if (showLoader) {
      isLoadingDetail.value = true;
      selectedItem.clear();
    }
    try {
      final response = await ApiService.get('/inventaris/$id');
      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
        if (rawData is Map) {
          final data = Map<String, dynamic>.from(rawData);
          selectedItem.assignAll(data);
          formKondisi.value = _cleanKondisi(data['kondisi']);
          keteranganController.text = _cleanNullableText(data['keterangan']);
        }
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(
            response,
            'Gagal memuat detail inventaris.',
          ),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail inventaris.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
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
          final data = Map<String, dynamic>.from(rawData);
          selectedItem.assignAll(data);
          formKondisi.value = _cleanKondisi(data['kondisi']);
          keteranganController.text = _cleanNullableText(data['keterangan']);
        }
        await fetchInventaris();
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchDashboardData(showLoader: false);
        }
        Get.snackbar(
          'Berhasil',
          'Audit kondisi inventaris berhasil disimpan.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal menyimpan audit.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat menyimpan hasil audit.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  String _cleanKondisi(dynamic value) {
    final s = (value ?? '').toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return 'Baik';
    return s;
  }

  String _cleanNullableText(dynamic value) {
    final s = (value ?? '').toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return '';
    return s;
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _fetchRequestId = (_fetchRequestId ?? 0) + 1;
    searchController.dispose();
    keteranganController.dispose();
    super.onClose();
  }
}