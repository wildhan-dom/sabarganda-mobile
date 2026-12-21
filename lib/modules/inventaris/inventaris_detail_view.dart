import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/inventaris/inventaris_controller.dart';
import 'package:kosong/services/api_service.dart';

class InventarisDetailView extends StatefulWidget {
  const InventarisDetailView({super.key});

  @override
  State<InventarisDetailView> createState() => _InventarisDetailViewState();
}

class _InventarisDetailViewState extends State<InventarisDetailView> {
  static const List<String> _kondisiOptions = [
    'Baik',
    'Rusak Ringan',
    'Rusak Berat',
    'Hilang',
  ];

  final InventarisController controller = Get.find<InventarisController>();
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
          'Detail Inventaris',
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

        final item = controller.selectedItem;
        if (item.isEmpty) {
          return const Center(child: Text('Data inventaris tidak ditemukan.'));
        }

        final fotoUrl = (item['foto_barang_url'] ?? '').toString();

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
                    height: 200,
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
                      (item['nama_barang'] ?? '-').toString(),
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Divider(height: 24),
                    _info('Kode Barang', item['kode_barang']),
                    _info('Kategori', item['kategori']),
                    _info('Unit', item['nama_unit']),
                    _info('Lokasi', item['lokasi_penempatan']),
                    _info('Jumlah', item['jumlah']),
                    _info('Kondisi', item['kondisi']),
                    _info('Tgl Perolehan', item['tanggal_formatted']),
                    _info(
                      'Harga Beli',
                      ApiService.formatRupiah(
                        ApiService.toDouble(item['harga_beli']),
                      ),
                    ),
                    _info('Keterangan', item['keterangan']),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (ApiService.isSpv)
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
                        'Audit Kondisi Inventaris (SPV)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(() {
                        final selected =
                            _kondisiOptions.contains(controller.formKondisi.value)
                                ? controller.formKondisi.value
                                : _kondisiOptions.first;
                        return DropdownButtonFormField<String>(
                          key: ValueKey(selected),
                          initialValue: selected,
                          items: _kondisiOptions
                              .map(
                                (k) => DropdownMenuItem(
                                  value: k,
                                  child: Text(k),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) controller.formKondisi.value = v;
                          },
                          decoration: InputDecoration(
                            labelText: 'Kondisi Barang',
                            filled: true,
                            fillColor: AppColors.fieldFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.keteranganController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Keterangan Audit',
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
                        () => SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: controller.isSubmitting.value
                                ? null
                                : () => controller.submitAudit(_id),
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              controller.isSubmitting.value
                                  ? 'Menyimpan...'
                                  : 'Simpan Audit',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navy,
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
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.fieldFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Akses Owner bersifat lihat saja (read-only). Audit kondisi inventaris dilakukan oleh SPV.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  ),
                ),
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
              width: 120,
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