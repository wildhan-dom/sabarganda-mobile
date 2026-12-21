import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/maintenance/maintenance_controller.dart';
import 'package:kosong/services/api_service.dart';

class MaintenanceDetailView extends StatefulWidget {
  const MaintenanceDetailView({super.key});

  @override
  State<MaintenanceDetailView> createState() => _MaintenanceDetailViewState();
}

class _MaintenanceDetailViewState extends State<MaintenanceDetailView> {
  final MaintenanceController controller = Get.find<MaintenanceController>();
  late final int _id;

  @override
  void initState() {
    super.initState();
    _id = Get.arguments is int ? Get.arguments as int : 0;
    if (_id > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchDetail(_id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Maintenance',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Unduh Laporan PDF',
              onPressed: (_id > 0 && !controller.isDownloadingPdf.value)
                  ? () => controller.downloadPdf(_id)
                  : null,
              icon: controller.isDownloadingPdf.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingDetail.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.navy),
          );
        }

        final m = controller.selectedItem;
        if (m.isEmpty) {
          return const Center(child: Text('Data maintenance tidak ditemukan.'));
        }

        final title = MaintenanceController.pickTitle(m, _id);
        final unitName = MaintenanceController.pickUnit(m);
        final biaya = MaintenanceController.pickBiaya(m);
        final deskripsi = MaintenanceController.pickDeskripsi(m);
        final catatan = MaintenanceController.pickCatatan(m);
        final statusApproval = (m['status_approval'] ?? '').toString().trim();
        final isApproved = statusApproval.toLowerCase().contains('setuju') ||
            statusApproval.toLowerCase().contains('approved');

        final fotoKerusakan = _extractUrls(
          m['foto_kerusakan_urls'] ??
              m['foto_kerusakan_url'] ??
              m['foto_kerusakan'],
        );
        final fotoSelesai = _extractUrls(
          m['foto_selesai_urls'] ?? m['foto_selesai_url'] ?? m['foto_selesai'],
        );
        final fotoNota = _extractUrls(
          m['foto_nota_urls'] ?? m['foto_nota_url'] ?? m['foto_nota'],
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ApiService.formatRupiah(biaya),
                      style: const TextStyle(
                        color: Color(0xFFB45309),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Divider(height: 24),
                    _info('Unit', unitName),
                    _info('Petugas', m['petugas']),
                    _info('Tanggal', m['tanggal_formatted'] ?? m['tanggal']),
                    _info('Prioritas', m['prioritas']),
                    _info('Status Kerja', m['status']),
                    _info('Approval', statusApproval),
                    _info('Catatan', catatan),
                    const SizedBox(height: 8),
                    const Text(
                      'Deskripsi',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      deskripsi.isEmpty ? '-' : deskripsi,
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (fotoKerusakan.isNotEmpty)
                _photoSection('Foto Kerusakan', fotoKerusakan),
              if (fotoSelesai.isNotEmpty)
                _photoSection('Foto Selesai', fotoSelesai),
              if (fotoNota.isNotEmpty) _photoSection('Foto Nota', fotoNota),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: controller.isDownloadingPdf.value
                      ? null
                      : () => controller.downloadPdf(_id),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(
                    controller.isDownloadingPdf.value
                        ? 'Menyiapkan PDF...'
                        : 'Unduh Laporan PDF',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.navy, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isApproved)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade700),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pengajuan maintenance ini sudah disetujui.',
                          style: TextStyle(
                            color: Colors.green.shade900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.yellow, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keputusan Approval',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.catatanController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Catatan Approval',
                          filled: true,
                          fillColor: AppColors.fieldFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Obx(
                        () => Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: controller.isSubmitting.value
                                      ? null
                                      : () => controller.submitApproval(
                                            _id,
                                            'Ditolak',
                                          ),
                                  icon: const Icon(Icons.close),
                                  label: const Text(
                                    'Tolak',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade700,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: controller.isSubmitting.value
                                      ? null
                                      : () => controller.submitApproval(
                                            _id,
                                            'Disetujui',
                                          ),
                                  icon: const Icon(Icons.check),
                                  label: const Text(
                                    'Setujui',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade700,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  void _previewPhoto(String title, String url) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Gagal memuat gambar.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 16,
              right: 52,
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _extractUrls(dynamic raw) {
    final urls = <String>[];
    if (raw is String && raw.isNotEmpty) {
      urls.add(raw);
    } else if (raw is List) {
      for (final item in raw) {
        if (item is String && item.isNotEmpty) {
          urls.add(item);
        } else if (item is Map) {
          final u = (item['url'] ?? '').toString();
          if (u.isNotEmpty) urls.add(u);
        }
      }
    }
    return urls;
  }

  Widget _photoSection(String title, List<String> urls) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$title (ketuk untuk perbesar)',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: urls.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, idx) => InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _previewPhoto(title, urls[idx]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      urls[idx],
                      width: 120,
                      height: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 120,
                        height: 110,
                        color: AppColors.fieldFill,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _info(String label, dynamic value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                label,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
            Expanded(
              child: Text(
                (value == null || value.toString().isEmpty)
                    ? '-'
                    : value.toString(),
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}