import 'package:flutter/foundation.dart';

import '../../../core/utils/external_link_launcher.dart';
import '../models/hampers_item.dart';
import '../models/product.dart';
import '../repositories/hampers_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/toko_repository.dart';

class TokoDetailViewModel extends ChangeNotifier {
  final int? storeId;
  final String storeName;
  final String address;
  final String phoneNumber;

  final ProductRepository productRepository;
  final TokoRepository tokoRepository;
  final HampersRepository? hampersRepository;
  final ExternalLinkLauncher linkLauncher;

  TokoDetailViewModel({
    this.storeId,
    required this.storeName,
    required this.address,
    required this.phoneNumber,
    required this.productRepository,
    required this.tokoRepository,
    this.hampersRepository,
    required this.linkLauncher,
  });

  String _activeCategory = 'Semua';
  List<Product> _allProducts = [];
  List<HampersItem> _allHampers = [];
  bool _isLoading = false;
  bool _disposed = false;
  String? _errorMessage;

  String get activeCategory => _activeCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<String> get categories {
    return [
      'Semua',
      ...{for (final product in _allProducts) product.variant},
    ];
  }

  List<Product> get products {
    final available = _allProducts.where(
      (product) => !product.name.toLowerCase().contains('paket'),
    );

    if (_activeCategory == 'Semua') {
      return available.toList();
    }

    return available
        .where((product) => product.variant == _activeCategory)
        .toList();
  }

  List<HampersItem> get hampers {
    final normalizedStoreName = _normalizeName(storeName);
    if (normalizedStoreName.isEmpty) return const [];

    return _allHampers.where((hampers) {
      final candidateNames = [
        if (hampers.storeNames.isNotEmpty) ...hampers.storeNames,
        hampers.store,
      ];

      return candidateNames.any((candidate) {
        final normalizedCandidate = _normalizeName(candidate);
        if (normalizedCandidate.isEmpty) return false;

        return normalizedCandidate == normalizedStoreName ||
            normalizedCandidate.contains(normalizedStoreName) ||
            normalizedStoreName.contains(normalizedCandidate);
      });
    }).toList();
  }

  String _normalizeName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '')
        .trim();
  }

  Future<void> loadProducts() async {
    if (_disposed) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await productRepository.getProducts();

      if (_disposed) return;

      _allProducts = result.where((product) {
        if (storeId != null && storeId! > 0) {
          return product.storeId == storeId;
        }

        return product.store.trim().toLowerCase() ==
            storeName.trim().toLowerCase();
      }).toList();
    } catch (e) {
      if (_disposed) return;
      _errorMessage = e.toString();
    }

    if (hampersRepository != null) {
      try {
        _allHampers = await hampersRepository!.getHampers();
      } catch (_) {
        if (_disposed) return;
        _allHampers = [];
      }
    }

    if (!_disposed) {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String category) {
    if (!categories.contains(category) || _activeCategory == category) {
      return;
    }

    _activeCategory = category;
    notifyListeners();
  }

  Future<bool> contactStore() {
    final number = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.isEmpty) return Future.value(false);

    final message = Uri.encodeComponent(
      'Halo, saya tertarik untuk membeli produk dari toko $storeName. ',
    );

    return linkLauncher.open(Uri.parse('https://wa.me/$number?text=$message'));
  }

  Future<bool> openMap() {
    final query = Uri.encodeComponent(address);

    return linkLauncher.open(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$query'),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
