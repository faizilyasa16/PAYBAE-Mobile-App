import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'transfer_pin_screen.dart';
import '../../services/ai_recommendation_service.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) return newValue.copyWith(text: '');
    String formatted = digitsOnly.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class TransferAmountScreen extends StatefulWidget {
  final String provider;
  final String? name;
  final String? account;

  const TransferAmountScreen({super.key, required this.provider, this.name, this.account});

  @override
  State<TransferAmountScreen> createState() => _TransferAmountScreenState();
}

class _TransferAmountScreenState extends State<TransferAmountScreen> {
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  
  String? _foundName;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    if (widget.account != null) {
      _accountController.text = widget.account!;
    }
    if (widget.name != null) {
      _foundName = widget.name;
    }
  }

  Future<void> _searchAccount() async {
    final acc = _accountController.text.trim();
    if (acc.isEmpty) return;

    if (widget.provider == 'PAYBAE') {
      setState(() {
        _isChecking = true;
      });
      try {
        final querySnap = await FirebaseFirestore.instance
            .collection('users')
            .where('account_number', isEqualTo: acc)
            .limit(1)
            .get();
            
        if (querySnap.docs.isNotEmpty) {
          final userData = querySnap.docs.first.data();
          final currentUser = FirebaseAuth.instance.currentUser;
          
          if (querySnap.docs.first.id == currentUser?.uid) {
             if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak bisa transfer ke akun sendiri')));
             }
             setState(() {
               _foundName = null;
               _isChecking = false;
             });
             return;
          }
          
          setState(() {
            _foundName = userData['name'] ?? 'Pengguna PAYBAE';
            _isChecking = false;
          });
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor Rekening PAYBAE tidak ditemukan')));
          }
          setState(() {
            _foundName = null;
            _isChecking = false;
          });
        }
      } catch (e) {
        setState(() {
          _isChecking = false;
        });
      }
    } else {
      // Mock search logic for other providers
      setState(() {
        _foundName = 'Siti Rahma Abdul Aziz'; // Mock name
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _foundName != null 
        ? SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: _buildSubmitButton(context)
              ),
            ),
          )
        : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildAccountInput(),
              const SizedBox(height: 32),
              if (_foundName != null) ...[
                _buildAmountInput(),
              ]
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
        Text(widget.provider, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
      ],
    );
  }

  Widget _buildAccountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Nomor Rekening / HP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _accountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    hintText: 'Contoh: 1234567890',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _searchAccount,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E48C9),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              child: const Text('Cari', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
        if (_foundName != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD3E0FF)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF2E48C9), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_foundName!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E48C9))),
                      const SizedBox(height: 2),
                      Text('${widget.provider} - ${_accountController.text}', style: const TextStyle(fontSize: 12, color: Color(0xFF2E48C9))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Nominal Transfer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 16.0),
                child: Text('Rp', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
              ),
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [CurrencyInputFormatter()],
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E48C9)),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    hintText: '0',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickAmount('50.000'),
            _buildQuickAmount('100.000'),
            _buildQuickAmount('150.000'),
            _buildQuickAmount('200.000'),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAmount(String amount) {
    return InkWell(
      onTap: () {
        setState(() {
          _amountController.text = amount;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(amount, style: const TextStyle(fontSize: 12, color: Colors.black87)),
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return ElevatedButton(
      onPressed: _isChecking ? null : () async {
        if (_amountController.text.isNotEmpty) {
          setState(() => _isChecking = true);
          
          try {
            // Bersihkan format nominal (misal '50.000' -> 50000)
            String cleanAmount = _amountController.text.replaceAll('.', '');
            int transferAmount = int.tryParse(cleanAmount) ?? 0;
            
            // Ambil balance user dari Firestore
            final user = FirebaseAuth.instance.currentUser;
            if (user != null) {
              final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
              final data = doc.data();
              int currentBalance = 0;
              if (data != null && data['balance'] != null) {
                currentBalance = data['balance'] is int ? data['balance'] : int.tryParse(data['balance'].toString()) ?? 0;
              }
              
              if (transferAmount > currentBalance) {
                // Tampilkan alert
                if (mounted) {
                  _showInsufficientBalanceAlert(context, currentBalance, transferAmount);
                }
              } else {
                // 1. Ambil data history transaksi untuk AI
                final txSnap = await FirebaseFirestore.instance
                    .collection('transactions')
                    .where('uid', isEqualTo: user.uid)
                    .get();

                double totalIncome = 0;
                double totalExpense = 0;
                List<double> expenseHistory = [];

                for (var doc in txSnap.docs) {
                  var txData = doc.data();
                  String amountStr = (txData['amount'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
                  double amt = double.tryParse(amountStr) ?? 0;
                  
                  if (txData['isIncome'] == true) {
                    totalIncome += amt;
                  } else {
                    expenseHistory.add(amt);
                    totalExpense += amt;
                  }
                }
                
                // Tambahkan transaksi saat ini ke history agar AI bisa menilainya sebagai 'hari ini'
                expenseHistory.add(transferAmount.toDouble());
                totalExpense += transferAmount.toDouble();

                double savingsRate = totalIncome > 0 
                    ? ((totalIncome - totalExpense) / totalIncome).clamp(-1.0, 1.0)
                    : 0.0;

                double avgExpense7d = expenseHistory.isNotEmpty 
                    ? expenseHistory.take(7).reduce((a, b) => a + b) / expenseHistory.take(7).length
                    : 0;

                // 2. Panggil API AI untuk mengecek warning
                final aiResult = await AIRecommendationService.getRecommendation(
                  monthlyIncome: totalIncome > 0 ? totalIncome : 1500000,
                  balance: (currentBalance - transferAmount).toDouble(),
                  savingsRate: savingsRate,
                  dayOfMonth: DateTime.now().day,
                  transactionHistory: expenseHistory,
                  avgExpense7d: avgExpense7d > 0 ? avgExpense7d : null,
                );

                if (mounted) {
                  if (aiResult != null && aiResult['daily_warning'] == true) {
                    // Tampilkan alert dari AI
                    _showAiWarningAlert(context, aiResult['alert_message'] ?? 'Pengeluaran ini sangat tinggi!');
                  } else {
                    // Aman, langsung ke PIN
                    _navigateToPin();
                  }
                }
              }
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
            }
          } finally {
            if (mounted) {
              setState(() => _isChecking = false);
            }
          }
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2E48C9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        disabledBackgroundColor: Colors.grey.shade400,
      ),
      child: _isChecking 
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Text('Lanjutkan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  void _navigateToPin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransferPinScreen(
          provider: widget.provider,
          name: _foundName!,
          account: _accountController.text,
          amount: _amountController.text,
        ),
      ),
    );
  }

  void _showAiWarningAlert(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          clipBehavior: Clip.antiAlias, // Ensures the top banner corners are rounded
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                color: const Color(0xFFFBB040), // Orange color
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.white,
                  size: 72,
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  children: [
                    const Text(
                      'Pengeluaran Anda Sudah\nMelebihi Batas!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$message\n\nBerdasarkan riwayat transaksi, pengeluaran Anda telah melampaui batas yang telah ditetapkan. Pertimbangkan kembali sebelum melanjutkan agar kondisi keuangan tetap sehat. Tetap lanjutkan transaksi?',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop(); 
                          Navigator.of(context).popUntil((route) => route.isFirst); 
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Colors.black87, width: 1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Kembali', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(); 
                          _navigateToPin();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFBB040),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Lanjutkan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showInsufficientBalanceAlert(BuildContext context, int balance, int amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text('Saldo Tidak Cukup', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: Text(
            'Total saldo Anda (Rp $balance) tidak mencukupi untuk melakukan transfer sebesar Rp $amount.',
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); 
                      Navigator.of(context).popUntil((route) => route.isFirst); 
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEEEEEE),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Kembali ke dashboard', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); 
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E48C9),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Ubah nominal transfer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
