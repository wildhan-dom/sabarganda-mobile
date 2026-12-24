import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/inventaris/inventaris_controller.dart';
import 'package:kosong/modules/inventaris/inventaris_detail_view.dart';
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
                  textInputAction: TextInputAction.search,
                  onChanged: controller.onSearchChanged,
                  onSubmitted: (_) => controller.triggerSearchNow(),
                  style: const TextStyle(color: AppColors.navy),
                  decoration: InputDecoration(
                    hintText: 'Cari kode, nama barang, lokasi, unit...',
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
                  () => Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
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
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const _InventarisSkeletonList();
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
                    return _InventarisCard(item: controller.items[i]);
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
          controller.selectedKondisiFilter.value = value;
          controller.fetchInventaris();
        },
      ),
    );
  }
}

class _InventarisCard extends StatefulWidget {
  const _InventarisCard({required this.item});

  final Map<String, dynamic> item;

  @override
  State<_InventarisCard> createState() => _InventarisCardState();
}

class _InventarisCardState extends State<_InventarisCard> {
  bool _imageFailed = false;

  String get _fotoUrl {
    final raw = (widget.item['foto_barang_url'] ?? '').toString().trim();
    if (raw.isEmpty || raw.toLowerCase() == 'null') return '';
    return raw;
  }

  @override
  void didUpdateWidget(covariant _InventarisCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldUrl = (oldWidget.item['foto_barang_url'] ?? '').toString().trim();
    final newUrl = (widget.item['foto_barang_url'] ?? '').toString().trim();
    if (oldUrl != newUrl) {
      _imageFailed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final id = ApiService.toInt(item['id']);
    final namaRaw = (item['nama_barang'] ?? '').toString().trim();
    final namaBarang =
        (namaRaw.isEmpty || namaRaw.toLowerCase() == 'null') ? '-' : namaRaw;
    final kodeRaw = (item['kode_barang'] ?? '').toString().trim();
    final hasKode = kodeRaw.isNotEmpty && kodeRaw.toLowerCase() != 'null';
    final titleText = hasKode ? '$namaBarang ($kodeRaw)' : namaBarang;

    final lokasiRaw = (item['lokasi_penempatan'] ?? '').toString().trim();
    final lokasi = (lokasiRaw.isEmpty || lokasiRaw.toLowerCase() == 'null')
        ? '-'
        : lokasiRaw;
    final kondisiRaw = (item['kondisi'] ?? '').toString().trim();
    final kondisi = (kondisiRaw.isEmpty || kondisiRaw.toLowerCase() == 'null')
        ? '-'
        : kondisiRaw;
    final color = _kondisiColor(kondisi);
    final hasValidPhoto = _fotoUrl.isNotEmpty && !_imageFailed;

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
        leading: hasValidPhoto
            ? InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => showInventarisPhotoLightbox(
                  context,
                  url: _fotoUrl,
                  namaBarang: namaBarang,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    children: [
                      Image.network(
                        _fotoUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          if (!_imageFailed) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                setState(() => _imageFailed = true);
                              }
                            });
                          }
                          return _noPhotoThumb();
                        },
                      ),
                      Positioned(
                        right: 3,
                        bottom: 3,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.58),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.zoom_in_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : _noPhotoThumb(),
        title: Text(
          titleText,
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
              '$lokasi • Qty: ${ApiService.toInt(item['jumlah'])}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 5),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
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
                    ApiService.isSpv ? '$kondisi • Bisa Audit' : kondisi,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!hasValidPhoto)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.image_not_supported_outlined,
                          size: 11,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Foto tidak tersedia',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
          Routes.INVENTARIS_DETAIL,
          arguments: id,
        ),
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

  Widget _noPhotoThumb() => Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2F6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.textMuted,
          size: 24,
        ),
      );
}

class _InventarisSkeletonList extends StatefulWidget {
  const _InventarisSkeletonList();

  @override
  State<_InventarisSkeletonList> createState() =>
      _InventarisSkeletonListState();
}

class _InventarisSkeletonListState extends State<_InventarisSkeletonList>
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
              _InventarisSkeletonCard(gradient: shimmerGradient),
        );
      },
    );
  }
}

class _InventarisSkeletonCard extends StatelessWidget {
  const _InventarisSkeletonCard({required this.gradient});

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
                  widthFactor: 0.7,
                  child: _box(height: 14, radius: 6),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.52,
                  child: _box(height: 11, radius: 6),
                ),
                const SizedBox(height: 8),
                _box(height: 20, width: 92, radius: 12),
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