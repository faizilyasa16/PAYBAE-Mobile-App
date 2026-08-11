import 'package:flutter/material.dart';

class TransferSuccessScreen extends StatelessWidget {
  final String provider;
  final String name;
  final String account;
  final String amount;

  const TransferSuccessScreen({
    super.key,
    required this.provider,
    required this.name,
    required this.account,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              _buildSuccessBadge(),
              const SizedBox(height: 32),
              const Text('Transfer Berhasil!', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              const Text('Dana berhasil dikirimkan ke tujuan.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 48),
              _buildReceipt(),
              const Spacer(),
              _buildButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessBadge() {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF2E48C9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E48C9).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 60),
      ),
    );
  }

  Widget _buildReceipt() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildReceiptRow('Penerima', name),
          _buildReceiptRow('Provider', provider),
          _buildReceiptRow('Nomor', account),
          const Divider(height: 32),
          _buildReceiptRow('Nominal', 'Rp $amount', isBold: true, color: const Color(0xFF2E48C9)),
          _buildReceiptRow('Biaya Admin', 'Gratis'),
          const SizedBox(height: 16),
          _buildReceiptRow('Total', 'Rp $amount', isBold: true, size: 16),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, Color? color, double size = 12}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Text(
            value,
            style: TextStyle(
              fontSize: size,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E48C9),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Kembali ke Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            Navigator.pop(context); // Go back to amount screen to try again
          },
          child: const Text('Transfer Lagi', style: TextStyle(color: Color(0xFF2E48C9), fontWeight: FontWeight.bold, fontSize: 14)),
        ),
      ],
    );
  }
}
