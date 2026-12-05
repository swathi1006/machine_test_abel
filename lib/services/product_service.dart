import 'package:dio/dio.dart';
import 'api_services.dart';


class ProductService {
  final ApiService _apiService;

  ProductService(this._apiService);

  /// Fetch all products
  Future<Map<String, dynamic>> fetchProducts() async {
    try {
      final response = await _apiService.get(
        path: '/products',
      );

      return response.data as Map<String, dynamic>;
    } on DioException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  /// Fetch product details by ID
  Future<Map<String, dynamic>> fetchProductDetails(
      int productId,
      ) async {
    try {
      final response = await _apiService.get(
        path: '/products/$productId',
      );

      return response.data as Map<String, dynamic>;
    } on DioException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to fetch product details: $e');
    }
  }
}
