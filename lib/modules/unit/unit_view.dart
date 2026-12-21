import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/unit/unit_controller.dart';
import 'package:kosong/routes/app_routes.dart';
import 'package:kosong/services/api_service.dart';


class UnitView extends GetView<UnitController> {
  const UnitView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Manajemen Unit',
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
                  onSubmitted: (_) => controller.fetchUnits(),
                  style: const TextStyle(color: AppColors.navy),
                  decoration: InputDecoration(
                    hintText: 'Cari nama unit, tipe, alamat...',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.textMuted),
                      onPressed: () {
                        controller.searchController.clear();
                        controller.fetchUnits();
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
                  () => Row(
                    children: [
                      _chip('Semua', ''),
                      _chip('Kost', 'Kost'),
                      _chip('Ruko', 'Ruko'),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Lihat Saja',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ),
                    ],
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
              if (controller.units.isEmpty) {
                return const Center(
                  child: Text('Data unit tidak ditemukan.'),
                );
              }

              return RefreshIndicator(
                color: AppColors.navy,
                onRefresh: controller.fetchUnits,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.units.length,
                  itemBuilder: (context, i) {
                    final u = controller.units[i];
                    final id = ApiService.toInt(u['id']);
                    final fotoUrl = (u['foto_url'] ?? '').toString();
                    final status = (u['status'] ?? '').toString();
                    final statusColor = status == 'tersedia'
                        ? Colors.green.shade700
                        : status == 'perawatan'
                            ? Colors.orange.shade800
                            : Colors.blueGrey.shade700;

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
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _thumbPlaceholder(),
                                )
                              : _thumbPlaceholder(),
                        ),
                        title: Text(
                          (u['nama_unit'] ?? '-').toString(),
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
                              '${u['jenis_unit'] ?? '-'} ${u['tipe_unit'] ?? ''} • ${u['ukuran'] ?? '-'}',
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  ApiService.formatRupiah(ApiService.toDouble(u['harga'])),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    (u['status_label'] ?? status).toString(),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.navy),
                        onTap: () => Get.toNamed(Routes.UNIT_DETAIL, arguments: id),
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
    final active = controller.selectedJenis.value == value;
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
          controller.selectedJenis.value = value;
          controller.fetchUnits();
        },
      ),
    );
  }

  Widget _thumbPlaceholder() => Container(
        width: 64,
        height: 64,
        color: AppColors.fieldFill,
        child: const Icon(Icons.apartment_rounded, color: AppColors.navy),
      );
}