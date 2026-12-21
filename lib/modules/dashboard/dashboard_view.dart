import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart';
import 'package:kosong/routes/app_routes.dart';
import 'package:kosong/services/api_service.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.navy),
            );
          }

          return RefreshIndicator(
            color: AppColors.navy,
            onRefresh: () => controller.fetchDashboardData(showLoader: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (controller.errorMessage.value.isNotEmpty)
                          _buildErrorBanner(controller.errorMessage.value),
                        _sectionTitle('Ringkasan Operasional'),
                        const SizedBox(height: 12),
                        _buildStatsGrid(),
                        const SizedBox(height: 24),
                        _sectionTitle('Tren Biaya Maintenance (6 Bulan)'),
                        const SizedBox(height: 12),
                        _buildCostTrendCard(),
                        const SizedBox(height: 24),
                        _sectionTitle('Kondisi Inventaris'),
                        const SizedBox(height: 12),
                        _buildInventarisCard(),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _sectionTitle('Antrean Approval'),
                            TextButton(
                              onPressed: () => Get.toNamed(
                                Routes.MAINTENANCES,
                                arguments: {'status_approval': 'Menunggu Approval'},
                              ),
                              child: const Text(
                                'Lihat Semua',
                                style: TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _buildApprovalQueue(),
                        const SizedBox(height: 24),
                        _sectionTitle('Akses Cepat Modul'),
                        const SizedBox(height: 12),
                        _buildMenuList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final name = (controller.user['name'] ?? 'User').toString();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, topPadding + 20, 24, 28),
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo,',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ApiService.roleLabel,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Colors.white12,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.business_rounded, color: AppColors.yellow, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String msg) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Text(msg, style: TextStyle(color: Colors.red.shade800)),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _buildStatsGrid() {
    final s = controller.summary;
    final biayaBulanIni = ApiService.toDouble(s['biaya_bulan_ini']);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 640;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isWide ? 4 : 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: isWide ? 1.35 : 1.25,
          children: [
            _statCard(
              title: 'Total Unit',
              value: '${ApiService.toInt(s['total_unit'])}',
              subtitle: '${ApiService.toInt(s['unit_tersedia'])} tersedia',
              icon: Icons.apartment_rounded,
            ),
            _statCard(
              title: 'Menunggu Approval',
              value: '${ApiService.toInt(s['menunggu_approval'])}',
              subtitle: '${ApiService.toInt(s['maintenance_diproses'])} diproses',
              icon: Icons.pending_actions_rounded,
              highlight: ApiService.toInt(s['menunggu_approval']) > 0,
            ),
            _statCard(
              title: 'Biaya Bulan Ini',
              value: ApiService.formatRupiah(biayaBulanIni),
              subtitle: '${ApiService.toInt(s['maintenance_selesai'])} selesai',
              icon: Icons.payments_outlined,
              isCurrency: true,
            ),
            _statCard(
              title: 'Total Inventaris',
              value: '${ApiService.toInt(s['total_inventaris_qty'])}',
              subtitle: '${ApiService.toInt(s['total_inventaris_item'])} jenis barang',
              icon: Icons.inventory_2_outlined,
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    bool highlight = false,
    bool isCurrency = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFFFF8E1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: highlight ? Border.all(color: AppColors.yellow, width: 1.5) : null,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.yellow.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppColors.navy),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isCurrency ? 20 : 26,
                fontWeight: FontWeight.w900,
                color: AppColors.navy,
              ),
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildCostTrendCard() {
    final rows = controller.costTrend;
    if (rows.isEmpty) {
      return _emptyCard('Belum ada data tren biaya.');
    }

    final maxBiaya = rows.fold<double>(
      1,
      (prev, e) {
        final v = ApiService.toDouble(e['total_biaya']);
        return v > prev ? v : prev;
      },
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: SizedBox(
        height: 170,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: rows.map((row) {
            final biaya = ApiService.toDouble(row['total_biaya']);
            final ratio = (biaya / maxBiaya).clamp(0.0, 1.0);
            final label = (row['label'] ?? '').toString();
            final jumlah = ApiService.toInt(row['jumlah']);

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$jumlah tiket',
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 6),
                    Tooltip(
                      message: '$label: ${ApiService.formatRupiah(biaya)}',
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: (95 * ratio).clamp(6, 95).toDouble(),
                        width: 28,
                        decoration: BoxDecoration(
                          color: biaya > 0 ? AppColors.navy : AppColors.fieldFill,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildInventarisCard() {
    final items = controller.inventarisKondisi;
    if (items.isEmpty) return _emptyCard('Belum ada data inventaris.');

    Color colorFor(String kondisi) {
      switch (kondisi) {
        case 'Baik':
          return Colors.green.shade700;
        case 'Rusak Ringan':
          return Colors.orange.shade700;
        case 'Rusak Berat':
          return Colors.red.shade700;
        default:
          return Colors.blueGrey.shade700;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items.map((item) {
          final kondisi = (item['kondisi'] ?? '-').toString();
          final qty = ApiService.toInt(item['total_qty']);
          final jenis = ApiService.toInt(item['total_item']);
          final color = colorFor(kondisi);

          return Container(
            width: 148,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kondisi,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$qty unit',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  '$jenis data barang',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildApprovalQueue() {
    final queue = controller.approvalQueue;
    if (queue.isEmpty) {
      return _emptyCard('Tidak ada tiket yang menunggu approval.');
    }

    return Column(
      children: queue.map((item) {
        final id = ApiService.toInt(item['id']);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: _cardDecoration(),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.yellow.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.fact_check_outlined, color: AppColors.navy),
            ),
            title: Text(
              '${item['lokasi_unit'] ?? '-'} • ${item['kategori_kerusakan'] ?? '-'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              '${ApiService.formatRupiah(ApiService.toDouble(item['total_biaya']))} • ${item['tanggal_formatted'] ?? '-'}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.navy),
            onTap: () => Get.toNamed(Routes.MAINTENANCE_DETAIL, arguments: id),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMenuList() {
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _menuTile(
            icon: Icons.build_circle_outlined,
            title: 'Maintenance & Approval',
            subtitle: 'Lihat tiket, setujui/tolak biaya, unduh PDF',
            onTap: () => Get.toNamed(Routes.MAINTENANCES),
          ),
          Divider(height: 1, indent: 72, endIndent: 16, color: AppColors.navy.withValues(alpha: 0.08)),
          _menuTile(
            icon: Icons.apartment_outlined,
            title: 'Manajemen Unit',
            subtitle: 'Lihat daftar & detail Kost/Ruko (read-only)',
            onTap: () => Get.toNamed(Routes.UNITS),
          ),
          Divider(height: 1, indent: 72, endIndent: 16, color: AppColors.navy.withValues(alpha: 0.08)),
          _menuTile(
            icon: Icons.inventory_2_outlined,
            title: 'Inventaris',
            subtitle: ApiService.isSpv
                ? 'Lihat & audit kondisi inventaris'
                : 'Lihat daftar & kondisi inventaris (read-only)',
            onTap: () => Get.toNamed(Routes.INVENTARIS),
          ),
        ],
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.navy.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.navy),
      ),
      title: Text(
        title,
        style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.navy),
      onTap: onTap,
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );
}