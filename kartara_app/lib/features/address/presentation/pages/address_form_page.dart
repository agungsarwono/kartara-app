import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/address_bloc.dart';
import '../bloc/address_event.dart';
import '../../data/models/address_model.dart';
import '../../domain/entities/address.dart';

class AddressFormPage extends StatefulWidget {
  final Address? address; // null = create, non-null = edit
  const AddressFormPage({super.key, this.address});

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _provinceCtrl;
  late final TextEditingController _postalCtrl;
  bool _isDefault = false;

  bool get isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    _labelCtrl = TextEditingController(text: widget.address?.label ?? '');
    _nameCtrl = TextEditingController(text: widget.address?.recipientName ?? '');
    _phoneCtrl = TextEditingController(text: widget.address?.phone ?? '');
    _addressCtrl = TextEditingController(text: widget.address?.address ?? '');
    _cityCtrl = TextEditingController(text: widget.address?.city ?? '');
    _provinceCtrl = TextEditingController(text: widget.address?.province ?? '');
    _postalCtrl = TextEditingController(text: widget.address?.postalCode ?? '');
    _isDefault = widget.address?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _provinceCtrl.dispose();
    _postalCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final address = AddressModel(
      id: widget.address?.id ?? '',
      label: _labelCtrl.text.trim(),
      recipientName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      province: _provinceCtrl.text.trim(),
      postalCode: _postalCtrl.text.trim(),
      isDefault: _isDefault,
    );

    if (isEdit) {
      context.read<AddressBloc>().add(UpdateAddress(address));
    } else {
      context.read<AddressBloc>().add(CreateAddress(address));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Alamat' : 'Tambah Alamat'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildField(_labelCtrl, 'Label', 'Contoh: Rumah, Kantor', Icons.label_outline),
              const SizedBox(height: 16),
              _buildField(_nameCtrl, 'Nama Penerima', 'Nama lengkap penerima', Icons.person_outline),
              const SizedBox(height: 16),
              _buildField(_phoneCtrl, 'No. HP', '+628xxxxxxxxxx', Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              _buildField(_addressCtrl, 'Alamat Lengkap', 'Jalan, RT/RW, No. Rumah', Icons.home_outlined,
                  maxLines: 3),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildField(_cityCtrl, 'Kota', 'Kota', Icons.location_city_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_provinceCtrl, 'Provinsi', 'Provinsi', Icons.map_outlined)),
                ],
              ),
              const SizedBox(height: 16),
              _buildField(_postalCtrl, 'Kode Pos', 'XXXXX', Icons.markunread_mailbox_outlined,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Jadikan alamat utama'),
                activeColor: AppColors.primary,
                value: _isDefault,
                onChanged: (val) => setState(() => _isDefault = val),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Alamat'),
              ),
              const SizedBox(height: 12),
              if (isEdit)
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, String hint, IconData icon,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return '$label wajib diisi';
        return null;
      },
    );
  }
}
