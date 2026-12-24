import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/inventaris/inventaris_controller.dart';
import 'package:kosong/services/api_service.dart';

void showInventarisPhotoLightbox(
  BuildContext context, {
  required String url,
  required String namaBarang,
}) {
  if (url.trim().isEmpty) return;
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.94),
    builder: (dialogContext) => _InventarisPhotoLightbox(
      url: url.trim(),
      namaBarang: namaBarang.trim().isEmpty ? '-' : namaBarang.trim(),
    ),
  );
}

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
    _id = Get.arguments is int
        ? Get.arguments as int
        : ApiService.toInt(Get.arguments);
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
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoadingDetail.value) {
          return const _InventarisDetailSkeleton();
        }

        final item = controller.selectedItem;
        if (item.isEmpty) {
          return const Center(child: Text('Data inventaris tidak ditemukan.'));
        }

        final fotoUrl = _cleanRaw(item['foto_barang_url']);
        final namaBarang = _cleanText(item['nama_barang']);
        final kodeBarang = _cleanText(item['kode_barang']);
        final kategori = _cleanText(item['kategori']);
        final namaUnit = _cleanText(item['nama_unit']);
        final lokasi = _cleanText(item['lokasi_penempatan']);
        final jumlah = ApiService.toInt(item['jumlah']);
        final kondisi = _cleanText(item['kondisi']);
        final tanggal = _cleanText(item['tanggal_formatted']);
        final hargaBeli = ApiService.toDouble(item['harga_beli']);
        final keterangan = _cleanRaw(item['keterangan']);
        final kondisiColor = _kondisiColor(kondisi);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto barang (tap-to-zoom) atau keterangan "Foto tidak tersedia"
              _HeroInventarisFoto(
                fotoUrl: fotoUrl,
                namaBarang: namaBarang,
              ),
              const SizedBox(height: 16),

              // Kartu judul, kondisi, dan harga beli
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            kategori,
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kondisiColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: kondisiColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                kondisi,
                                style: TextStyle(
                                  color: kondisiColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      namaBarang,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.yellow.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.yellow.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.yellow,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.payments_outlined,
                              color: AppColors.navy,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Harga Beli',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ApiService.formatRupiah(hargaBeli),
                                  style: const TextStyle(
                                    color: Color(0xFF92400E),
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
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
              ),

              const SizedBox(height: 14),

              // Kartu informasi & spesifikasi barang
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      Icons.info_outline_rounded,
                      'Informasi Barang',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _specTile(
                            Icons.qr_code_2_rounded,
                            'Kode Barang',
                            kodeBarang,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _specTile(
                            Icons.category_outlined,
                            'Kategori',
                            kategori,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _specTile(
                            Icons.inventory_2_outlined,
                            'Jumlah',
                            '$jumlah Unit',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _specTile(
                            Icons.calendar_today_outlined,
                            'Tgl Perolehan',
                            tanggal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _infoBox(
                      icon: Icons.domain_rounded,
                      label: 'Unit Terkait',
                      value: namaUnit,
                    ),
                    const SizedBox(height: 10),
                    _infoBox(
                      icon: Icons.location_on_outlined,
                      label: 'Lokasi Penempatan',
                      value: lokasi,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Keterangan',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (keterangan.isEmpty)
                      const Text(
                        'Belum ada keterangan.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontStyle: FontStyle.italic,
                          fontSize: 13.5,
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: const Border(
                            left: BorderSide(
                              color: AppColors.navy,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          keterangan,
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Panel Audit (SPV) atau info Read-Only (Owner)
              if (ApiService.isSpv)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.yellow, width: 1.5),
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
                      _sectionHeader(
                        Icons.fact_check_outlined,
                        'Audit Kondisi Inventaris (SPV)',
                      ),
                      const SizedBox(height: 14),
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
                            icon: controller.isSubmitting.value
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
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
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Akses Owner bersifat lihat saja (read-only). Audit kondisi inventaris dilakukan oleh SPV.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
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

  Widget _card({required Widget child}) => Container(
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
        child: child,
      );

  Widget _sectionHeader(IconData icon, String title) => Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.navy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.navy),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );

  Widget _specTile(IconData icon, String label, String value) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );

  Widget _infoBox({
    required IconData icon,
    required String label,
    required String value,
  }) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.navy, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  String _cleanRaw(dynamic value) {
    final s = (value ?? '').toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return '';
    return s;
  }

  String _cleanText(dynamic value) {
    final s = _cleanRaw(value);
    return s.isEmpty ? '-' : s;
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
}

class _HeroInventarisFoto extends StatefulWidget {
  const _HeroInventarisFoto({
    required this.fotoUrl,
    required this.namaBarang,
  });

  final String fotoUrl;
  final String namaBarang;

  @override
  State<_HeroInventarisFoto> createState() => _HeroInventarisFotoState();
}

class _HeroInventarisFotoState extends State<_HeroInventarisFoto> {
  bool _loadFailed = false;

  @override
  void didUpdateWidget(covariant _HeroInventarisFoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fotoUrl != widget.fotoUrl) {
      _loadFailed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fotoUrl.isEmpty || _loadFailed) {
      return Container(
        width: double.infinity,
        height: 176,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2F6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD5DEE8)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.navy.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.navy,
                size: 32,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Foto tidak tersedia',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.namaBarang == '-'
                  ? 'Barang inventaris ini belum memiliki foto.'
                  : 'Belum ada foto untuk ${widget.namaBarang}.',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showInventarisPhotoLightbox(
          context,
          url: widget.fotoUrl,
          namaBarang: widget.namaBarang,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Image.network(
                  widget.fotoUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    if (!_loadFailed) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() => _loadFailed = true);
                        }
                      });
                    }
                    return const SizedBox(height: 220);
                  },
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_in_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Perbesar',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InventarisPhotoLightbox extends StatefulWidget {
  const _InventarisPhotoLightbox({
    required this.url,
    required this.namaBarang,
  });

  final String url;
  final String namaBarang;

  @override
  State<_InventarisPhotoLightbox> createState() =>
      _InventarisPhotoLightboxState();
}

class _InventarisPhotoLightboxState extends State<_InventarisPhotoLightbox> {
  final TransformationController _zoomController = TransformationController();
  double _viewportWidth = 800;
  double _viewportHeight = 500;

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  void _applyScale(double targetScale) {
    final s = targetScale.clamp(1.0, 4.0);
    if (s <= 1.01) {
      _zoomController.value = Matrix4.identity();
    } else {
      final tx = (_viewportWidth / 2) * (1 - s);
      final ty = (_viewportHeight / 2) * (1 - s);
      _zoomController.value = Matrix4.diagonal3Values(s, s, 1.0)
        ..setTranslationRaw(tx, ty, 0.0);
    }
  }

  void _zoomBy(double factor) {
    final currentScale = _zoomController.value.getMaxScaleOnAxis();
    _applyScale(currentScale * factor);
  }

  void _toggleDoubleTapZoom() {
    final currentScale = _zoomController.value.getMaxScaleOnAxis();
    _applyScale(currentScale > 1.1 ? 1.0 : 2.2);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            Navigator.of(context).pop();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.namaBarang == '-'
                            ? 'Foto Barang'
                            : 'Foto Barang • ${widget.namaBarang}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _viewportWidth = constraints.maxWidth;
                    _viewportHeight = constraints.maxHeight;

                    return GestureDetector(
                      onDoubleTap: _toggleDoubleTapZoom,
                      child: InteractiveViewer(
                        transformationController: _zoomController,
                        minScale: 1.0,
                        maxScale: 4.0,
                        child: Center(
                          child: Image.network(
                            widget.url,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.yellow,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Colors.white54,
                                  size: 48,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Foto tidak tersedia',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (widget.namaBarang != '-') ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Gambar untuk ${widget.namaBarang} gagal dimuat.',
                                    style:
                                        const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Perkecil',
                        iconSize: 20,
                        onPressed: () => _zoomBy(1 / 1.4),
                        icon: const Icon(
                          Icons.zoom_out_rounded,
                          color: Colors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _applyScale(1.0),
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Perbesar',
                        iconSize: 20,
                        onPressed: () => _zoomBy(1.4),
                        icon: const Icon(
                          Icons.zoom_in_rounded,
                          color: Colors.white,
                        ),
                      ),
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
}

class _InventarisDetailSkeleton extends StatefulWidget {
  const _InventarisDetailSkeleton();

  @override
  State<_InventarisDetailSkeleton> createState() =>
      _InventarisDetailSkeletonState();
}

class _InventarisDetailSkeletonState extends State<_InventarisDetailSkeleton>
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
        final g = LinearGradient(
          begin: Alignment(slide - 1.0, 0),
          end: Alignment(slide + 1.0, 0),
          colors: const [
            Color(0xFFE2E8F0),
            Color(0xFFF1F5F9),
            Color(0xFFE2E8F0),
          ],
          stops: const [0.1, 0.5, 0.9],
        );

        Widget box({
          required double height,
          double? width,
          double radius = 10,
        }) =>
            Container(
              height: height,
              width: width ?? double.infinity,
              decoration: BoxDecoration(
                gradient: g,
                borderRadius: BorderRadius.circular(radius),
              ),
            );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            children: [
              box(height: 200, radius: 16),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        box(height: 22, width: 84, radius: 16),
                        const SizedBox(width: 8),
                        box(height: 22, width: 72, radius: 16),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FractionallySizedBox(
                      widthFactor: 0.65,
                      child: box(height: 20, radius: 8),
                    ),
                    const SizedBox(height: 14),
                    box(height: 58, radius: 12),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: box(height: 62, radius: 12)),
                        const SizedBox(width: 10),
                        Expanded(child: box(height: 62, radius: 12)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: box(height: 62, radius: 12)),
                        const SizedBox(width: 10),
                        Expanded(child: box(height: 62, radius: 12)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    box(height: 54, radius: 12),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}