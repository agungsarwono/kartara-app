import 'package:flutter_bloc/flutter_bloc.dart';
import 'order_event.dart';
import 'order_state.dart';
import '../../domain/repositories/order_repository.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository repository;

  OrderBloc(this.repository) : super(OrderInitial()) {
    on<LoadOrders>((event, emit) async {
      emit(OrderLoading());
      final result = await repository.getOrders();
      result.fold(
        (failure) => emit(OrderError(failure.message)),
        (orders) => emit(OrdersLoaded(orders)),
      );
    });

    on<LoadOrderDetail>((event, emit) async {
      emit(OrderLoading());
      final result = await repository.getOrderById(event.id);
      result.fold(
        (failure) => emit(OrderError(failure.message)),
        (order) => emit(OrderDetailLoaded(order)),
      );
    });

    on<PlaceOrder>((event, emit) async {
      emit(OrderLoading());
      final result = await repository.createOrder(
        items: event.items,
        subtotal: event.subtotal,
        shippingCost: event.shippingCost,
        discount: event.discount,
        total: event.total,
        paymentMethod: event.paymentMethod,
        paymentBank: event.paymentBank,
        shippingAddress: event.shippingAddress,
        notes: event.notes,
      );
      result.fold(
        (failure) => emit(OrderError(failure.message)),
        (order) => emit(OrderPlaced(order)),
      );
    });
  }
}
