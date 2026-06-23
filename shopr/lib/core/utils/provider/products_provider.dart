import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shopr/core/utils/models/prduct_repository.dart';
import 'package:shopr/core/utils/models/product_model.dart';
import 'package:shopr/core/utils/provider/dio_provider.dart';

final productRepositoryProvider =
    Provider<ProductRepository>((ref) {
  return ProductRepository(
    ref.read(dioProvider),
  );
});

final productsProvider =
    FutureProvider<List<Product>>((ref) async {
  return ref
      .read(productRepositoryProvider)
      .getProducts();
});