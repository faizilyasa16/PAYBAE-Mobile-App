import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'transfer_success_screen.dart';

class TransferPinScreen extends StatefulWidget {
  final String provider;
  final String name;
  final String account;
  final String amount;

  const TransferPinScreen({super.key, required this.provider, required this.name, required this.account, required this.amount});

  @override
  State<TransferPinScreen> createState() => _TransferPinScreenState();
}

class _TransferPinScreenState extends State<TransferPinScreen> {
  String _pin = '';
  bool _isLoading = false;

  void _onKeyPress(String key) {
    if (_pin.length < 6 && !_isLoading) {
      setState(() {
        _pin += key;
      });
      if (_pin.length == 6) {
        _submitPin();
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty && !_isLoading) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  Future<void> _submitPin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Ambil current user
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User belum login");
      }

      // 2. Ambil referensi Firestore ke data user (asumsi di collection 'users')
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final userDoc = await userRef.get();

      if (!userDoc.exists) {
        throw Exception("Data user tidak ditemukan di database");
      }

      final data = userDoc.data()!;
      final String storedPin = data['pin']?.toString() ?? '123456'; // Default PIN
      final int balance = data['balance'] ?? 0;
      
      // Parse nominal yang ditransfer
      String cleanAmount = widget.amount.replaceAll('.', '');
      int transferAmount = int.tryParse(cleanAmount) ?? 0;

      // 3. Autentikasi PIN
      if (_pin != storedPin) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN yang Anda masukkan salah')),
          );
        }
        setState(() {
          _pin = '';
        });
        return;
      }

      // 4. Validasi Saldo
      if (balance < transferAmount) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saldo Anda tidak mencukupi untuk transfer ini')),
          );
        }
        setState(() {
          _pin = '';
        });
        return;
      }

      // 5. Kurangi saldo jika valid (Pengirim)
      await userRef.update({
        'balance': balance - transferAmount,
      });

      // 5b. Tambahkan saldo penerima jika provider adalah PAYBAE
      if (widget.provider == 'PAYBAE') {
        final targetQuery = await FirebaseFirestore.instance.collection('users')
            .where('account_number', isEqualTo: widget.account).limit(1).get();
        if (targetQuery.docs.isNotEmpty) {
          final targetDoc = targetQuery.docs.first;
          final targetData = targetDoc.data();
          final targetBalance = targetData['balance'] is num ? (targetData['balance'] as num).toInt() : int.tryParse(targetData['balance']?.toString() ?? '0') ?? 0;
          
          await FirebaseFirestore.instance.collection('users').doc(targetDoc.id).update({
            'balance': targetBalance + transferAmount,
          });
          
          // Tambahkan riwayat transaksi untuk penerima (Pemasukan)
          await FirebaseFirestore.instance.collection('transactions').add({
            'uid': targetDoc.id,
            'title': 'Transfer dari ${data['name'] ?? 'Seseorang'}',
            'category': 'Transfer Masuk',
            'amount': 'Rp ${widget.amount}',
            'isIncome': true,
            'status': 'Selesai',
            'timestamp': FieldValue.serverTimestamp(),
            'va': '-',
          });
        }
      }

      // 6. Simpan ke riwayat transaksi pengirim
      await FirebaseFirestore.instance.collection('transactions').add({
        'uid': user.uid,
        'title': 'Transfer ke ${widget.name}',
        'category': 'Transfer',
        'amount': '-Rp ${widget.amount}',
        'isIncome': false,
        'status': 'Selesai',
        'timestamp': FieldValue.serverTimestamp(),
        'va': widget.account,
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TransferSuccessScreen(
              provider: widget.provider,
              name: widget.name,
              account: widget.account,
              amount: widget.amount,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal melakukan transfer: $e')),
        );
      }
      setState(() {
        _pin = '';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: _buildHeader(context),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Masukkan PIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 8),
                  const Text('Untuk keamanan transaksi kamu.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 32),
                  if (_isLoading)
                    const CircularProgressIndicator(color: Color(0xFF2E48C9))
                  else
                    _buildPinDots(),
                ],
              ),
            ),
            _buildKeypad(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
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
      ],
    );
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: index < _pin.length ? const Color(0xFF2E48C9) : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Widget _buildKeypad() {
    return Container(
      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 48, top: 24),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F8FA),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildKey('1'),
              _buildKey('2'),
              _buildKey('3'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildKey('4'),
              _buildKey('5'),
              _buildKey('6'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildKey('7'),
              _buildKey('8'),
              _buildKey('9'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const SizedBox(width: 64),
              _buildKey('0'),
              _buildDeleteKey(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String label) {
    return InkWell(
      onTap: () => _onKeyPress(label),
      borderRadius: BorderRadius.circular(32),
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        child: Center(
          child: Text(label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
        ),
      ),
    );
  }

  Widget _buildDeleteKey() {
    return InkWell(
      onTap: _onDelete,
      borderRadius: BorderRadius.circular(32),
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.transparent),
        child: const Center(
          child: Icon(Icons.backspace_outlined, color: Colors.black87, size: 28),
        ),
      ),
    );
  }
}
