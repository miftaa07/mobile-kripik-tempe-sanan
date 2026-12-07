import '../models/home_search_item.dart';
import '../models/home_store_highlight.dart';
import '../../toko/models/hampers_item.dart';
import '../../toko/models/product.dart';
import '../../toko/repositories/hampers_repository.dart';
import '../../toko/repositories/product_repository.dart';
import '../../toko/repositories/toko_repository.dart';

class HomeRepository {
  final ProductRepository productRepository;
  final TokoRepository tokoRepository;
  final HampersRepository hampersRepository;

  const HomeRepository({
    required this.productRepository,
    required this.tokoRepository,
    required this.hampersRepository,
  });

  Future<List<Product>> getFeaturedProducts() async {
    final products = await productRepository.getProducts();
    return products.take(10).toList();
  }

  Future<List<HomeStoreHighlight>> getFeaturedStores() async {
    final tokos = await tokoRepository.getTokos();

    return tokos.map((toko) {
      return HomeStoreHighlight(
        id: toko.id,
        name: toko.nama,
        image: toko.gambar,
        address: toko.alamat,
        openingHours: toko.jamBuka,
        whatsapp: toko.whatsapp ?? '',
        description: toko.deskripsi ?? 'Toko keripik tempe Kampung Sanan',
        detailDescription:
            toko.deskripsi ?? 'Toko keripik tempe khas Kampung Sanan.',
      );
    }).toList();
  }

  Future<List<HampersItem>> getFeaturedHampers() {
    return hampersRepository.getHampers();
  }

  List<HomeSearchItem> getSearchItems({
    List<Product> products = const [],
    List<HomeStoreHighlight> stores = const [],
  }) {
    return [
      ...products.map(
        (product) => HomeSearchItem(
          title: product.name,
          subtitle: product.store,
          category: product.variant,
          price: product.price,
          image: product.image,
        ),
      ),
      ...stores.map(
        (store) => HomeSearchItem(
          title: store.name,
          subtitle: store.address,
          category: 'Toko',
          image: store.image,
        ),
      ),
    ];
  }
}
