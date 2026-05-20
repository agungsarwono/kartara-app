import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Akun'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Avatar
            const CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person, size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
              'Pengguna Kartara',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              'user@email.com',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),

            // Menu Card 1
            Card(
              child: Column(
                children: [
                  _menuItem(context, Icons.edit_outlined, 'Edit Profil', () {}),
                  const Divider(height: 1),
                  _menuItem(context, Icons.location_on_outlined, 'Alamat Saya', () {}),
                  const Divider(height: 1),
                  _menuItem(context, Icons.payment_outlined, 'Metode Pembayaran', () {}),
                  const Divider(height: 1),
                  _menuItem(context, Icons.notifications_outlined, 'Notifikasi', () {}),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Menu Card 2
            Card(
              child: Column(
                children: [
                  _menuItem(context, Icons.help_outline, 'Bantuan & FAQ', () {}),
                  const Divider(height: 1),
                  _menuItem(context, Icons.info_outline, 'Tentang Kartara', () {}),
                  const Divider(height: 1),
                  _menuItem(context, Icons.privacy_tip_outlined, 'Kebijakan Privasi', () {}),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Keluar'),
                      content: const Text('Yakin ingin keluar dari akun?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.read<AuthBloc>().add(LogoutRequested());
                            context.go('/login');
                          },
                          child: const Text('Keluar', style: TextStyle(color: AppColors.error)),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: const Text('Keluar', style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
