import 'package:pocketbase/pocketbase.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final PocketBase pb;

  ProductRemoteDataSourceImpl(this.pb);

  @override
  Future<List<ProductModel>> getProducts() async {
    final result = await pb.collection('products').getFullList(
      filter: 'is_active = true',
    );
    return result.map((e) => ProductModel.fromRecord(e)).toList();
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    final result = await pb.collection('products').getOne(id);
    return ProductModel.fromRecord(result);
  }
}
