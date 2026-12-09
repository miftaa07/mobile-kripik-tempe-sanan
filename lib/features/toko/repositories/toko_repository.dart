import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';
import '../models/toko.dart';

class TokoRepository {
  static const String baseUrl =
      'https://pbl-kampung-sanan-tempe-be-production.up.railway.app';

  final http.Client _client;

  TokoRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Toko>> getTokos() async {
    final url = Uri.parse('$baseUrl/api/stores');

    final http.Response response;
    try {
      response = await _client.get(url).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('Waktu tunggu daftar toko habis. Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke daftar toko. Periksa jaringan lalu coba lagi.',
      );
    }

    if (response.statusCode != 200) {
      throw ApiException.forStatusCode(response.statusCode);
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('Data toko tidak dapat dibaca.');
    }

    if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
      throw const ApiException('Data toko tidak dapat dimuat.');
    }

    final data = decoded['data'];
    if (data is! List) {
      throw const ApiException('Data toko tidak valid.');
    }

    final tokos = <Toko>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException('Data toko tidak valid.');
      }

      final toko = Toko.fromJson(item);
      if (toko.status.toLowerCase() == 'aktif') {
        tokos.add(toko);
      }
    }

    return tokos;
  }
}
