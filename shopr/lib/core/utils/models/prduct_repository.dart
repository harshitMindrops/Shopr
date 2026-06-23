import 'package:dio/dio.dart';
import 'package:shopr/core/utils/models/product_model.dart';

class ProductRepository {
  final Dio dio;

  ProductRepository(this.dio);

  Future<List<Product>> getProducts() async {
    final response = await dio.get('/products');

    final List data = response.data['products'];

    return data
        .map((item) => Product.fromJson(item))
        .toList();
  }
}