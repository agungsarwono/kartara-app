import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';
import '../../domain/entities/order.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;
  const OrderDetailPage({super.key, required this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(LoadOrderDetail(widget.orderId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is OrderDetailLoaded) {
            return _buildDetail(state.order);
          } else if (state is OrderError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDetail(Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(order.orderNumber,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 4),
                    Text('${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                      style: Theme.of(context).textTheme.bodyMedium),
                  ]),
                  _statusBadge(order.status),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Progress Stepper
          _buildStepper(order.status),
          const SizedBox(height: 12),

          // Products
          Text('Produk Dipesan', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...order.items.map((item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.image, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('${item.qty}x • Rp ${item.price.toInt()}',
                        style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  )),
                  Text('Rp ${(item.qty * item.price).toInt()}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          )),
          const SizedBox(height: 12),

          // Payment Summary
          Text('Ringkasan Pembayaran', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _summaryRow('Subtotal', 'Rp ${order.subtotal.toInt()}'),
                _summaryRow('Ongkir', 'Rp ${order.shippingCost.toInt()}'),
                if (order.discount > 0)
                  _summaryRow('Diskon', '- Rp ${order.discount.toInt()}'),
                const Divider(),
                _summaryRow('Total', 'Rp ${order.total.toInt()}', isBold: true),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          // Shipping Address
          Text('Alamat Pengiriman', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(order.shippingAddress.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(order.shippingAddress.phone,
                  style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(order.shippingAddress.fullAddress),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          // Courier info
          if (order.courier != null && order.courier!.isNotEmpty) ...[
            Text('Info Pengiriman', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _summaryRow('Kurir', order.courier!),
                  if (order.trackingNumber != null && order.trackingNumber!.isNotEmpty)
                    _summaryRow('No. Resi', order.trackingNumber!),
                ]),
              ),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            color: isBold ? AppColors.textPrimary : AppColors.textSecondary)),
          Text(value, style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppColors.primaryDark : AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildStepper(String status) {
    final steps = ['pending', 'diproses', 'dikirim', 'selesai'];
    final labels = ['Pesanan Masuk', 'Diproses', 'Dikirim', 'Selesai'];
    final currentIndex = steps.indexOf(status).clamp(0, steps.length - 1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: List.generate(steps.length, (i) {
            final isActive = i <= currentIndex;
            final isLast = i == steps.length - 1;
            return Expanded(
              child: Row(children: [
                Column(mainAxisSize: MainAxisSize.min, children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: isActive ? AppColors.primary : AppColors.border,
                    child: isActive
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : Text('${i + 1}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i], textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10,
                      color: isActive ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.normal)),
                ]),
                if (!isLast) Expanded(child: Container(
                  height: 2,
                  color: isActive && i < currentIndex ? AppColors.primary : AppColors.border,
                )),
              ]),
            );
          }),
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg, fg;
    switch (status) {
      case 'selesai':
        bg = AppColors.success.withValues(alpha: 0.12); fg = AppColors.success; break;
      case 'dikirim': case 'diproses': case 'dikemas':
        bg = AppColors.warning.withValues(alpha: 0.12); fg = AppColors.warning; break;
      case 'dibatalkan':
        bg = AppColors.error.withValues(alpha: 0.12); fg = AppColors.error; break;
      default:
        bg = AppColors.border; fg = AppColors.textSecondary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(status.toUpperCase(),
        style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 11)),
    );
  }
}
