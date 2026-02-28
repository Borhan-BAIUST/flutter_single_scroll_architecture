import '../../../../core/api_client.dart';
import '../models/product_model.dart';

class ProductRepository {
  final _client = ApiClient();

  Future<List<Product>> fetchProducts() async {
    final response = await _client.dio.get('/products');
    return (response.data as List)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
