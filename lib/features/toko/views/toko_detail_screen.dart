import 'package:flutter/material.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../core/theme/app_theme.dart';
import '../models/product.dart';
import '../viewmodels/toko_detail_view_model.dart';
import '../widgets/hampers_card.dart';

class TokoDetailScreen extends StatefulWidget {
  final int? storeId;
  final String nama;
  final String gambar;
  final String alamat;
  final String jamBuka;
  final String deskripsi;
  final String nomorWhatsApp;
  final AppDependencies? dependencies;

  const TokoDetailScreen({
    super.key,
    this.storeId,
    required this.nama,
    required this.gambar,
    required this.alamat,
    required this.jamBuka,
    required this.deskripsi,
    this.nomorWhatsApp = '',
    this.dependencies,
  });

  @override
  State<TokoDetailScreen> createState() => _TokoDetailScreenState();
}

class _TokoDetailScreenState extends State<TokoDetailScreen> {
  late final TokoDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();

    final dependencies = widget.dependencies ?? AppDependencies.instance;

    _viewModel = TokoDetailViewModel(
      storeId: widget.storeId,
      storeName: widget.nama,
      address: widget.alamat,
      phoneNumber: widget.nomorWhatsApp,
      productRepository: dependencies.productRepository,
      tokoRepository: dependencies.tokoRepository,
      hampersRepository: dependencies.hampersRepository,
      linkLauncher: dependencies.externalLinkLauncher,
    )..addListener(_onViewModelChanged);

    _viewModel.loadProducts();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  String _imageUrl(String image) {
    if (image.isEmpty) return '';

    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }

