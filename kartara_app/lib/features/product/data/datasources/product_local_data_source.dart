import 'dart:convert';
import 'package:hive/hive.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  static const boxName = 'products_cache';

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    final box = await Hive.openBox(boxName);
    final jsonList = products.map((e) => jsonEncode(e.toJson())).toList();
    await box.put('cached_products', jsonList);
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    final box = await Hive.openBox(boxName);
    final jsonList = box.get('cached_products') as List?;
    if (jsonList != null && jsonList.isNotEmpty) {
      return jsonList.map((e) => ProductModel.fromJson(jsonDecode(e))).toList();
    }
    return [];
  }
}
