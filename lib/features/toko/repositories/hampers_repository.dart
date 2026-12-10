import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';
import '../models/hampers_item.dart';
import 'product_repository.dart';

class HampersRepository {
  final http.Client _client;

  HampersRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<List<HampersItem>> getHampers() async {
    // Batasi waktu request agar aplikasi tidak menunggu tanpa batas.
    // Endpoint HTTPS diwarisi dari ProductRepository.
    final url = Uri.parse(
      '${ProductRepository.baseUrl}/api/hampers?status=Aktif',
    );

    final http.Response response;

    try {
      response = await _client.get(url).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('Waktu tunggu data Hampers habis. Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke data Hampers. Periksa jaringan.',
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
      throw const ApiException('Data Hampers tidak dapat dibaca.');
    }

    // Validasi bentuk JSON dan tanda sukses dari backend.
    if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
      throw const ApiException('Data Hampers tidak dapat dimuat.');
    }

    final data = decoded['data'];

    // Pastikan data hampers berbentuk daftar.
    if (data is! List) {
      throw const ApiException('Data Hampers tidak valid.');
    }

    return data.whereType<Map<String, dynamic>>().map((json) {
      final image = json['image']?.toString() ?? '';
      final rawItems = json['items'];
      final items = rawItems is List ? rawItems : [];

      final storeNames = items
          .whereType<Map<String, dynamic>>()
          .map((item) => item['store_name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toSet();

      final store = storeNames.isEmpty
          ? 'Kampung Sanan'
          : storeNames.join(', ');

      final description = json['description']?.toString() ?? '';
      final itemCount = items.length;

      final priceValue = double.tryParse('${json['price']}') ?? 0;

      return HampersItem(
        image: image.startsWith('/uploads/')
            ? '${ProductRepository.baseUrl}$image'
            : image,
        name: json['name']?.toString() ?? '',
        store: store,
        description: description.isNotEmpty
            ? description
            : 'Paket berisi $itemCount produk',
        price: _formatPrice(priceValue),
        storeNames: storeNames.toList(),
      );
    }).toList();
  }

  String _formatPrice(double value) {
    final formatted = value.round().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]}.',
    );

    return 'Rp $formatted';
  }
}