    return 'http://10.0.2.2:5000${image.startsWith('/') ? image : '/$image'}';
  }

  Widget _networkImage(
    String image, {
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    final url = _imageUrl(image);

    if (url.isEmpty) {
      return _imagePlaceholder(height: height);
    }

    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: fit,
      errorBuilder: (_, _, _) => _imagePlaceholder(height: height),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return Container(
          height: height,
          color: const Color(0xFFF3EEE9),
          alignment: Alignment.center,
          child: const CircularProgressIndicator(
            color: AppTheme.primary,
            strokeWidth: 2,
          ),
        );
      },
    );
  }

  Future<void> _hubungiToko() async {
    final berhasil = await _viewModel.contactStore();

    if (!berhasil && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi terkait.')),
      );
    }
  }

  Future<void> _bukaPeta() async {
    final berhasil = await _viewModel.openMap();

    if (!berhasil && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi terkait.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildStoreIntroduction()),
            SliverToBoxAdapter(child: _buildStoreInformation()),
            SliverToBoxAdapter(child: _buildLocation()),
            SliverToBoxAdapter(child: _buildCatalogHeader()),
            SliverToBoxAdapter(child: _buildCategoryFilters()),
            _buildProductContent(),
            if (_viewModel.hampers.isNotEmpty) ...[
              SliverToBoxAdapter(child: _buildHampersHeader()),
              SliverToBoxAdapter(child: _buildHampersList()),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _buildContactButton(),
    );
  }

  Widget _buildProductContent() {
    if (_viewModel.isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(35),
          child: Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          ),
        ),
      );
    }

    if (_viewModel.errorMessage != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.wifi_off, size: 40, color: AppTheme.textGrey),
              const SizedBox(height: 10),
              Text(
                'Gagal mengambil produk toko.',
                style: const TextStyle(
                  color: AppTheme.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textGrey, fontSize: 11),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _viewModel.loadProducts,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_viewModel.products.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(
              'Belum ada produk pada kategori ini.',
              style: TextStyle(color: AppTheme.textGrey),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(19, 8, 19, 20),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          return _buildProductCard(_viewModel.products[index]);
        }, childCount: _viewModel.products.length),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 16,
          childAspectRatio: 0.73,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 20, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            color: AppTheme.primary,
          ),
          const SizedBox(width: 4),
          const Text(
            'Detail Toko',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreIntroduction() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 0, 19, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: AspectRatio(
              aspectRatio: 1.18,
              child: _networkImage(widget.gambar),
            ),
          ),
          const SizedBox(height: 17),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: const [
              _InfoBadge(
                label: 'Produsen Tempe Higienis Sejak 1988',
                color: Color(0xFFD8E9C9),
                textColor: Color(0xFF536B45),
              ),
              _InfoBadge(
                label: 'Keluarga Pengrajin Sanan Asli',
                color: Color(0xFFF0E8E2),
                textColor: Color(0xFF6C5143),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.nama,
            style: const TextStyle(
              fontSize: 25,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            widget.deskripsi,
            style: const TextStyle(
              fontSize: 14,
              height: 1.55,
              color: AppTheme.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreInformation() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 19),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF1EC),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            _informationRow(
              icon: Icons.location_on_outlined,
              title: 'ALAMAT LENGKAP',
              content: widget.alamat,
            ),
            const SizedBox(height: 17),
            _informationRow(
              icon: Icons.access_time,
              title: 'JAM BUKA',
              content: 'Senin - Minggu: ${widget.jamBuka}',
              subtitle: 'Buka Hari Ini',
              iconBackground: const Color(0xFFD7E9C9),
            ),
            const SizedBox(height: 17),
            _informationRow(
              icon: Icons.call_outlined,
              title: 'KONTAK LANGSUNG',
              content: widget.nomorWhatsApp.isEmpty
                  ? 'Nomor WhatsApp belum tersedia'
                  : '+${widget.nomorWhatsApp.replaceAll(RegExp(r'[^0-9]'), '')}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _informationRow({
    required IconData icon,
    required String title,
    required String content,
    String? subtitle,
    Color iconBackground = const Color(0xFFEDE5E0),
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBackground,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 19, color: const Color(0xFF62402D)),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textGrey,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppTheme.textDark,
                ),
              ),
              if (subtitle != null)
                Text(
                  '• $subtitle',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF607C4A),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 32, 19, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lokasi Sentra Produksi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                'Akses Mudah',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF61744E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              width: double.infinity,
              height: 175,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: _StoreMapPainter()),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF542D1C),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 17,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          widget.nama,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton.icon(
              onPressed: _bukaPeta,
              icon: const Icon(Icons.directions_outlined, size: 19),
              label: const Text('Buka Petunjuk Arah (Google Maps)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(19, 34, 19, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Katalog Produk & Harga',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Daftar produk langsung dari etalase toko',
            style: TextStyle(fontSize: 13, color: AppTheme.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    final categories = _viewModel.categories;

    return SizedBox(
      height: 55,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(19, 12, 19, 5),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category == _viewModel.activeCategory;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => _viewModel.selectCategory(category),
            labelStyle: TextStyle(
              fontSize: 11,
              color: selected ? Colors.white : AppTheme.textDark,
            ),
            backgroundColor: const Color(0xFFF0E8E2),
            selectedColor: AppTheme.primary,
            side: BorderSide.none,
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: SizedBox(
              width: double.infinity,
              child: _networkImage(product.image),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.ukuran,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textGrey,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    product.variant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textGrey,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.price,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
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

  Widget _buildHampersHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(19, 16, 19, 0),
      child: Text(
        'Paket Hampers',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppTheme.textDark,
        ),
      ),
    );
  }

  Widget _buildHampersList() {
    return SizedBox(
      height: 260,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(19, 8, 19, 0),
        scrollDirection: Axis.horizontal,
        children: _viewModel.hampers
            .expand(
              (hampers) => [
                HampersCard(
                  image: hampers.image,
                  name: hampers.name,
                  store: hampers.store,
                  description: hampers.description,
                  price: hampers.price,
                ),
                const SizedBox(width: 12),
              ],
            )
            .toList(),
      ),
    );
  }

  Widget _buildContactButton() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(19, 10, 19, 8),
        decoration: const BoxDecoration(
          color: AppTheme.background,
          boxShadow: [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 47,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _hubungiToko,
                icon: const Icon(Icons.chat_outlined, size: 21),
                label: const Text(
                  'Hubungi Toko via WhatsApp',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF20CA68),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Tanya stok, varian, dan pemesanan langsung ke pemilik toko',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppTheme.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder({double? height}) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFF3EEE9),
      alignment: Alignment.center,
      child: const Icon(
        Icons.storefront_outlined,
        color: Color(0xFFB7ADA5),
        size: 36,
      ),
    );
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_onViewModelChanged)
      ..dispose();

    super.dispose();
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _InfoBadge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _StoreMapPainter extends CustomPainter {
  const _StoreMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    Offset point(double x, double y) => Offset(size.width * x, size.height * y);

    canvas.drawColor(const Color(0xFFE9E9E3), BlendMode.src);

    final parkPaint = Paint()..color = const Color(0xFFC9E2CD);
    final blocksPaint = Paint()..color = const Color(0xFFF3F0E9);
    final roadEdgePaint = Paint()
      ..color = const Color(0xFFD4D1C9)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roadPaint = Paint()
      ..color = const Color(0xFFFFFEFA)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final park = Path()
      ..moveTo(size.width * .68, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * .54)
      ..quadraticBezierTo(
        size.width * .82,
        size.height * .48,
        size.width * .72,
        size.height * .33,
      )
      ..close();
    canvas.drawPath(park, parkPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .05,
          size.height * .69,
          size.width * .23,
          size.height * .24,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    for (final rect in [
      Rect.fromLTWH(
        size.width * .04,
        size.height * .12,
        size.width * .17,
        size.height * .16,
      ),
      Rect.fromLTWH(
        size.width * .29,
        size.height * .08,
        size.width * .15,
        size.height * .19,
      ),
      Rect.fromLTWH(
        size.width * .51,
        size.height * .11,
        size.width * .12,
        size.height * .15,
      ),
      Rect.fromLTWH(
        size.width * .31,
        size.height * .69,
        size.width * .16,
        size.height * .18,
      ),
      Rect.fromLTWH(
        size.width * .53,
        size.height * .74,
        size.width * .14,
        size.height * .16,
      ),
      Rect.fromLTWH(
        size.width * .79,
        size.height * .64,
        size.width * .15,
        size.height * .2,
      ),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(5)),
        blocksPaint,
      );
    }

    void drawRoad(Path path, double width) {
      canvas
        ..drawPath(path, roadEdgePaint..strokeWidth = width + 3)
        ..drawPath(path, roadPaint..strokeWidth = width);
    }

    final mainRoad = Path()
      ..moveTo(point(.44, -.05).dx, point(.44, -.05).dy)
      ..cubicTo(
        point(.38, .25).dx,
        point(.38, .25).dy,
        point(.45, .72).dx,
        point(.45, .72).dy,
        point(.52, 1.05).dx,
        point(.52, 1.05).dy,
      );
    drawRoad(mainRoad, 7);

    final sideRoadOne = Path()
      ..moveTo(point(-.05, .48).dx, point(-.05, .48).dy)
      ..cubicTo(
        point(.3, .42).dx,
        point(.3, .42).dy,
        point(.7, .54).dx,
        point(.7, .54).dy,
        point(1.05, .44).dx,
        point(1.05, .44).dy,
      );
    drawRoad(sideRoadOne, 8);

    final sideRoadTwo = Path()
      ..moveTo(point(.1, -.08).dx, point(.1, -.08).dy)
      ..cubicTo(
        point(.18, .34).dx,
        point(.18, .34).dy,
        point(.28, .62).dx,
        point(.28, .62).dy,
        point(.18, 1.08).dx,
        point(.18, 1.08).dy,
      );
    drawRoad(sideRoadTwo, 4);

    for (final fraction in [.18, .34, .68, .84]) {
      final road = Path()
        ..moveTo(point(0, fraction).dx, point(0, fraction).dy)
        ..lineTo(point(1, fraction + .03).dx, point(1, fraction + .03).dy);
      drawRoad(road, 2.5);
    }

    void drawLabel(String text, double x, double y, double fontSize) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: const Color(0xFF65736B),
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width * .42);
      painter.paint(canvas, point(x, y));
    }

    drawLabel('BLIMBING', .07, .35, 9);
    drawLabel('KAMPUNG SANAN', .68, .75, 8);
    drawLabel('Jl. Sanan', .34, .9, 8);
    drawLabel('MALANG', .77, .12, 9);
  }

  @override
  bool shouldRepaint(covariant _StoreMapPainter oldDelegate) => false;
}
