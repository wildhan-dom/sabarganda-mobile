import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/maintenance/maintenance_controller.dart';
import 'package:kosong/routes/app_routes.dart';
import 'package:kosong/services/api_service.dart';

class MaintenanceView extends GetView<MaintenanceController> {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Maintenance',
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
                    hintText: 'Cari kategori kerusakan, unit, petugas...',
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
                        _chip('Menunggu', 'Menunggu'),
                        _chip('Disetujui', 'Disetujui'),
                        _chip('Ditolak', 'Ditolak'),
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
                return const _MaintenanceSkeletonList();
              }
              if (controller.items.isEmpty) {
                return const Center(
                  child: Text('Data maintenance tidak ditemukan.'),
                );
              }

              return RefreshIndicator(
                color: AppColors.navy,
                onRefresh: controller.fetchMaintenances,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.items.length,
                  itemBuilder: (context, i) {
                    final item = controller.items[i];
                    final id = ApiService.toInt(item['id']);
                    final title = MaintenanceController.pickTitle(item, id);
                    final unit = MaintenanceController.pickUnit(item);
                    final biaya = MaintenanceController.pickBiaya(item);
                    final approval =
                        (item['status_approval'] ?? '-').toString();
                    final approvalColor = _approvalColor(approval);
                    final fotoUrl = _firstPhoto(item);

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
                          title,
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
                              '$unit • ${ApiService.formatRupiah(biaya)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                                color: approvalColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                approval,
                                style: TextStyle(
                                  color: approvalColor,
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
                          Routes.MAINTENANCE_DETAIL,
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
    final active = controller.selectedApprovalFilter.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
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
          controller.selectedApprovalFilter.value = value;
          controller.fetchMaintenances();
        },
      ),
    );
  }

  String _firstPhoto(Map<String, dynamic> item) {
    final raw = item['foto_kerusakan_urls'] ??
        item['foto_kerusakan_url'] ??
        item['foto_kerusakan'];
    if (raw is String && raw.isNotEmpty) return raw;
    if (raw is List && raw.isNotEmpty) {
      final first = raw.first;
      if (first is String) return first;
      if (first is Map) return (first['url'] ?? '').toString();
    }
    return '';
  }

  Color _approvalColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('setuju') || s.contains('approved')) {
      return Colors.green.shade700;
    }
    if (s.contains('tolak') || s.contains('reject')) {
      return Colors.red.shade700;
    }
    if (s.contains('tunggu') || s.contains('pending')) {
      return Colors.orange.shade800;
    }
    return Colors.blueGrey.shade700;
  }

  Widget _placeholder() => Container(
        width: 56,
        height: 56,
        color: AppColors.fieldFill,
        child: const Icon(Icons.build_outlined, color: AppColors.navy),
      );
}

class _MaintenanceSkeletonList extends StatefulWidget {
  const _MaintenanceSkeletonList();

  @override
  State<_MaintenanceSkeletonList> createState() =>
      _MaintenanceSkeletonListState();
}

class _MaintenanceSkeletonListState extends State<_MaintenanceSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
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
          itemBuilder: (context, index) => _SkeletonCard(
            gradient: shimmerGradient,
          ),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.gradient});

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
          _box(height: 56, width: 56, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.72,
                  child: _box(height: 14, radius: 6),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.52,
                  child: _box(height: 11, radius: 6),
                ),
                const SizedBox(height: 8),
                _box(height: 20, width: 78, radius: 12),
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