import 'package:equatable/equatable.dart';
import '../../../../features/product/domain/entities/product.dart';

class CartItem extends Equatable {
  final String id;
  final Product product;
  final int quantity;
  final String? note;

  const CartItem({
    required this.id,
    required this.product,
    required this.quantity,
    this.note,
  });

  @override
  List<Object?> get props => [id, product, quantity, note];
}
