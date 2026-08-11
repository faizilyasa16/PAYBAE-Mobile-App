import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'topup_success_screen.dart';
import '../../services/midtrans_service.dart';

class TopUpPaymentScreen extends StatefulWidget {
  final String provider;
  final String amount;

  const TopUpPaymentScreen({super.key, required this.provider, required this.amount});

  @override
  State<TopUpPaymentScreen> createState() => _TopUpPaymentScreenState();
}

class _TopUpPaymentScreenState extends State<TopUpPaymentScreen> {
  bool _isLoading = false;
  bool _hasLaunchedMidtrans = false;
  String? _currentOrderId;
  int _amountValue = 0;

  @override
  void initState() {
    super.initState();
    String cleanAmount = widget.amount.replaceAll('.', '');
    _amountValue = int.tryParse(cleanAmount) ?? 0;
  }

  Future<void> _processPayment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String orderId = 'TOPUP-${DateTime.now().millisecondsSinceEpoch}';
      _currentOrderId = orderId;

      String? redirectUrl = await MidtransService.createTransaction(orderId, _amountValue);

      if (redirectUrl != null) {
        final Uri url = Uri.parse(redirectUrl);
        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
          throw Exception('Could not launch $url');
        }
        
        if (mounted) {
          setState(() {
            _hasLaunchedMidtrans = true;
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal membuat transaksi Midtrans')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _checkPaymentStatus() async {
    if (_currentOrderId == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      String status = await MidtransService.checkTransactionStatus(_currentOrderId!);
      
      if (status == 'settlement' || status == 'capture') {
        // Pembayaran berhasil, simpan ke database
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
          await userRef.set({
            'balance': FieldValue.increment(_amountValue)
          }, SetOptions(merge: true));
          
          await FirebaseFirestore.instance.collection('transactions').add({
            'uid': user.uid,
            'title': 'Top Up ${widget.provider}',
            'category': 'Top Up',
            'amount': '+Rp ${widget.amount}',
            'isIncome': true,
            'status': 'Selesai',
            'timestamp': FieldValue.serverTimestamp(),
            'va': _isEwallet() ? 'E-Wallet' : '123 456 7890 123'
          });
        }
        
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => TopUpSuccessScreen(
                provider: widget.provider,
                amount: widget.amount,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pembayaran belum diselesaikan (Status: $status)')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan cek status: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _isEwallet() {
    List<String> ewallets = ['GOPAY', 'OVO', 'DANA', 'SHOPEEPAY'];
    return ewallets.contains(widget.provider.toUpperCase());
  }

  @override
  Widget build(BuildContext context) {
    const String vaNumber = "123 456 7890 123";

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: SafeArea(child: _buildBottomButton(context)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 24.0, bottom: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildPaymentInfo(context, vaNumber),
              const SizedBox(height: 24),
              _buildInstructions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
          ),
        ),
        const SizedBox(width: 16),
        const Text('Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
      ],
    );
  }

  Widget _buildPaymentInfo(BuildContext context, String vaNumber) {
    bool isEwallet = _isEwallet();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(widget.provider.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E48C9))),
                ),
              ),
              const SizedBox(width: 12),
              Text('Top Up ${widget.provider}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 24),
          if (!isEwallet) ...[
            const Text('No. Rekening Virtual:', style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(vaNumber, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E48C9))),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: vaNumber));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor VA disalin!')));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Salin', style: TextStyle(color: Color(0xFF2E48C9), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
          ],
          const Text('Total Pembayaran:', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 8),
          Text('Rp ${widget.amount}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: const [
                Icon(Icons.info_outline, color: Color(0xFF856404), size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Lakukan pembayaran dalam waktu 23:59:59', style: TextStyle(color: Color(0xFF856404), fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: const Text('Cara Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          children: [
            _buildInstructionStep('1', 'Buka aplikasi mobile banking atau e-wallet pilihan Anda.'),
            _buildInstructionStep('2', 'Pilih menu Transfer atau Top Up.'),
            _buildInstructionStep('3', 'Jika diarahkan, selesaikan pada laman Midtrans.'),
            _buildInstructionStep('4', 'Pastikan nominal sesuai dengan tagihan.'),
            _buildInstructionStep('5', 'Konfirmasi dan selesaikan pembayaran.'),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
            child: Center(child: Text(number, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.black54))),
        ],
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading 
            ? null 
            : (_hasLaunchedMidtrans ? _checkPaymentStatus : _processPayment),
        style: ElevatedButton.styleFrom(
          backgroundColor: _hasLaunchedMidtrans ? Colors.green : const Color(0xFF2E48C9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading 
          ? const SizedBox(
              width: 20, height: 20, 
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
            ) 
          : Text(
              _hasLaunchedMidtrans ? 'Saya Sudah Bayar' : 'Lanjutkan Pembayaran (Midtrans)', 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)
            ),
      ),
    );
  }
}
