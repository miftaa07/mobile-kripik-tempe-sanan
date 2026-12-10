class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  factory ApiException.forStatusCode(int statusCode) {
    // Samarkan detail backend dengan pesan error yang aman.
    switch (statusCode) {
      case 400:
        return const ApiException(
          'Permintaan tidak dapat diproses. Periksa kembali lalu coba lagi.',
        );
      case 401:
        return const ApiException(
          'Permintaan tidak dapat diautentikasi. Coba lagi nanti.',
        );
      case 403:
        return const ApiException('Akses ke layanan ini tidak diizinkan.');
      case 429:
        return const ApiException(
          'Terlalu banyak permintaan. Silakan coba beberapa saat lagi.',
        );
      default:
        if (statusCode >= 500) {
          return const ApiException(
            'Layanan sedang bermasalah. Silakan coba lagi nanti.',
          );
        }

        return const ApiException(
          'Permintaan tidak berhasil. Silakan coba lagi.',
        );
    }
  }

  @override
  String toString() => message;
}
