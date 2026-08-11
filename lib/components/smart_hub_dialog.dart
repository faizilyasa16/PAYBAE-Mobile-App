import 'package:flutter/material.dart';
import '../screens/scan/scanner_screen.dart';

void showSmartHubDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Smart Hub', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.black54, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Pilih hal hebat yang ingin kamu lakukan', style: TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildOption(
                      context,
                      icon: Icons.qr_code_scanner,
                      label: 'Scan QR',
                      onTap: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ScannerScreen(type: 'qr')));
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildOption(
                      context,
                      icon: Icons.receipt_long,
                      label: 'Scan Struk',
                      onTap: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ScannerScreen(type: 'struk')));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildOption(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: const Color(0xFF2E48C9)),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
        ],
      ),
    ),
  );
}
