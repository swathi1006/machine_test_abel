import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:machine_test_abel/provider/product_provider.dart';
import 'package:machine_test_abel/screens/product_list_screen.dart';
import 'package:machine_test_abel/services/api_services.dart';
import 'package:machine_test_abel/services/product_cache_service.dart';
import 'package:machine_test_abel/services/product_service.dart';

class _FakeProductService extends ProductService {
  _FakeProductService() : super(ApiService());

  @override
  Future<Map<String, dynamic>> fetchProducts() async => {
    'products': [
      {
        'id': 1,
        'title': 'Test Product',
        'description': 'A product for the widget test.',
        'category': 'beauty',
        'price': 19.99,
        'discountPercentage': 5,
        'rating': 4.5,
        'stock': 10,
        'brand': 'Test Brand',
        'images': <String>[],
        'thumbnail': '',
      },
    ],
    'total': 1,
    'skip': 0,
    'limit': 1,
  };

  @override
  Future<Map<String, dynamic>> fetchProductDetails(int productId) async => {
    'id': productId,
    'title': 'Test Product',
    'description': 'A product for the widget test.',
    'category': 'beauty',
    'price': 19.99,
    'discountPercentage': 5,
    'rating': 4.5,
    'stock': 10,
    'brand': 'Test Brand',
    'images': <String>[],
    'thumbnail': '',
  };
}

class _FakeProductCache extends ProductCacheService {
  @override
  Future<void> saveProducts(Map<String, dynamic> data) async {}

  @override
  Future<void> saveProductDetails(
    int productId,
    Map<String, dynamic> data,
  ) async {}
}

void main() {
  testWidgets('shows products and opens product details', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = ProductProvider(
      _FakeProductService(),
      _FakeProductCache(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<ProductProvider>.value(
        value: provider,
        child: const MaterialApp(home: ProductListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Product Explorer'), findsOneWidget);
    expect(find.text('Test Product'), findsOneWidget);
    expect(find.text('BEAUTY'), findsOneWidget);
    expect(find.text('\$19.99'), findsOneWidget);

    await tester.ensureVisible(find.text('Test Product'));
    await tester.tap(find.text('Test Product'));
    await tester.pumpAndSettle();

    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('Brand: Test Brand'), findsOneWidget);
    expect(find.text('A product for the widget test.'), findsOneWidget);
  });
}
