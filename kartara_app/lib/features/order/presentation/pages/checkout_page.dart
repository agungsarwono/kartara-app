import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../address/domain/entities/address.dart';
import '../../../address/presentation/bloc/address_bloc.dart';
import '../../../address/presentation/bloc/address_event.dart';
import '../../../address/presentation/bloc/address_state.dart';
import '../../domain/entities/order.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';
import '../bloc/order_state.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  Address? _selectedAddress;
  String _paymentMethod = 'transfer_bank';
  String? _paymentBank;
  final _notesCtrl = TextEditingController();
  final double _shippingCost = 15000;

  @override
  void initState() {
    super.initState();
    context.read<AddressBloc>().add(LoadAddresses());
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderPlaced) {
            // Clear cart after order placed
            context.read<CartBloc>().add(LoadCart());
            context.go('/order/${state.order.id}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Pesanan ${state.order.orderNumber} berhasil dibuat!')),
            );
          } else if (state is OrderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            if (cartState is! CartLoaded || cartState.items.isEmpty) {
              return const Center(child: Text('Keranjang kosong'));
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Address Section
                  _buildAddressSection(),
                  const SizedBox(height: 16),

                  // Items Section
                  Text('Pesanan', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ...cartState.items.map((item) => _buildItemCard(item)),
                  const SizedBox(height: 16),

                  // Payment Method
                  _buildPaymentSection(),
                  const SizedBox(height: 16),

                  // Notes
                  Text('Catatan (Opsional)', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Jangan digoreng dulu ya',
                      prefixIcon: Icon(Icons.note_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary
                  _buildSummary(cartState),
                  const SizedBox(height: 16),

                  // Place Order Button
                  BlocBuilder<OrderBloc, OrderState>(
                    builder: (context, orderState) {
                      final isLoading = orderState is OrderLoading;
                      return ElevatedButton(
                        onPressed: (isLoading || _selectedAddress == null)
                            ? null
                            : () => _placeOrder(cartState),
                        child: isLoading
                            ? const SizedBox(height: 24, width: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Buat Pesanan'),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Alamat Pengiriman', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        BlocConsumer<AddressBloc, AddressState>(
          listener: (context, state) {
            if (state is AddressesLoaded && _selectedAddress == null) {
              setState(() => _selectedAddress = state.defaultAddress);
            }
          },
          builder: (context, state) {
            if (_selectedAddress != null) {
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _selectAddress,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(_selectedAddress!.label,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                            if (_selectedAddress!.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4)),
                                child: const Text('Utama', style: TextStyle(fontSize: 10, color: AppColors.success)),
                              ),
                            ],
                          ]),
                          const SizedBox(height: 4),
                          Text(_selectedAddress!.recipientName, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(_selectedAddress!.phone, style: Theme.of(context).textTheme.bodyMedium),
                          Text(_selectedAddress!.shortAddress),
                        ],
                      )),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ]),
                  ),
                ),
              );
            }
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _selectAddress,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    const Icon(Icons.add_location_alt_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text('Pilih Alamat Pengiriman',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _selectAddress() async {
    final result = await context.push<Address>('/addresses?select=true');
    if (result != null) {
      setState(() => _selectedAddress = result);
    }
  }

  Widget _buildItemCard(CartItem item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.image, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('${item.quantity}x', style: Theme.of(context).textTheme.bodyMedium),
            ],
          )),
          Text('Rp ${(item.product.price * item.quantity).toInt()}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Metode Pembayaran', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          RadioListTile<String>(
            title: const Text('Transfer Bank'),
            value: 'transfer_bank',
            groupValue: _paymentMethod,
            activeColor: AppColors.primary,
            onChanged: (val) => setState(() { _paymentMethod = val!; _paymentBank = null; }),
          ),
          if (_paymentMethod == 'transfer_bank')
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 16, 12),
              child: Row(children: [
                _bankChip('BCA'), const SizedBox(width: 8),
                _bankChip('Mandiri'), const SizedBox(width: 8),
                _bankChip('BRI'),
              ]),
            ),
          RadioListTile<String>(
            title: const Text('E-Wallet'),
            value: 'ewallet',
            groupValue: _paymentMethod,
            activeColor: AppColors.primary,
            onChanged: (val) => setState(() { _paymentMethod = val!; _paymentBank = null; }),
          ),
        ])),
      ],
    );
  }

  Widget _bankChip(String bank) {
    final selected = _paymentBank == bank;
    return ChoiceChip(
      label: Text(bank),
      selected: selected,
      selectedColor: AppColors.primaryLight,
      onSelected: (_) => setState(() => _paymentBank = bank),
    );
  }

  Widget _buildSummary(CartLoaded cartState) {
    final subtotal = cartState.subtotal;
    final total = subtotal + _shippingCost;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _row('Subtotal', 'Rp ${subtotal.toInt()}'),
          _row('Ongkir', 'Rp ${_shippingCost.toInt()}'),
          const Divider(),
          _row('Total', 'Rp ${total.toInt()}', isBold: true),
        ]),
      ),
    );
  }

  Widget _row(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: isBold ? null : AppColors.textSecondary)),
        Text(value, style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: isBold ? AppColors.primaryDark : null, fontSize: isBold ? 18 : null)),
      ]),
    );
  }

  void _placeOrder(CartLoaded cartState) {
    if (_selectedAddress == null) return;

    final items = cartState.items.map((item) => OrderItem(
      productId: item.product.id,
      name: item.product.name,
      qty: item.quantity,
      price: item.product.price,
      weight: item.product.weightGram,
    )).toList();

    final addr = _selectedAddress!;
    final shippingAddr = ShippingAddress(
      name: addr.recipientName,
      phone: addr.phone,
      address: addr.address,
      city: addr.city,
      province: addr.province,
      postalCode: addr.postalCode,
    );

    context.read<OrderBloc>().add(PlaceOrder(
      items: items,
      subtotal: cartState.subtotal,
      shippingCost: _shippingCost,
      discount: 0,
      total: cartState.subtotal + _shippingCost,
      paymentMethod: _paymentMethod,
      paymentBank: _paymentBank,
      shippingAddress: shippingAddr,
      notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
    ));
  }
}
