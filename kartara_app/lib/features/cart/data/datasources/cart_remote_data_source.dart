import 'package:pocketbase/pocketbase.dart';
import '../models/cart_item_model.dart';

abstract class CartRemoteDataSource {
  Future<List<CartItemModel>> getCartItems(String userId);
  Future<void> addToCart(String userId, String productId, int quantity, {String? note});
  Future<void> updateQuantity(String cartItemId, int quantity);
  Future<void> removeFromCart(String cartItemId);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final PocketBase pb;

  CartRemoteDataSourceImpl(this.pb);

  @override
  Future<List<CartItemModel>> getCartItems(String userId) async {
    final result = await pb.collection('cart_items').getFullList(
      filter: 'user = "$userId"',
      expand: 'product',
    );
    return result.map((e) => CartItemModel.fromRecord(e)).toList();
  }

  @override
  Future<void> addToCart(String userId, String productId, int quantity, {String? note}) async {
    // Check if item already exists
    final existing = await pb.collection('cart_items').getList(
      filter: 'user = "$userId" && product = "$productId"',
    );

    if (existing.items.isNotEmpty) {
      // Update quantity
      final item = existing.items.first;
      final currentQty = item.getIntValue('quantity');
      await pb.collection('cart_items').update(item.id, body: {
        'quantity': currentQty + quantity,
        if (note != null) 'note': note,
      });
    } else {
      // Create new
      await pb.collection('cart_items').create(body: {
        'user': userId,
        'product': productId,
        'quantity': quantity,
        'note': note ?? '',
      });
    }
  }

  @override
  Future<void> updateQuantity(String cartItemId, int quantity) async {
    await pb.collection('cart_items').update(cartItemId, body: {
      'quantity': quantity,
    });
  }

  @override
  Future<void> removeFromCart(String cartItemId) async {
    await pb.collection('cart_items').delete(cartItemId);
  }
}
