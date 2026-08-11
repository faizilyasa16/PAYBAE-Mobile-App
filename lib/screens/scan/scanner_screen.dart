import 'package:flutter/material.dart';
import 'qr_payment_detail_screen.dart';
import 'receipt_summary_screen.dart';

class ScannerScreen extends StatefulWidget {
  final String type; // 'qr' or 'struk'

  const ScannerScreen({super.key, required this.type});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _isScanning = false;

  void _simulateScan() {
    setState(() {
      _isScanning = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (widget.type == 'qr') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const QrPaymentDetailScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ReceiptSummaryScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isQr = widget.type == 'qr';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Mock Camera View
          Center(
            child: Container(
              width: isQr ? 250 : null,
              height: isQr ? 250 : null,
              decoration: isQr ? BoxDecoration(
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                borderRadius: BorderRadius.circular(16),
              ) : null,
              child: Center(
                child: _isScanning
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Icon(
                        isQr ? Icons.qr_code_scanner : Icons.receipt_long,
                        color: Colors.white.withOpacity(0.5),
                        size: 100,
                      ),
              ),
            ),
          ),
          
          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                    child: const Icon(Icons.flash_on, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Controls
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Column(
              children: [
                Text(
                  isQr ? 'Arahkan kamera ke QR Code' : 'Arahkan kamera ke Struk Belanja',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isScanning ? null : _simulateScan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E48C9),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(
                    _isScanning ? (isQr ? 'Membaca QR...' : 'Membaca Struk...') : 'Simulasikan Scan Berhasil',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
