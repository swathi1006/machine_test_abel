
import 'package:flutter_test/flutter_test.dart';
import 'package:machine_test_abel/provider/product_provider.dart';
import 'package:machine_test_abel/services/api_services.dart';
import 'package:machine_test_abel/services/product_cache_service.dart';
import 'package:machine_test_abel/services/product_service.dart';

const Map<String, dynamic> sampleProducts = {
  'products': [
    {
      'id': 1,
      'title': 'Test product',
      'category': 'beauty',
      'price': 10.0,
      'rating': 4.5,
    }
  ],
  'total': 1,
  'skip': 0,
  'limit': 1,
};

const Map<String, dynamic> emptyProducts = {
  'products': [],
  'total': 0,
  'skip': 0,
  'limit': 0,
};

const Map<String, dynamic> sampleDetails = {
  'id': 1,
  'title': 'Test product',
  'description': 'Test product description',
  'category': 'beauty',
  'price': 10.0,
  'rating': 4.5,
  'thumbnail': 'https://example.com/image.jpg',
  'images': ['https://example.com/image.jpg'],
};

// Fake Product Service
class FakeProductService extends ProductService {
  FakeProductService({
    this.productsResponse,
    this.detailsResponse,
    this.shouldFailProducts = false,
    this.shouldFailDetails = false,
  }) : super(ApiService());

  final Map<String, dynamic>? productsResponse;
  final Map<String, dynamic>? detailsResponse;
  final bool shouldFailProducts;
  final bool shouldFailDetails;

  int? requestedProductId;

  @override
  Future<Map<String, dynamic>> fetchProducts() async {
    if (shouldFailProducts) {
      throw Exception('Products API failed');
    }

    return productsResponse ?? sampleProducts;
  }

  @override
  Future<Map<String, dynamic>> fetchProductDetails(int productId) async {
    requestedProductId = productId;

    if (shouldFailDetails) {
      throw Exception('Product details API failed');
    }

    return detailsResponse ?? sampleDetails;
  }
}

// Fake Product Cache
class FakeProductCache extends ProductCacheService {
  FakeProductCache({
    this.cachedProducts,
    this.cachedDetails,
  });

  final Map<String, dynamic>? cachedProducts;
  final Map<String, dynamic>? cachedDetails;

  int? requestedDetailsId;

  @override
  Future<void> saveProducts(Map<String, dynamic> data) async {}

  @override
  Map<String, dynamic>? getProducts() => cachedProducts;

  @override
  Future<void> saveProductDetails(
      int productId,
      Map<String, dynamic> data,
      ) async {}

  @override
  Map<String, dynamic>? getProductDetails(int productId) {
    requestedDetailsId = productId;
    return cachedDetails;
  }
}

void main() {
  group('Product Listing Tests', () {
    test('Loads products successfully from API', () async {
      final provider = ProductProvider(
        FakeProductService(),
        FakeProductCache(),
      );

      await provider.fetchProducts();

      expect(provider.products, hasLength(1));
      expect(provider.products.first.title, 'Test product');
      expect(provider.errorMessage, isNull);
      expect(provider.isProductsFromCache, false);
    });

    test('Loads products from cache when API fails', () async {
      final provider = ProductProvider(
        FakeProductService(shouldFailProducts: true),
        FakeProductCache(cachedProducts: sampleProducts),
      );

      await provider.fetchProducts();

      expect(provider.products, hasLength(1));
      expect(provider.products.first.title, 'Test product');
      expect(provider.isProductsFromCache, true);
      expect(provider.errorMessage, isNull);
    });

    test('Shows error when API and cache both fail', () async {
      final provider = ProductProvider(
        FakeProductService(shouldFailProducts: true),
        FakeProductCache(),
      );

      await provider.fetchProducts();

      expect(provider.products, isEmpty);
      expect(provider.errorMessage, isNotNull);
      expect(provider.isProductsFromCache, false);
    });

    test('Handles empty product response from API', () async {
      final provider = ProductProvider(
        FakeProductService(productsResponse: emptyProducts),
        FakeProductCache(),
      );

      await provider.fetchProducts();

      expect(provider.products, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.isProductsFromCache, false);
    });

    test('Handles empty cached product response', () async {
      final provider = ProductProvider(
        FakeProductService(shouldFailProducts: true),
        FakeProductCache(cachedProducts: emptyProducts),
      );

      await provider.fetchProducts();

      expect(provider.products, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.isProductsFromCache, true);
    });
  });

  group('Product Details Tests', () {
    test('Loads product details successfully from API', () async {
      final service = FakeProductService();

      final provider = ProductProvider(
        service,
        FakeProductCache(),
      );

      await provider.fetchProductDetails(1);

      expect(provider.selectedProduct, isNotNull);
      expect(provider.selectedProduct!.title, 'Test product');
      expect(provider.detailsErrorMessage, isNull);
      expect(provider.isDetailsFromCache, false);
      expect(service.requestedProductId, 1);
    });

    test('Loads product details from cache when API fails', () async {
      final cache = FakeProductCache(cachedDetails: sampleDetails);

      final provider = ProductProvider(
        FakeProductService(shouldFailDetails: true),
        cache,
      );

      await provider.fetchProductDetails(1);

      expect(provider.selectedProduct, isNotNull);
      expect(provider.selectedProduct!.title, 'Test product');
      expect(provider.isDetailsFromCache, true);
      expect(provider.detailsErrorMessage, isNull);
      expect(cache.requestedDetailsId, 1);
    });

    test('Shows error when details API and cache both fail', () async {
      final provider = ProductProvider(
        FakeProductService(shouldFailDetails: true),
        FakeProductCache(),
      );

      await provider.fetchProductDetails(1);

      expect(provider.selectedProduct, isNull);
      expect(provider.detailsErrorMessage, isNotNull);
      expect(provider.isDetailsFromCache, false);
    });
  });
}


