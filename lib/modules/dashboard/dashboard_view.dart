import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/dashboard/dashboard_controller.dart'; // Sesuaikan path

class DashboardView extends GetView<DashboardController> {
  const DashboardView({Key? key}) : super(key: key);

  // Design system
  static const Color _navy = Color(0xFF22396F);
  static const Color _yellow = Color(0xFFFDC732);
  static const Color _background = Color(0xFFF8F9FB);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ikon status bar terang karena header berwarna navy
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _background,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: _navy),
            );
          }

          return RefreshIndicator(
            color: _navy,
            onRefresh: () async {
              await Future.sync(() => controller.fetchDashboardData());
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(
                    context,
                    name: '${controller.user['name'] ?? 'User'}',
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('Dashboard'),
                        const SizedBox(height: 12),
                        _buildStatsGrid(),
                        const SizedBox(height: 28),
                        _buildSectionTitle('Menu'),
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

  // ===================== HEADER =====================

  Widget _buildHeader(BuildContext context, {required String name}) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, topPadding + 24, 24, 32),
      decoration: const BoxDecoration(
        color: _navy,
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
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Semoga harimu menyenangkan!',
                  style: TextStyle(
                    color: _yellow,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: _yellow,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: _navy, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _navy,
        fontSize: 20,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  // ===================== STATISTIK =====================

  Widget _buildStatsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsif: 2 kolom di HP, 4 kolom di layar lebar
        final isWide = constraints.maxWidth >= 600;
        final crossAxisCount = isWide ? 4 : 2;

        return Obx(
          () => GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isWide ? 1.0 : 1.1,
            children: [
              _buildStatCard(
                title: 'User',
                value: controller.totalUser.value.toString(),
                icon: Icons.person_outline,
              ),
              _buildStatCard(
                title: 'Ruangan',
                value: controller.totalRuangan.value.toString(),
                icon: Icons.home_outlined,
              ),
              _buildStatCard(
                title: 'Total Booking',
                value: controller.totalBooking.value.toString(),
                icon: Icons.calendar_today_outlined,
              ),
              _buildStatCard(
                title: 'Ruangan Tersedia',
                value: controller.ruanganTersedia.value.toString(),
                icon: Icons.check_circle_outline,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _yellow.withOpacity(0.25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: _navy),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: _navy,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _navy.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== DAFTAR MENU =====================

  Widget _buildMenuList() {
    // Material sebagai pembungkus utama (bukan Container + BoxDecoration)
    // supaya ink splash ListTile tetap terlihat.
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.1),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildMenuTile(
            icon: Icons.settings_outlined,
            title: 'Pengaturan',
            subtitle: 'Atur preferensi akun dan aplikasi',
          ),
          _buildMenuDivider(),
          _buildMenuTile(
            icon: Icons.history,
            title: 'Riwayat',
            subtitle: 'Lihat aktivitas dan booking sebelumnya',
          ),
          _buildMenuDivider(),
          _buildMenuTile(
            icon: Icons.help_outline,
            title: 'Bantuan',
            subtitle: 'Pusat bantuan dan pertanyaan umum',
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _navy.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: _navy),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: _navy,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: _navy.withOpacity(0.6),
          fontSize: 12,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: _navy),
      onTap: () {
        // TODO: arahkan ke halaman terkait
        Get.snackbar(
          title,
          'Halaman ini belum tersedia.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      },
    );
  }

  Widget _buildMenuDivider() {
    return Divider(
      height: 1,
      indent: 76,
      endIndent: 16,
      color: _navy.withOpacity(0.08),
    );
  }
}