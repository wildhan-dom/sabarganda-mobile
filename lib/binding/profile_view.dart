import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kosong/binding/profile.dart'; // Sesuaikan path

// Design system
const Color _navy = Color(0xFF22396F);
const Color _yellow = Color(0xFFFDC732);
const Color _surface = Color(0xFFF8F9FB);
const Color _onSurfaceVariant = Color(0xFF464555);
const Color _outline = Color(0xFF777587);
const Color _error = Color(0xFFBA1A1A);
const Color _errorContainer = Color(0xFFFFDAD6);

class ProfileView extends GetView<ProfileController> {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _surface,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Column(
                    children: [
                      _buildProfileCard(),
                      const SizedBox(height: 20),

                      // ===== Detail Akun =====
                      _buildSection(
                        label: 'Detail Akun',
                        tiles: [
                          _buildNavTile(
                            icon: Icons.badge_outlined,
                            title: 'Edit Profil',
                            subtitle: 'Foto, nama, dan informasi akun',
                          ),
                          Obx(
                            () => _buildNavTile(
                              icon: Icons.alternate_email,
                              title: 'Email & Telepon',
                              subtitle:
                                  '${controller.user['email'] ?? 'user@example.com'}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ===== Preferensi Aplikasi =====
                      _buildSection(
                        label: 'Preferensi Aplikasi',
                        tiles: [
                          _buildNavTile(
                            icon: Icons.language,
                            title: 'Bahasa',
                            subtitle: 'Bahasa tampilan aplikasi',
                          ),
                          const _SwitchTile(
                            icon: Icons.notifications_active_outlined,
                            title: 'Notifikasi Push',
                            subtitle: 'Pemberitahuan pembaruan real-time',
                            initialValue: true,
                          ),
                          const _SwitchTile(
                            icon: Icons.dark_mode_outlined,
                            title: 'Mode Gelap',
                            subtitle: 'Tampilan gelap untuk aplikasi',
                            initialValue: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ===== Keamanan & Privasi =====
                      _buildSection(
                        label: 'Keamanan & Privasi',
                        tiles: [
                          _buildNavTile(
                            icon: Icons.security,
                            title: 'Autentikasi Dua Faktor',
                            subtitle: 'SMS & aplikasi autentikator',
                          ),
                          _buildNavTile(
                            icon: Icons.fingerprint,
                            title: 'Passkey',
                            subtitle: 'Biometrik & sidik jari',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ===== Bantuan & Legal =====
                      _buildSection(
                        label: 'Bantuan & Legal',
                        tiles: [
                          _buildNavTile(
                            icon: Icons.help_outline,
                            title: 'Pusat Bantuan & FAQ',
                          ),
                          _buildNavTile(
                            icon: Icons.policy_outlined,
                            title: 'Syarat & Kebijakan Privasi',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _buildLogoutButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== TOP BAR =====================

  Widget _buildTopBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Text(
            'Profil',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              // TODO: halaman notifikasi
            },
            icon: const Icon(Icons.notifications_none, color: _onSurfaceVariant),
          ),
          const SizedBox(width: 4),
          const CircleAvatar(
            radius: 16,
            backgroundColor: _navy,
            child: Icon(Icons.person, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ===================== KARTU PROFIL =====================

  Widget _buildProfileCard() {
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.1),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Cahaya lembut di bagian atas kartu
          Positioned(
            top: -48,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 110,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      _navy.withOpacity(0.14),
                      _navy.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: _yellow,
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 38,
                      backgroundColor: _navy,
                      // Ganti dengan NetworkImage/AssetImage jika punya foto
                      child: Icon(Icons.person, size: 44, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => Text(
                      '${controller.user['name'] ?? 'User Name'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Obx(
                    () => Text(
                      '${controller.user['email'] ?? 'user@example.com'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== SECTION & TILE =====================

  Widget _buildSection({required String label, required List<Widget> tiles}) {
    // Sisipkan divider di antara tile
    final children = <Widget>[];
    for (var i = 0; i < tiles.length; i++) {
      if (i > 0) children.add(_buildDivider());
      children.add(tiles[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
              color: _onSurfaceVariant,
            ),
          ),
        ),
        // Material sebagai pembungkus utama agar ink splash ListTile terlihat
        Material(
          color: Colors.white,
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 64,
      endIndent: 16,
      color: _navy.withOpacity(0.08),
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minLeadingWidth: 36,
      horizontalTitleGap: 12,
      leading: _iconBox(icon),
      title: Text(title, style: _tileTitleStyle),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _tileSubtitleStyle,
            ),
      trailing: const Icon(Icons.chevron_right, size: 20, color: _outline),
      onTap: () {
        // TODO: aksi ketika menu diklik
      },
    );
  }

  // ===================== LOGOUT =====================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: _showLogoutDialog,
        icon: const Icon(Icons.logout, size: 20),
        label: const Text(
          'Keluar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _errorContainer.withOpacity(0.6),
          foregroundColor: _error,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    Get.defaultDialog(
      title: "Konfirmasi Logout",
      middleText: "Apakah Anda yakin ingin keluar?",
      textConfirm: "Ya, Keluar",
      textCancel: "Batal",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () => controller.logout(),
    );
  }
}

// ===================== KOMPONEN BERSAMA =====================

const TextStyle _tileTitleStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w700,
  color: _navy,
);

const TextStyle _tileSubtitleStyle = TextStyle(
  fontSize: 12,
  color: _onSurfaceVariant,
);

Widget _iconBox(IconData icon) {
  return Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: _navy.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, size: 20, color: _navy),
  );
}

/// Tile dengan toggle. State toggle dipegang sendiri (hanya tampilan),
/// sehingga ProfileView tetap GetView dan controller tidak berubah.
class _SwitchTile extends StatefulWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.initialValue,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool initialValue;

  @override
  State<_SwitchTile> createState() => _SwitchTileState();
}

class _SwitchTileState extends State<_SwitchTile> {
  late bool _value = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minLeadingWidth: 36,
      horizontalTitleGap: 12,
      leading: _iconBox(widget.icon),
      title: Text(widget.title, style: _tileTitleStyle),
      subtitle: Text(
        widget.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _tileSubtitleStyle,
      ),
      trailing: Switch(
        value: _value,
        activeColor: Colors.white,
        activeTrackColor: _navy,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFDAE2FD),
        onChanged: (v) => setState(() => _value = v),
      ),
      onTap: () => setState(() => _value = !_value),
    );
  }
}