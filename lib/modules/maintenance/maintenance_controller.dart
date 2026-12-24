import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart';
import 'package:kosong/services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class MaintenanceController extends GetxController {
  final searchController = TextEditingController();
  final catatanController = TextEditingController();

  final items = <JsonMap>[].obs;
  final selectedItem = <String, dynamic>{}.obs;
  final selectedApprovalFilter = ''.obs;
  final searchQuery = ''.obs;

  final isLoading = false.obs;
  final isLoadingDetail = false.obs;
  final isSubmitting = false.obs;
  final isDownloadingPdf = false.obs;

  Timer? _searchDebounce;
  int _fetchRequestId = 0;

  static String pickTitle(Map<String, dynamic> m, int id) {
    for (final key in [
      'kategori_kerusakan',
      'kategori',
      'jenis_kerusakan',
      'tipe_kerusakan',
      'kerusakan',
      'judul_kerusakan',
      'nama_kerusakan',
      'judul',
      'nama_pekerjaan',
      'keluhan',
      'title',
    ]) {
      final val = m[key]?.toString().trim();
      if (val != null && val.isNotEmpty && val != 'null') return val;
    }
    return 'Maintenance #$id';
  }

  static String pickDeskripsi(Map<String, dynamic> m) {
    for (final key in [
      'deskripsi_keluhan',
      'deskripsi',
      'deskripsi_kerusakan',
      'detail_kerusakan',
      'keterangan',
      'uraian',
      'description',
    ]) {
      final val = m[key]?.toString().trim();
      if (val != null && val.isNotEmpty && val != 'null') return val;
    }
    return '';
  }

  static String pickCatatan(Map<String, dynamic> m) {
    for (final key in [
      'catatan',
      'catatan_approval',
      'catatan_spv',
      'catatan_owner',
      'catatan_penolakan',
      'catatan_revisi',
      'note',
      'notes',
    ]) {
      final val = m[key]?.toString().trim();
      if (val != null && val.isNotEmpty && val != 'null') return val;
    }
    return '';
  }

  static String pickUnit(Map<String, dynamic> m) {
    for (final key in ['lokasi_unit', 'nama_unit', 'unit_name']) {
      final val = m[key]?.toString().trim();
      if (val != null && val.isNotEmpty && val != 'null') return val;
    }
    if (m['unit'] is Map) {
      final u = m['unit'] as Map;
      final val = (u['nama_unit'] ?? u['name'] ?? u['nama'])?.toString().trim();
      if (val != null && val.isNotEmpty && val != 'null') return val;
    }
    return '-';
  }

  static double pickBiaya(Map<String, dynamic> m) {
    for (final key in [
      'total_biaya',
      'biaya',
      'biaya_perbaikan',
      'estimasi_biaya',
      'harga',
      'nominal',
    ]) {
      final v = ApiService.toDouble(m[key]);
      if (v > 0) return v;
    }
    return 0;
  }

  @override
  void onInit() {
    super.onInit();
    fetchMaintenances();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      fetchMaintenances();
    });
  }

  void triggerSearchNow() {
    _searchDebounce?.cancel();
    searchQuery.value = searchController.text;
    FocusManager.instance.primaryFocus?.unfocus();
    fetchMaintenances();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    fetchMaintenances();
  }

  Future<void> fetchMaintenances() async {
    _searchDebounce?.cancel();
    final requestId = ++_fetchRequestId;
    isLoading.value = true;

    try {
      final query = <String, String>{'per_page': '50'};
      final search = searchController.text.trim();
      if (search.isNotEmpty) query['search'] = search;
      final approvalFilter = selectedApprovalFilter.value.trim();
      if (approvalFilter.isNotEmpty) query['status_approval'] = approvalFilter;

      final response = await ApiService.get('/maintenances', query: query);

      // Abaikan respons lama jika ada request pencarian baru yang lebih akhir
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
          ApiService.extractMessage(response, 'Gagal memuat data maintenance.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      if (requestId != _fetchRequestId) return;
      Get.snackbar(
        'Koneksi Gagal',
        'Gagal memuat data maintenance.',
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
    }
    try {
      final response = await ApiService.get('/maintenances/$id');
      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        final rawData = json['data'];
        if (rawData is Map) {
          final data = Map<String, dynamic>.from(rawData);
          selectedItem.assignAll(data);
          catatanController.text = pickCatatan(data);
        }
      }
    } catch (_) {
      Get.snackbar(
        'Error',
        'Gagal memuat detail maintenance.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> submitApproval(int id, String statusApproval) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;

    try {
      final body = <String, dynamic>{
        'status_approval': statusApproval,
        'catatan': catatanController.text.trim().isEmpty
            ? null
            : catatanController.text.trim(),
      };

      final response = await ApiService.patch(
        '/maintenances/$id/approval',
        body: body,
      );

      debugPrint('APPROVAL [${response.statusCode}]: ${response.body}');

      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        if (json['status'] == 'error') {
          Get.snackbar(
            'Gagal',
            (json['message'] ?? 'Approval ditolak server.').toString(),
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
          );
          return;
        }

        final rawData = json['data'];
        if (rawData is Map) {
          selectedItem.assignAll(Map<String, dynamic>.from(rawData));
        }

        await fetchDetail(id, showLoader: false);
        await fetchMaintenances();
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().fetchDashboardData(showLoader: false);
        }

        final latest =
            (selectedItem['status_approval'] ?? '').toString().trim();
        final requested = statusApproval.trim().toLowerCase();
        if (latest.toLowerCase() != requested) {
          Get.snackbar(
            'Status Tidak Berubah',
            'Server masih mengembalikan "$latest" (diminta "$statusApproval").',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.shade800,
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
          return;
        }

        final isReject = requested == 'ditolak';
        final serverMsg = json['message']?.toString().trim();
        Get.snackbar(
          isReject ? 'Ditolak' : 'Disetujui',
          (serverMsg != null && serverMsg.isNotEmpty)
              ? serverMsg
              : (isReject
                  ? 'Pengajuan maintenance berhasil ditolak.'
                  : 'Pengajuan maintenance berhasil disetujui.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor:
              isReject ? Colors.red.shade700 : Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal memperbarui approval.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat menyimpan keputusan approval.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> downloadPdf(int id) async {
    if (isDownloadingPdf.value) return;
    isDownloadingPdf.value = true;

    try {
      final response = await ApiService.get('/maintenances/$id/pdf-url');
      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
        String? pdfUrl;
        final rawData = json['data'];
        if (rawData is Map) {
          pdfUrl = (rawData['url'] ?? rawData['pdf_url'])?.toString();
        }
        pdfUrl ??= (json['url'] ?? json['pdf_url'])?.toString();

        if (pdfUrl == null || pdfUrl.isEmpty) {
          Get.snackbar(
            'Gagal',
            'URL laporan PDF tidak ditemukan dari server.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
          );
          return;
        }

        final uri = Uri.parse(pdfUrl);
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
          webOnlyWindowName: '_blank',
        );
        if (!launched) {
          Get.snackbar(
            'Gagal',
            'Browser memblokir pembukaan PDF. Izinkan pop-up untuk localhost.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.shade800,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal meminta tautan PDF.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat mengunduh laporan PDF.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isDownloadingPdf.value = false;
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _fetchRequestId++;
    searchController.dispose();
    catatanController.dispose();
    super.onClose();
  }
}