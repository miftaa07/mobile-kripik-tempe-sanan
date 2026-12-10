import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';
import '../models/product.dart';

class ProductRepository {
  // Gunakan HTTPS untuk melindungi komunikasi dengan backend.
  static const String baseUrl =
      'https://pbl-kampung-sanan-tempe-be-production.up.railway.app';

  final http.Client _client;

  ProductRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Product>> getProducts() async {
    // Batasi waktu request agar aplikasi tidak menunggu tanpa batas.
    final url = Uri.parse('$baseUrl/api/products');

    final http.Response response;
    try {
      response = await _client.get(url).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException(
        'Waktu tunggu katalog habis. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke katalog. Periksa jaringan lalu coba lagi.',
      );
    }

    // Terima hanya status sukses dan ubah error menjadi pesan aman.
    if (response.statusCode != 200) {
      throw ApiException.forStatusCode(response.statusCode);
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('Data katalog tidak dapat dibaca.');
    }

    // Validasi bentuk JSON dan tanda sukses dari backend.
    if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
      throw const ApiException('Data katalog tidak dapat dimuat.');
    }

    final data = decoded['data'];
    // Pastikan data produk berbentuk daftar.
    if (data is! List) {
      throw const ApiException('Data katalog tidak valid.');
    }

    final products = <Product>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException('Data katalog tidak valid.');
      }

      final json = Map<String, dynamic>.from(item);
      final image = json['image']?.toString() ?? '';
      if (image.startsWith('/uploads/')) {
        json['image'] = '$baseUrl$image';
      }
      products.add(Product.fromJson(json));
    }

    return products;
  }
}
