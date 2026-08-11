import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../components/bottom_nav_bar.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'security_screen.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF7F8FA),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: CustomBottomNavBar(
            activeIndex: 4, // Profile tab
            onTabSelected: (index) {},
          ),
        ),
      ),
      floatingActionButton: CustomBottomNavBar.buildChatbotFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 24, right: 24, top: 40, bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 32),
              _buildMenuCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        String name = 'User';
        String email = user.email ?? 'user@gmail.com';
        String accNum = '-';
        Uint8List? imageBytes;

        if (snapshot.hasData && snapshot.data!.data() != null) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          name = data['name'] ?? name;
          email = data['email'] ?? email;
          accNum = data['account_number'] ?? accNum;
          
          if (data['avatar'] != null) {
            try {
              imageBytes = base64Decode(data['avatar']);
            } catch (e) {
              // ignore
            }
          }
        }

        return Column(
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: const Color(0xFF2E48C9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: Colors.white, width: 4),
                image: imageBytes != null
                    ? DecorationImage(image: MemoryImage(imageBytes), fit: BoxFit.cover)
                    : null,
              ),
              child: imageBytes == null
                  ? const Icon(Icons.person_outline, size: 60, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black87)),
            const SizedBox(height: 4),
            Text(email, style: const TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFC4CFF4), // Light purple/blue pill background
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Member Premium',
            style: TextStyle(
              color: Color(0xFF2E48C9),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
          ],
        );
      }
    );
  }

  Widget _buildMenuCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade400, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildMenuItem(
            icon: Icons.person_outline,
            iconBg: const Color(0xFFC4CFF4),
            iconColor: const Color(0xFF2E48C9),
            title: 'Profile Saya',
            subtitle: 'Ubah data diri dan foto profil',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
            },
          ),
          const SizedBox(height: 12),
          _buildMenuItem(
            icon: Icons.settings_outlined,
            iconBg: Colors.grey.shade300,
            iconColor: Colors.black54,
            title: 'Pengaturan',
            subtitle: 'Atur prefrensi aplikasi',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
            },
          ),
          const SizedBox(height: 12),
          _buildMenuItem(
            icon: Icons.verified_user_outlined,
            iconBg: const Color(0xFF9AE6B4),
            iconColor: const Color(0xFF276749),
            title: 'Keamanan Akun',
            subtitle: 'Password, PIN, Biometrik',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SecurityScreen()));
            },
          ),
          const SizedBox(height: 40),
          _buildMenuItem(
            icon: Icons.logout,
            iconBg: const Color(0xFFFEB2B2),
            iconColor: const Color(0xFFC53030),
            title: 'Keluar',
            titleColor: const Color(0xFFC53030),
            subtitle: 'Akhiri sesi Anda saat ini',
            subtitleColor: const Color(0xFFC53030).withOpacity(0.8),
            onTap: () async {
              // Show a loading indicator if necessary, or just sign out immediately
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    Color titleColor = Colors.black87,
    Color? subtitleColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: titleColor)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: subtitleColor ?? Colors.black54)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade600, size: 24),
          ],
        ),
      ),
    );
  }
}
