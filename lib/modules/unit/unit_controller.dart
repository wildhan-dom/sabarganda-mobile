import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart' show JsonMap;
import 'package:kosong/services/api_service.dart';

class UnitController extends GetxController {
  final searchController = TextEditingController();
  final units = <JsonMap>[].obs;
  final selectedUnit = <String, dynamic>{}.obs;
  final selectedJenis = ''.obs;
  final searchQuery = ''.obs;

  final isLoading = false.obs;
  final isLoadingDetail = false.obs;

  Timer? _searchDebounce;
  int? _fetchRequestId = 0;

  @override
  void onInit() {
    super.onInit();
    fetchUnits();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      fetchUnits();
    });
  }

  void triggerSearchNow() {
    _searchDebounce?.cancel();
    searchQuery.value = searchController.text;
    FocusManager.instance.primaryFocus?.unfocus();
    fetchUnits();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    fetchUnits();
  }

  Future<void> fetchUnits() async {
    _searchDebounce?.cancel();
    final requestId = (_fetchRequestId ?? 0) + 1;
    _fetchRequestId = requestId;
    isLoading.value = true;

    try {
      final query = <String, String>{'per_page': '50'};
      final search = searchController.text.trim();
      if (search.isNotEmpty) query['search'] = search;
      final jenis = selectedJenis.value.trim();
      if (jenis.isNotEmpty) query['jenis_unit'] = jenis;

      final response = await ApiService.get('/units', query: query);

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
        units.assignAll(result);
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal memuat data unit.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      if (requestId != _fetchRequestId) return;
      Get.snackbar(
        'Koneksi Gagal',
        'Gagal memuat data unit.',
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

  Future<void> fetchDetail(int id) async {
    isLoadingDetail.value = true;
    selectedUnit.clear();
    try {
      final response = await ApiService.get('/units/$id');
      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
        if (rawData is Map) {
          selectedUnit.assignAll(Map<String, dynamic>.from(rawData));
        }
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal memuat detail unit.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail unit.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoadingDetail.value = false;
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _fetchRequestId = (_fetchRequestId ?? 0) + 1;
    searchController.dispose();
    super.onClose();
  }
}