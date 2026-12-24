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
                  textInputAction: TextInputAction.search,
                  onChanged: controller.onSearchChanged,
                  onSubmitted: (_) => controller.triggerSearchNow(),
                  style: const TextStyle(color: AppColors.navy),
                  decoration: InputDecoration(
                    hintText: 'Cari nama unit, tipe, alamat...',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: IconButton(
                      tooltip: 'Cari',
                      icon: const Icon(Icons.search, color: AppColors.navy),
                      onPressed: controller.triggerSearchNow,
                    ),
                    suffixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    suffixIcon: Obx(
                      () => controller.searchQuery.value.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(
                                Icons.clear,
                                color: AppColors.textMuted,
                              ),
                              onPressed: controller.clearSearch,
                            ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 12,
                    ),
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
                        _chip('Kost', 'Kost'),
                        _chip('Ruko', 'Ruko'),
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
                return const _UnitSkeletonList();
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
                    final statusColor = _statusColor(status);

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
                                  errorBuilder: (context, error, stackTrace) =>
                                      _thumbPlaceholder(),
                                )
                              : _thumbPlaceholder(),
                        ),
                        title: Text(
                          (u['nama_unit'] ?? '-').toString(),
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
                              '${u['jenis_unit'] ?? '-'} ${u['tipe_unit'] ?? ''} • ${u['ukuran'] ?? '-'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  ApiService.formatRupiah(
                                    ApiService.toDouble(u['harga']),
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navy,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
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
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: AppColors.navy,
                        ),
                        onTap: () => Get.toNamed(
                          Routes.UNIT_DETAIL,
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
    final active = controller.selectedJenis.value == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        selected: active,
        selectedColor: AppColors.yellow,
        backgroundColor: Colors.white,
        showCheckmark: false,
        side: BorderSide(
          color: active ? AppColors.yellow : Colors.grey.shade300,
        ),
        onSelected: (_) {
          controller.selectedJenis.value = value;
          controller.fetchUnits();
        },
      ),
    );
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'tersedia') return Colors.green.shade700;
    if (s == 'perawatan') return Colors.orange.shade800;
    return Colors.blueGrey.shade700;
  }

  Widget _thumbPlaceholder() => Container(
        width: 64,
        height: 64,
        color: AppColors.fieldFill,
        child: const Icon(Icons.apartment_rounded, color: AppColors.navy),
      );
}

class _UnitSkeletonList extends StatefulWidget {
  const _UnitSkeletonList();

  @override
  State<_UnitSkeletonList> createState() => _UnitSkeletonListState();
}

class _UnitSkeletonListState extends State<_UnitSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, _) {
        final slide = -1.5 + (_shimmerController.value * 3.0);
        final shimmerGradient = LinearGradient(
          begin: Alignment(slide - 1.0, 0),
          end: Alignment(slide + 1.0, 0),
          colors: const [
            Color(0xFFE2E8F0),
            Color(0xFFF1F5F9),
            Color(0xFFE2E8F0),
          ],
          stops: const [0.1, 0.5, 0.9],
        );

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          itemBuilder: (context, index) =>
              _UnitSkeletonCard(gradient: shimmerGradient),
        );
      },
    );
  }
}

class _UnitSkeletonCard extends StatelessWidget {
  const _UnitSkeletonCard({required this.gradient});

  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          _box(height: 64, width: 64, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.68,
                  child: _box(height: 14, radius: 6),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.55,
                  child: _box(height: 11, radius: 6),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _box(height: 14, width: 92, radius: 6),
                    const SizedBox(width: 8),
                    _box(height: 20, width: 64, radius: 12),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _box(height: 18, width: 18, radius: 4),
        ],
      ),
    );
  }

  Widget _box({
    required double height,
    double? width,
    required double radius,
  }) =>
      Container(
        height: height,
        width: width ?? double.infinity,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}