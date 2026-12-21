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

  final isLoading = false.obs;
  final isLoadingDetail = false.obs;
  final isSubmitting = false.obs;
  final isDownloadingPdf = false.obs;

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
      'keterangan',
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
    for (final key in ['total_biaya', 'biaya', 'biaya_perbaikan']) {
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

  Future<void> fetchMaintenances() async {
    isLoading.value = true;
    try {
      final response = await ApiService.get('/maintenances', query: {
        'per_page': '50',
        'search': searchController.text.trim(),
        'status_approval': selectedApprovalFilter.value,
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
        'Gagal memuat data maintenance.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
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
        backgroundColor: Colors.red,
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

      if (response.statusCode == 200) {
        final json = ApiService.decodeBody(response);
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
        if (latest.toLowerCase() != statusApproval.toLowerCase()) {
          Get.snackbar(
            'Status Tidak Berubah',
            'Server masih mengembalikan "$latest" (diminta "$statusApproval").',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.shade800,
            colorText: Colors.white,
          );
          return;
        }

        final isReject = statusApproval.toLowerCase() == 'ditolak';
        Get.snackbar(
          isReject ? 'Ditolak' : 'Disetujui',
          (json['message'] ??
                  (isReject
                      ? 'Pengajuan maintenance berhasil ditolak.'
                      : 'Pengajuan maintenance berhasil disetujui.'))
              .toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: isReject ? Colors.red.shade700 : Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Gagal',
          ApiService.extractMessage(response, 'Gagal memperbarui approval.'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat menyimpan keputusan approval.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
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
            backgroundColor: Colors.red,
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
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'Koneksi Gagal',
        'Tidak dapat mengunduh laporan PDF.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isDownloadingPdf.value = false;
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    catatanController.dispose();
    super.onClose();
  }
}