import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/inventaris/inventaris_controller.dart';
import 'package:kosong/routes/app_routes.dart';
import 'package:kosong/services/api_service.dart';

class InventarisView extends GetView<InventarisController> {
  const InventarisView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Inventaris',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.navy,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              children: [
                TextField(
                  controller: controller.searchController,
                  onSubmitted: (_) => controller.fetchInventaris(),
                  style: const TextStyle(color: AppColors.navy),
                  decoration: InputDecoration(
                    hintText: 'Cari kode, nama barang, lokasi, unit...',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.textMuted),
                      onPressed: () {
                        controller.searchController.clear();
                        controller.fetchInventaris();
                      },
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Obx(
                  () => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _chip('Semua', ''),
                        _chip('Baik', 'Baik'),
                        _chip('Rusak Ringan', 'Rusak Ringan'),
                        _chip('Rusak Berat', 'Rusak Berat'),
                        _chip('Hilang', 'Hilang'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.navy),
                );
              }
              if (controller.items.isEmpty) {
                return const Center(
                  child: Text('Data inventaris tidak ditemukan.'),
                );
              }

              return RefreshIndicator(
                color: AppColors.navy,
                onRefresh: controller.fetchInventaris,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.items.length,
                  itemBuilder: (context, i) {
                    final item = controller.items[i];
                    final id = ApiService.toInt(item['id']);
                    final kondisi = (item['kondisi'] ?? '-').toString();
                    final fotoUrl = (item['foto_barang_url'] ?? '').toString();
                    final color = _kondisiColor(kondisi);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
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
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: fotoUrl.isNotEmpty
                              ? Image.network(
                                  fotoUrl,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _placeholder(),
                                )
                              : _placeholder(),
                        ),
                        title: Text(
                          '${item['nama_barang'] ?? '-'} (${item['kode_barang'] ?? '-'})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(
                              '${item['lokasi_penempatan'] ?? '-'} • Qty: ${ApiService.toInt(item['jumlah'])}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                ApiService.isSpv
                                    ? '$kondisi • Bisa Audit'
                                    : kondisi,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: AppColors.navy,
                        ),
                        onTap: () => Get.toNamed(
                          Routes.INVENTARIS_DETAIL,
                          arguments: id,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    final active = controller.selectedKondisiFilter.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.navy : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        selected: active,
        selectedColor: AppColors.yellow,
        backgroundColor: Colors.white.withValues(alpha: 0.14),
        checkmarkColor: AppColors.navy,
        side: BorderSide.none,
        onSelected: (_) {
          controller.selectedKondisiFilter.value = value;
          controller.fetchInventaris();
        },
      ),
    );
  }

  Color _kondisiColor(String kondisi) {
    switch (kondisi) {
      case 'Baik':
        return Colors.green.shade700;
      case 'Rusak Ringan':
        return Colors.orange.shade800;
      case 'Rusak Berat':
        return Colors.red.shade700;
      default:
        return Colors.blueGrey.shade700;
    }
  }

  Widget _placeholder() => Container(
        width: 56,
        height: 56,
        color: AppColors.fieldFill,
        child: const Icon(Icons.inventory_2_outlined, color: AppColors.navy),
      );
}