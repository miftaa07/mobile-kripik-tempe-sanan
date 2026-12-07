import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:kampung_keripik_tempe/core/di/app_dependencies.dart';
import 'package:kampung_keripik_tempe/features/home/repositories/home_repository.dart';
import 'package:kampung_keripik_tempe/features/home/views/home_screen.dart';
import 'package:kampung_keripik_tempe/features/chatbot/views/chatbot_screen.dart';
import 'package:kampung_keripik_tempe/features/lokasi/repositories/location_repository.dart';
import 'package:kampung_keripik_tempe/features/pengetahuan/repositories/knowledge_repository.dart';
import 'package:kampung_keripik_tempe/features/toko/repositories/hampers_repository.dart';
import 'package:kampung_keripik_tempe/features/toko/repositories/product_repository.dart';
import 'package:kampung_keripik_tempe/features/toko/repositories/toko_repository.dart';

void main() {
  for (final itemName in ['Produk Uji', 'Hampers Uji']) {
    testWidgets('$itemName membuka detail toko yang sesuai', (tester) async {
      final productClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 7,
                'store_id': 42,
                'name': 'Produk Uji',
                'store_name': 'Toko Uji',
                'variant': 'Original',
                'size': 'Sedang',
                'price': 10000,
                'image': '',
              },
            ],
          }),
          200,
        );
      });
      final storeClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 42,
                'name': 'Toko Uji',
                'owner': 'Pemilik Uji',
                'address': 'Jl. Sanan',
                'area': 'Sanan',
                'image': '',
                'whatsapp': '6281234567890',
                'status': 'Aktif',
                'opening_hours': '08.00 - 17.00',
              },
            ],
          }),
          200,
        );
      });
      final hampersClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'name': 'Hampers Uji',
                'description': 'Paket uji',
                'image': '',
                'price': 20000,
                'items': [
                  {'store_name': 'Toko Uji'},
                ],
              },
            ],
          }),
          200,
        );
      });

      final productRepository = ProductRepository(client: productClient);
      final tokoRepository = TokoRepository(client: storeClient);
      final hampersRepository = HampersRepository(client: hampersClient);
      final dependencies = AppDependencies(
        externalLinkLauncher: AppDependencies.instance.externalLinkLauncher,
        productRepository: productRepository,
        tokoRepository: tokoRepository,
        homeRepository: HomeRepository(
          productRepository: productRepository,
          tokoRepository: tokoRepository,
          hampersRepository: hampersRepository,
        ),
        knowledgeRepository: const KnowledgeRepository(),
        locationRepository: const LocationRepository(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HomeScreen(dependencies: dependencies)),
        ),
      );
      await tester.pumpAndSettle();

      if (itemName == 'Produk Uji') {
        await tester.tap(find.text('✦ Chat Sanan AI'));
        await tester.pumpAndSettle();
        expect(find.byType(ChatbotScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await tester.scrollUntilVisible(
        find.text(itemName),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(itemName));
      await tester.pumpAndSettle();

      expect(find.text('Detail Toko'), findsOneWidget);
      expect(find.text('Toko Uji'), findsWidgets);

      productClient.close();
      storeClient.close();
      hampersClient.close();
    });
  }
}
