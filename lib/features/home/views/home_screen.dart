import 'package:flutter/material.dart';

import '../../../core/di/app_dependencies.dart';
import '../../../core/theme/app_theme.dart';
import '../../bantu_memilih/views/bantu_memilih_screen.dart';
import '../../toko/models/hampers_item.dart';
import '../../toko/views/toko_detail_screen.dart';
import '../../toko/views/toko_screen.dart';
import '../../toko/widgets/hampers_card.dart';
import '../../toko/widgets/product_card.dart';
import '../../toko/widgets/toko_card.dart';
import '../models/home_store_highlight.dart';
import '../viewmodels/home_view_model.dart';
import '../../chatbot/views/chatbot_screen.dart';
import '../../pengetahuan/views/pengetahuan_screen.dart';

class HomeScreen extends StatefulWidget {
  final HomeViewModel? viewModel;
  final AppDependencies? dependencies;

  const HomeScreen({super.key, this.viewModel, this.dependencies});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final HomeViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ??
        HomeViewModel(
          (widget.dependencies ?? AppDependencies.instance).homeRepository,
        );
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.loadHomeData();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  void _submitSearch([String? value]) {
    _viewModel.submitSearch(value ?? _searchController.text);
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    if (_ownsViewModel) _viewModel.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(21, 12, 21, 0),
                sliver: SliverToBoxAdapter(child: _buildHeader()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(21, 12, 21, 0),
                sliver: SliverToBoxAdapter(child: _buildSearch()),
              ),
              if (_viewModel.submittedQuery.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(21, 22, 21, 24),
                  sliver: SliverToBoxAdapter(child: _buildSearchResults()),
                ),
              ] else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(21, 22, 21, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildAssistantCard(context),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(21, 16, 0, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildSectionHeader('Produk Terbaru'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 214,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(21, 12, 21, 0),
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (
                          var index = 0;
                          index < _viewModel.featuredProducts.length;
                          index++
                        ) ...[
                          if (index > 0) const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              final product =
                                  _viewModel.featuredProducts[index];
                              _openStoreByName(
                                product.store,
                                storeId: product.storeId,
                              );
                            },
                            child: ProductCard(
                              image: _viewModel.featuredProducts[index].image,
                              name: _viewModel.featuredProducts[index].name,
                              store: _viewModel.featuredProducts[index].store,
                              variant:
                                  _viewModel.featuredProducts[index].variant,
                              price: _viewModel.featuredProducts[index].price,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(21, 12, 0, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildSectionHeader('Paket Hampers'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 270,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(21, 12, 21, 0),
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (
                          var index = 0;
                          index < _viewModel.featuredHampers.length;
                          index++
                        ) ...[
                          if (index > 0) const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => _openHampersStore(
                              _viewModel.featuredHampers[index],
                            ),
                            child: HampersCard(
                              image: _viewModel.featuredHampers[index].image,
                              name: _viewModel.featuredHampers[index].name,
                              store: _viewModel.featuredHampers[index].store,
                              description:
                                  _viewModel.featuredHampers[index].description,
                              price: _viewModel.featuredHampers[index].price,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(21, 11, 0, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildSectionHeader(
                      'Temukan Toko di Sanan',
                      onSeeAll: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TokoScreen(
                              dependencies: widget.dependencies,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 263,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(21, 12, 21, 0),
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (
                          var index = 0;
                          index < _viewModel.featuredStores.length;
                          index++
                        ) ...[
                          if (index > 0) const SizedBox(width: 12),
                          _buildFeaturedStoreCard(
                            _viewModel.featuredStores[index],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(21, 18, 21, 20),
                  sliver: SliverToBoxAdapter(child: _buildKnowledgeCard()),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 20,
          bottom: 20,
          child: Material(
            color: const Color(0xFFF7E5DA),
            elevation: 4,
            borderRadius: BorderRadius.circular(26),
            shadowColor: const Color(0x332D241F),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ChatbotScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(26),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 11,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 19,
                      color: Color(0xFFB96B48),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Sanan AI',
                      style: TextStyle(
                        color: Color(0xFFB96B48),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedStoreCard(HomeStoreHighlight store) {
    return TokoCard(
      image: store.image,
      name: store.name,
      address: store.address,
      description: store.description,
      onTap: () => _openStoreDetail(store),
    );
  }

  HomeStoreHighlight? _findStore({String? name, int? id}) {
    final stores = _viewModel.featuredStores;

    if (id != null && id > 0) {
      for (final store in stores) {
        if (store.id == id) return store;
      }
    }

    final normalizedName = name?.trim().toLowerCase();
    if (normalizedName == null || normalizedName.isEmpty) return null;

    for (final store in stores) {
      if (store.name.trim().toLowerCase() == normalizedName) return store;
    }

    return null;
  }

  void _openStoreByName(String name, {int? storeId}) {
    final store = _findStore(name: name, id: storeId);
    if (store == null) {
      _showStoreNotFoundMessage();
      return;
    }

    _openStoreDetail(store);
  }

  void _openHampersStore(HampersItem hampers) {
    for (final name in hampers.storeNames) {
      final store = _findStore(name: name);
      if (store != null) {
        _openStoreDetail(store);
        return;
      }
    }

    _showStoreNotFoundMessage();
  }

  void _showStoreNotFoundMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Toko terkait belum tersedia.')),
    );
  }

  void _openStoreDetail(HomeStoreHighlight store) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TokoDetailScreen(
          storeId: store.id,
          nama: store.name,
          gambar: store.image,
          alamat: store.address,
          jamBuka: store.openingHours,
          deskripsi: store.detailDescription,
          nomorWhatsApp: store.whatsapp,
          dependencies: widget.dependencies,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 49,
      child: Row(
        children: [
          const Icon(Icons.eco_outlined, size: 24, color: AppTheme.primary),
          const SizedBox(width: 9),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Kampung Keripik Tempe',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF67432F),
                  ),
                ),
                Text(
                  'Sanan',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 27,
                    height: 0.95,
                    fontStyle: FontStyle.italic,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 43,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5DDD6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        textAlignVertical: TextAlignVertical.center,
        textInputAction: TextInputAction.search,
        onSubmitted: _submitSearch,
        onChanged: (value) {
          _viewModel.submitSearch(value);
        },
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          prefixIcon: IconButton(
            onPressed: _submitSearch,
            icon: const Icon(Icons.search, size: 20, color: Color(0xFF897E77)),
            tooltip: 'Cari',
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 43,
            minHeight: 43,
          ),
          hintText: 'Cari toko, produk, atau informasi...',
          hintStyle: const TextStyle(fontSize: 11.5, color: Color(0xFFB2AAA5)),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final results = _viewModel.searchResults;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardAspectRatio = screenWidth < 360
        ? 0.48
        : screenWidth < 400
        ? 0.55
        : 0.63;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          results.isEmpty
              ? 'Tidak ada hasil untuk "${_viewModel.submittedQuery}"'
              : 'Hasil pencarian (${results.length})',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D2723),
          ),
        ),
        if (results.isNotEmpty) ...[
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 13,
              mainAxisSpacing: 13,
              childAspectRatio: cardAspectRatio,
            ),
            itemBuilder: (context, index) {
              final item = results[index];
              return LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTap: () => _openStoreByName(
                      item.category == 'Toko' ? item.title : item.subtitle,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: constraints.maxWidth * 0.8,
                            child: Image(
                              image:
                                  item.image.startsWith('http://') ||
                                      item.image.startsWith('https://')
                                  ? NetworkImage(item.image)
                                  : AssetImage(item.image) as ImageProvider,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: const Color(0xFFF3EFEB),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.image_outlined,
                                    size: 32,
                                    color: Color(0xFFB8AEA6),
                                  ),
                                );
                              },
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                10,
                                12,
                                11,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF211D1A),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    item.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF9B9DA7),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF4ED),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Text(
                                      item.category,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF87421F),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (item.price case final price?)
                                    Text(
                                      price,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF4B2D1E),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildAssistantCard(BuildContext context) {
    return Container(
      height: 187,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF8E6D3),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 30,
            right: -53,
            child: Image.asset(
              'assets/images/robot.png',
              width: 250,
              height: 167,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(27, 13, 112, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE7D6C6)),
                  ),
                  child: const Text(
                    '✦  Asisten Cerdas Sanan',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Bingung pilih toko?',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF432A1D),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Temukan toko atau produk keripik\n'
                  'tempe yang sesuai dengan\n'
                  'kebutuhanmu.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: Color(0xFF76665D),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 33,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => BantuMemilihScreen(
                            dependencies: widget.dependencies,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '✦ Bantu Saya Memilih',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.only(right: 21),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D2723),
              ),
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Lihat Semua ›',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKnowledgeCard() {
    return Container(
      height: 153,
      decoration: BoxDecoration(
        color: const Color(0xFFF4E3CF),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(17, 15, 10, 12),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kenali Kampung Sanan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3C3028),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Kenal lebih dekat dengan Kampung Sanan, '
                    'kawasan yang dikenal sebagai sentra industri '
                    'keripik tempe di Malang.',
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      height: 1.4,
                      color: Color(0xFF71655D),
                    ),
                  ),
                  Spacer(),
                  _MoreButton(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PengetahuanScreen(
                            dependencies: widget.dependencies,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/kampung_sanan.jpg',
                  height: 110,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MoreButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: const Text(
            'Selengkapnya ›',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
