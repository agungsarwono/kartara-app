import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/address_bloc.dart';
import '../bloc/address_event.dart';
import '../bloc/address_state.dart';
import '../../domain/entities/address.dart';

class AddressListPage extends StatefulWidget {
  final bool isSelecting; // true when selecting address for checkout
  const AddressListPage({super.key, this.isSelecting = false});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  @override
  void initState() {
    super.initState();
    context.read<AddressBloc>().add(LoadAddresses());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSelecting ? 'Pilih Alamat' : 'Alamat Saya'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/address/add'),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<AddressBloc, AddressState>(
        builder: (context, state) {
          if (state is AddressLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is AddressesLoaded) {
            if (state.addresses.isEmpty) {
              return _buildEmpty();
            }
            return _buildList(state.addresses);
          } else if (state is AddressError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off_outlined, size: 80, color: AppColors.border),
          const SizedBox(height: 16),
          Text('Belum ada alamat tersimpan', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Tambahkan alamat pengiriman', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/address/add'),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Alamat'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Address> addresses) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: addresses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final addr = addresses[index];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.isSelecting ? () => Navigator.pop(context, addr) : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(addr.label, style: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                      ),
                      if (addr.isDefault) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Utama', style: TextStyle(
                            color: AppColors.success, fontWeight: FontWeight.w600, fontSize: 12)),
                        ),
                      ],
                      const Spacer(),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'default') {
                            context.read<AddressBloc>().add(SetDefaultAddress(addr.id));
                          } else if (value == 'edit') {
                            context.push('/address/edit', extra: addr);
                          } else if (value == 'delete') {
                            _confirmDelete(addr.id);
                          }
                        },
                        itemBuilder: (context) => [
                          if (!addr.isDefault)
                            const PopupMenuItem(value: 'default', child: Text('Jadikan Utama')),
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(addr.recipientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(addr.phone, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(addr.shortAddress, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Alamat'),
        content: const Text('Yakin ingin menghapus alamat ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AddressBloc>().add(DeleteAddress(id));
            },
            child: const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
