import 'package:pocketbase/pocketbase.dart';
import '../../domain/entities/cart_item.dart';
import '../../../product/data/models/product_model.dart';

class CartItemModel extends CartItem {
  const CartItemModel({
    required super.id,
    required super.product,
    required super.quantity,
    super.note,
  });

  factory CartItemModel.fromRecord(RecordModel record) {
    // Assuming 'product' is expanded in PocketBase query (?expand=product)
    final productData = record.expand['product']?.first;
    
    return CartItemModel(
      id: record.id,
      product: productData != null 
          ? ProductModel.fromRecord(productData) 
          // Fallback if not expanded
          : ProductModel(
              id: record.getStringValue('product'),
              name: 'Unknown Product',
              slug: '',
              category: '',
              description: '',
              price: 0,
              stock: 0,
              weightGram: 0,
              images: const [],
              tags: const [],
              isActive: false,
              rating: 0,
              totalReviews: 0,
            ),
      quantity: record.getIntValue('quantity'),
      note: record.getStringValue('note'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.id,
      'quantity': quantity,
      'note': note,
    };
  }
}
