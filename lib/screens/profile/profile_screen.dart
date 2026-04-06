// lib/screens/profile/profile_screen.dart
// TradeHub Profile — Redesigned for Navy & Cream minimalist aesthetic

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(title: const Text('Profile'), centerTitle: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Center Header (Circular Avatar with Gold-tinted Border in Mockup)
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.amber.shade300, width: 3),
                      image: const DecorationImage(
                        image: NetworkImage('https://i.pravatar.cc/300?u=tradehub'), // Placeholder for Alex Rivera
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.name ?? 'Alex Rivera',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.navy),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),

            // Profile List Options from Mockup
            _buildProfileOption(context, Icons.inventory_2_outlined, 'My Listings', () {}),
            _buildProfileOption(context, Icons.settings_outlined, 'Settings', () {}),
            _buildProfileOption(context, Icons.help_outline_rounded, 'Help', () {}),
            _buildProfileOption(context, Icons.logout_rounded, 'Log Out', () {
              authProvider.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: AppTheme.navy, size: 24),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppTheme.navy),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 24),
        ),
        const Divider(color: Color(0xFFEEEEEE), height: 1),
      ],
    );
  }
}
