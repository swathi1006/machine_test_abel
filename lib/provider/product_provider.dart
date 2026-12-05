import 'package:flutter/material.dart';
import '../model/product_listing_model.dart';
import '../model/product_details_model.dart';
import '../services/product_service.dart';
import '../services/product_cache_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;
  final ProductCacheService _cacheService;

  ProductProvider(
      this._productService,
      this._cacheService,
      );

  // Product listing
  List<Product> products = [];

  bool isLoading = false;
  String? errorMessage;
  bool isProductsFromCache = false;

  // Product details
  ProductDetailsModel? selectedProduct;

  bool isDetailsLoading = false;
  String? detailsErrorMessage;
  bool isDetailsFromCache = false;

  // Fetch product listing
  Future<void> fetchProducts() async {
    isLoading = true;
    errorMessage = null;
    isProductsFromCache = false;
    notifyListeners();

    try {
      // 1. Fetch data from API
      final response = await _productService.fetchProducts();

      // 2. Parse API response
      final productsListModel =
      ProductsListModel.fromJson(response);

      products = productsListModel.products ?? [];

      // 3. Save API response in Hive
      await _cacheService.saveProducts(response);
    } catch (e) {
      debugPrint('Fetch products error: $e');

      try {
        // 4. Load cached data if API fails
        final cachedData = _cacheService.getProducts();

        if (cachedData != null) {
          final cachedProducts =
          ProductsListModel.fromJson(cachedData);

          products = cachedProducts.products ?? [];
          isProductsFromCache = true;
        } else {
          errorMessage =
          'Unable to load products. Please check your internet connection.';
        }
      } catch (cacheError) {
        debugPrint('Product cache error: $cacheError');

        errorMessage =
        'Unable to load products. Please try again.';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Fetch product details
  Future<void> fetchProductDetails(int productId) async {
    isDetailsLoading = true;
    detailsErrorMessage = null;
    isDetailsFromCache = false;
    selectedProduct = null;
    notifyListeners();

    try {
      // 1. Fetch details from API
      final response =
      await _productService.fetchProductDetails(productId);

      // 2. Parse API response
      selectedProduct =
          ProductDetailsModel.fromJson(response);

      // 3. Save details in Hive
      await _cacheService.saveProductDetails(
        productId,
        response,
      );
    } catch (e) {
      debugPrint('Fetch product details error: $e');

      try {
        // 4. Load cached details if API fails
        final cachedData =
        _cacheService.getProductDetails(productId);

        if (cachedData != null) {
          selectedProduct =
              ProductDetailsModel.fromJson(cachedData);

          isDetailsFromCache = true;
        } else {
          detailsErrorMessage =
          'Unable to load product details. Please check your internet connection.';
        }
      } catch (cacheError) {
        debugPrint('Product details cache error: $cacheError');

        detailsErrorMessage =
        'Unable to load product details. Please try again.';
      }
    } finally {
      isDetailsLoading = false;
      notifyListeners();
    }
  }
}
