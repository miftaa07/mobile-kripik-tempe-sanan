import 'package:flutter/foundation.dart';

import '../models/home_search_item.dart';
import '../models/home_store_highlight.dart';
import '../repositories/home_repository.dart';
import '../../toko/models/hampers_item.dart';
import '../../toko/models/product.dart';

class HomeViewModel extends ChangeNotifier {
  final HomeRepository _repository;

  HomeViewModel(this._repository);

  String _submittedQuery = '';

  List<Product> _featuredProducts = [];
  List<HomeStoreHighlight> _featuredStores = [];
  List<HampersItem> _featuredHampers = [];

  bool _isLoading = false;
  String? _errorMessage;

  String get submittedQuery => _submittedQuery;
  List<Product> get featuredProducts => _featuredProducts;
  List<HomeStoreHighlight> get featuredStores => _featuredStores;
  List<HampersItem> get featuredHampers => _featuredHampers;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadHomeData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getFeaturedProducts(),
        _repository.getFeaturedStores(),
        _repository.getFeaturedHampers(),
      ]);

      _featuredProducts = results[0] as List<Product>;
      _featuredStores = results[1] as List<HomeStoreHighlight>;
      _featuredHampers = results[2] as List<HampersItem>;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<HomeSearchItem> get searchResults {
    final query = _submittedQuery.trim().toLowerCase();

    if (query.isEmpty) return const [];

    return _repository
        .getSearchItems(products: _featuredProducts, stores: _featuredStores)
        .where((item) {
          return '${item.title} ${item.subtitle} '
                  '${item.category} ${item.price ?? ''} Keripik Tempe'
              .toLowerCase()
              .contains(query);
        })
        .toList();
  }

  void submitSearch(String value) {
    _submittedQuery = value.trim();
    notifyListeners();
  }

  void clearSubmittedSearch() {
    if (_submittedQuery.isEmpty) return;

    _submittedQuery = '';
    notifyListeners();
  }
}
