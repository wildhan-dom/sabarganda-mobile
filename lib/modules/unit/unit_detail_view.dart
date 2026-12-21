import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/unit/unit_controller.dart';
import 'package:kosong/services/api_service.dart';

class UnitDetailView extends StatefulWidget {
  const UnitDetailView({super.key});

  @override
  State<UnitDetailView> createState() => _UnitDetailViewState();
}

class _UnitDetailViewState extends State<UnitDetailView> {
  final UnitController controller = Get.find<UnitController>();

  @override
  void initState() {
    super.initState();
    final id = Get.arguments is int ? Get.arguments as int : 0;
    if (id > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchDetail(id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Unit',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoadingDetail.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.navy),
          );
        }

        final u = controller.selectedUnit;
        if (u.isEmpty) {
          return const Center(child: Text('Data unit tidak ditemukan.'));
        }

        final fotoUrl = (u['foto_url'] ?? '').toString();
        final rawGallery = u['gambar_urls'];
        final gallery = <String>[];
        if (rawGallery is List) {
          for (final item in rawGallery) {
            if (item is Map) {
              final url = (item['url'] ?? '').toString();
              if (url.isNotEmpty) gallery.add(url);
            }
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (fotoUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    fotoUrl,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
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
                      (u['nama_unit'] ?? '-').toString(),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ApiService.formatRupiah(ApiService.toDouble(u['harga'])),
                      style: const TextStyle(
                        color: Color(0xFFB45309),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Divider(height: 24),
                    _info('Jenis Unit', u['jenis_unit']),
                    _info('Tipe Unit', u['tipe_unit']),
                    _info('Ukuran', u['ukuran']),
                    _info('Status', u['status_label']),
                    _info('Alamat', u['alamat']),
                    const SizedBox(height: 8),
                    const Text(
                      'Kelebihan & Fasilitas',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (u['kelebihan'] ?? '-').toString(),
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (gallery.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Galeri Unit',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: gallery.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemBuilder: (context, idx) => ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        gallery[idx],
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
              ],
            ],
          ),
        );
      }),
    );
  }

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