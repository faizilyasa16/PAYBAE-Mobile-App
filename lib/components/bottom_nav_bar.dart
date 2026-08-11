import 'package:flutter/material.dart';
import '../screens/insight_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/history_screen.dart';
import '../screens/chatbot_screen.dart';
import 'smart_hub_dialog.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int activeIndex;
  final Function(int) onTabSelected;

  const CustomBottomNavBar({super.key, required this.activeIndex, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
        ]
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildNavItem(context, 0, Icons.home, 'Home'),
          _buildNavItem(context, 1, Icons.history, 'History'),
          _buildScanQRButton(context),
          _buildNavItem(context, 3, Icons.bar_chart, 'Insight'),
          _buildNavItem(context, 4, Icons.person_outline, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon, String label) {
    bool isActive = activeIndex == index;
    return GestureDetector(
      onTap: () {
        onTabSelected(index);
        if (index == activeIndex) return;

        if (index == 0) {
          Navigator.popUntil(context, (route) => route.isFirst);
        } else {
          Widget nextScreen;
          if (index == 1) nextScreen = const HistoryScreen();
          else if (index == 3) nextScreen = const InsightScreen();
          else if (index == 4) nextScreen = const ProfileScreen();
          else return;

          if (activeIndex == 0) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => nextScreen));
          } else {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => nextScreen));
          }
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? const Color(0xFF2E48C9) : Colors.grey, size: 24),
          Text(label, style: TextStyle(color: isActive ? const Color(0xFF2E48C9) : Colors.grey, fontSize: 10, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildScanQRButton(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -18),
      child: GestureDetector(
        onTap: () {
          showSmartHubDialog(context);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Color(0xFF2E48C9), blurRadius: 10, offset: Offset(0, 4))
            ]
          ),
          child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  static Widget buildChatbotFAB(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))
        ]
      ),
      child: IconButton(
        icon: const Icon(Icons.smart_toy_outlined, color: Colors.white),
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ChatbotScreen()));
        },
      ),
    );
  }
}
