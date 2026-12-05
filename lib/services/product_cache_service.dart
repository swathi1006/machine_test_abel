
import 'package:hive_flutter/hive_flutter.dart';

class ProductCacheService {
  static const String _boxName = 'product_cache';
  static const String _productsKey = 'products_list';

  late final Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  // Save product listing
  Future<void> saveProducts(Map<String, dynamic> data) async {
    await _box.put(_productsKey, data);
  }

  // Get cached product listing
  Map<String, dynamic>? getProducts() {
    final data = _box.get(_productsKey);

    if (data == null) return null;

    return Map<String, dynamic>.from(data);
  }

  // Save individual product details
  Future<void> saveProductDetails(
      int productId,
      Map<String, dynamic> data,
      ) async {
    await _box.put('product_$productId', data);
  }

  // Get cached product details
  Map<String, dynamic>? getProductDetails(int productId) {
    final data = _box.get('product_$productId');

    if (data == null) return null;

    return Map<String, dynamic>.from(data);
  }
}
