import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:kosong/modules/unit/unit_controller.dart';
import 'package:kosong/services/api_service.dart';

class UnitDetailView extends StatefulWidget {
  const UnitDetailView({super.key});

  @override
  State<UnitDetailView> createState() => _UnitDetailViewState();
}

class _UnitDetailViewState extends State<UnitDetailView> {
  final UnitController controller = Get.find<UnitController>();

  @override
  void initState() {
    super.initState();
    final id = Get.arguments is int
        ? Get.arguments as int
        : ApiService.toInt(Get.arguments);
    if (id > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchDetail(id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Unit',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoadingDetail.value) {
          return const _UnitDetailSkeleton();
        }

        final u = controller.selectedUnit;
        if (u.isEmpty) {
          return const Center(child: Text('Data unit tidak ditemukan.'));
        }

        final fotoUrl = (u['foto_url'] ?? '').toString().trim();
        final gallery = _extractGalleryUrls(u['gambar_urls']);
        final status = (u['status'] ?? '').toString();
        final statusLabel = (u['status_label'] ?? status).toString();
        final statusColor = _statusColor(status);
        final namaUnit = _cleanText(u['nama_unit']);
        final jenisUnit = _cleanText(u['jenis_unit']);
        final tipeUnit = _cleanText(u['tipe_unit']);
        final ukuran = _cleanText(u['ukuran']);
        final alamat = _cleanText(u['alamat']);
        final kelebihanRaw = (u['kelebihan'] ?? '').toString().trim();
        final kelebihanLines = _parseKelebihan(kelebihanRaw);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto utama tetap di atas, sekarang bisa diklik untuk zoom
              if (fotoUrl.isNotEmpty) ...[
                _buildHeroPhoto(context, fotoUrl, namaUnit),
                const SizedBox(height: 16),
              ],

              // Kartu judul, status, dan harga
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
                            tipeUnit == '-'
                                ? jenisUnit
                                : '$jenisUnit • $tipeUnit',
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
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                statusLabel.isEmpty ? '-' : statusLabel,
                                style: TextStyle(
                                  color: statusColor,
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
                      namaUnit,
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
                                  'Harga Sewa',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ApiService.formatRupiah(
                                    ApiService.toDouble(u['harga']),
                                  ),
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

              // Kartu spesifikasi & lokasi
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      Icons.info_outline_rounded,
                      'Spesifikasi Unit',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _specTile(
                            Icons.domain_rounded,
                            'Jenis Unit',
                            jenisUnit,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _specTile(
                            Icons.layers_outlined,
                            'Tipe Unit',
                            tipeUnit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _specTile(
                            Icons.straighten_rounded,
                            'Ukuran',
                            ukuran,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _specTile(
                            Icons.verified_outlined,
                            'Status',
                            statusLabel.isEmpty ? '-' : statusLabel,
                            valueColor: statusColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.navy,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Alamat / Lokasi',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  alamat,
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
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Kartu kelebihan & fasilitas
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(
                      Icons.auto_awesome_outlined,
                      'Kelebihan & Fasilitas',
                    ),
                    const SizedBox(height: 12),
                    if (kelebihanLines.isEmpty)
                      const Text(
                        'Belum ada keterangan kelebihan & fasilitas.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontStyle: FontStyle.italic,
                          fontSize: 13.5,
                        ),
                      )
                    else if (kelebihanLines.length == 1)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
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
                          kelebihanLines.first,
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      )
                    else
                      Column(
                        children: kelebihanLines
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: AppColors.navy
                                            .withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item,
                                        style: const TextStyle(
                                          color: Color(0xFF334155),
                                          fontSize: 13.5,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),

              // Galeri unit dengan lightbox Next/Prev + Zoom
              if (gallery.isNotEmpty) ...[
                const SizedBox(height: 14),
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _sectionHeader(
                              Icons.photo_library_outlined,
                              'Galeri Unit',
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navy.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${gallery.length} Foto',
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Ketuk foto untuk memperbesar dan menggeser galeri.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 116,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: gallery.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, idx) => Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _openLightbox(
                                context,
                                images: gallery,
                                initialIndex: idx,
                                title: 'Galeri Unit',
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  children: [
                                    Image.network(
                                      gallery[idx],
                                      width: 132,
                                      height: 116,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                        width: 132,
                                        height: 116,
                                        color: AppColors.fieldFill,
                                        child: const Icon(
                                          Icons.broken_image_outlined,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.55),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '${idx + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 6,
                                      bottom: 6,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.55),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.zoom_in_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeroPhoto(BuildContext context, String url, String namaUnit) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openLightbox(
          context,
          images: [url],
          initialIndex: 0,
          title: namaUnit == '-' ? 'Foto Utama' : 'Foto Utama • $namaUnit',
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
                  url,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 220,
                    color: AppColors.fieldFill,
                    child: const Icon(
                      Icons.apartment_rounded,
                      size: 48,
                      color: AppColors.navy,
                    ),
                  ),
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

  void _openLightbox(
    BuildContext context, {
    required List<String> images,
    required int initialIndex,
    required String title,
  }) {
    if (images.isEmpty) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (dialogContext) => _PhotoLightboxDialog(
        images: images,
        initialIndex: initialIndex,
        title: title,
      ),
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
          Text(
            title,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );

  Widget _specTile(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) =>
      Container(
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
              style: TextStyle(
                color: valueColor ?? AppColors.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );

  List<String> _extractGalleryUrls(dynamic rawGallery) {
    final result = <String>[];
    if (rawGallery is List) {
      for (final item in rawGallery) {
        if (item is String && item.trim().isNotEmpty) {
          result.add(item.trim());
        } else if (item is Map) {
          final url = (item['url'] ?? '').toString().trim();
          if (url.isNotEmpty) result.add(url);
        }
      }
    }
    return result;
  }

  List<String> _parseKelebihan(String raw) {
    if (raw.isEmpty || raw.toLowerCase() == 'null') return [];
    return raw
        .split(RegExp(r'\r?\n'))
        .map((line) => line.replaceFirst(RegExp(r'^[-*•]\s*'), '').trim())
        .where((line) => line.isNotEmpty && line.toLowerCase() != 'null')
        .toList();
  }

  String _cleanText(dynamic value) {
    final s = (value ?? '').toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return '-';
    return s;
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'tersedia') return Colors.green.shade700;
    if (s == 'perawatan') return Colors.orange.shade800;
    return Colors.blueGrey.shade700;
  }
}

class _PhotoLightboxDialog extends StatefulWidget {
  const _PhotoLightboxDialog({
    required this.images,
    required this.initialIndex,
    required this.title,
  });

  final List<String> images;
  final int initialIndex;
  final String title;

  @override
  State<_PhotoLightboxDialog> createState() => _PhotoLightboxDialogState();
}

class _PhotoLightboxDialogState extends State<_PhotoLightboxDialog> {
  late final PageController _pageController;
  late final List<TransformationController> _zoomControllers;
  late int _currentIndex;
  bool _isZoomed = false;
  double _viewportWidth = 800;
  double _viewportHeight = 500;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.images.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    _zoomControllers = List.generate(
      widget.images.length,
      (_) => TransformationController(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final c in _zoomControllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasMultiple => widget.images.length > 1;
  bool get _canGoPrev => _currentIndex > 0;
  bool get _canGoNext => _currentIndex < widget.images.length - 1;

  void _resetZoomAt(int index) {
    if (index >= 0 && index < _zoomControllers.length) {
      _zoomControllers[index].value = Matrix4.identity();
    }
  }

  void _goToPage(int target) {
    if (target < 0 || target >= widget.images.length) return;
    _resetZoomAt(_currentIndex);
    if (_isZoomed) {
      setState(() => _isZoomed = false);
    }
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _applyScale(double targetScale) {
    final tc = _zoomControllers[_currentIndex];
    final s = targetScale.clamp(1.0, 4.0);
    if (s <= 1.01) {
      tc.value = Matrix4.identity();
    } else {
      final tx = (_viewportWidth / 2) * (1 - s);
      final ty = (_viewportHeight / 2) * (1 - s);
      tc.value = Matrix4.diagonal3Values(s, s, 1.0)
        ..setTranslationRaw(tx, ty, 0.0);
    }
    final zoomedNow = s > 1.02;
    if (zoomedNow != _isZoomed) {
      setState(() => _isZoomed = zoomedNow);
    }
  }

  void _zoomBy(double factor) {
    final currentScale =
        _zoomControllers[_currentIndex].value.getMaxScaleOnAxis();
    _applyScale(currentScale * factor);
  }

  void _toggleDoubleTapZoom() {
    final currentScale =
        _zoomControllers[_currentIndex].value.getMaxScaleOnAxis();
    _applyScale(currentScale > 1.1 ? 1.0 : 2.2);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.escape) {
              Navigator.of(context).pop();
              return KeyEventResult.handled;
            }
            if (_hasMultiple &&
                event.logicalKey == LogicalKeyboardKey.arrowRight) {
              _goToPage(_currentIndex + 1);
              return KeyEventResult.handled;
            }
            if (_hasMultiple &&
                event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              _goToPage(_currentIndex - 1);
              return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          if (_hasMultiple)
                            Text(
                              'Foto ${_currentIndex + 1} dari ${widget.images.length}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                        ],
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

              // Area foto + tombol Prev/Next
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _viewportWidth = constraints.maxWidth;
                    _viewportHeight = constraints.maxHeight;

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          physics: _isZoomed
                              ? const NeverScrollableScrollPhysics()
                              : const PageScrollPhysics(),
                          itemCount: widget.images.length,
                          onPageChanged: (index) {
                            _resetZoomAt(_currentIndex);
                            setState(() {
                              _currentIndex = index;
                              _isZoomed = false;
                            });
                          },
                          itemBuilder: (context, index) => GestureDetector(
                            onDoubleTap: _toggleDoubleTapZoom,
                            child: InteractiveViewer(
                              transformationController: _zoomControllers[index],
                              minScale: 1.0,
                              maxScale: 4.0,
                              onInteractionEnd: (_) {
                                final zoomedNow = _zoomControllers[index]
                                        .value
                                        .getMaxScaleOnAxis() >
                                    1.02;
                                if (zoomedNow != _isZoomed) {
                                  setState(() => _isZoomed = zoomedNow);
                                }
                              },
                              child: Center(
                                child: Image.network(
                                  widget.images[index],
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
                                      const Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.broken_image_outlined,
                                        color: Colors.white54,
                                        size: 48,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Gagal memuat gambar.',
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_hasMultiple) ...[
                          Positioned(
                            left: 12,
                            child: _navButton(
                              tooltip: 'Sebelumnya',
                              icon: Icons.chevron_left_rounded,
                              enabled: _canGoPrev,
                              onTap: () => _goToPage(_currentIndex - 1),
                            ),
                          ),
                          Positioned(
                            right: 12,
                            child: _navButton(
                              tooltip: 'Berikutnya',
                              icon: Icons.chevron_right_rounded,
                              enabled: _canGoNext,
                              onTap: () => _goToPage(_currentIndex + 1),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),

              // Kontrol zoom + thumbnail strip
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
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
                    if (_hasMultiple) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 54,
                        child: ListView.separated(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.images.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final active = idx == _currentIndex;
                            return GestureDetector(
                              onTap: () => _goToPage(idx),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.yellow
                                        : Colors.white24,
                                    width: active ? 2.2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Opacity(
                                    opacity: active ? 1.0 : 0.55,
                                    child: Image.network(
                                      widget.images[idx],
                                      width: 58,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                        width: 58,
                                        height: 50,
                                        color: Colors.white10,
                                        child: const Icon(
                                          Icons.broken_image_outlined,
                                          size: 18,
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navButton({
    required String tooltip,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) =>
      Material(
        color: enabled
            ? Colors.black.withValues(alpha: 0.62)
            : Colors.black.withValues(alpha: 0.25),
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white24),
        ),
        child: IconButton(
          tooltip: tooltip,
          onPressed: enabled ? onTap : null,
          iconSize: 30,
          icon: Icon(
            icon,
            color: enabled ? Colors.white : Colors.white30,
          ),
        ),
      );
}

class _UnitDetailSkeleton extends StatefulWidget {
  const _UnitDetailSkeleton();

  @override
  State<_UnitDetailSkeleton> createState() => _UnitDetailSkeletonState();
}

class _UnitDetailSkeletonState extends State<_UnitDetailSkeleton>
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
              box(height: 220, radius: 16),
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
                        box(height: 22, width: 92, radius: 16),
                        const SizedBox(width: 8),
                        box(height: 22, width: 74, radius: 16),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FractionallySizedBox(
                      widthFactor: 0.72,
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
                    box(height: 56, radius: 12),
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