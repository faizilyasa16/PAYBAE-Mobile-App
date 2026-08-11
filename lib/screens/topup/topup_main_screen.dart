import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'topup_amount_screen.dart';

class TopUpMainScreen extends StatefulWidget {
  const TopUpMainScreen({super.key});

  @override
  State<TopUpMainScreen> createState() => _TopUpMainScreenState();
}

class _TopUpMainScreenState extends State<TopUpMainScreen> {
  String? _selectedProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomButton(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 24.0, bottom: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildBalanceCard(),
              const SizedBox(height: 24),
              _buildAccordion(
                title: 'Transfer Bank',
                icon: Icons.account_balance,
                options: ['BCA', 'Mandiri', 'BNI', 'BRI'],
              ),
              const SizedBox(height: 16),
              _buildAccordion(
                title: 'E-Wallet',
                icon: Icons.account_balance_wallet,
                options: ['GOPAY', 'OVO', 'DANA'],
              ),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Top Up Saldo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87)),
              Text('Isi saldo dompet', style: TextStyle(fontSize: 12, color: Colors.black87)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildBalanceCard() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).snapshots(),
      builder: (context, snapshot) {
        int balance = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          var rawBalance = data['balance'];
          if (rawBalance is num) {
            balance = rawBalance.toInt();
          } else if (rawBalance is String) {
            balance = int.tryParse(rawBalance) ?? 0;
          }
        }
        
        String formattedBalance = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(balance);

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1D55D8),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1D55D8).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Saldo', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text(formattedBalance, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
              const Icon(Icons.account_balance_wallet, color: Colors.white54, size: 40),
            ],
          ),
        );
      }
    );
  }

  Widget _buildAccordion({required String title, required IconData icon, required List<String> options}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(icon, color: const Color(0xFF2E48C9)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          children: options.map((option) {
            return InkWell(
              onTap: () {
                setState(() {
                  _selectedProvider = option;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _selectedProvider == option ? const Color(0xFF2E48C9) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: _selectedProvider == option ? const Color(0xFF2E48C9) : Colors.grey.shade300),
                      ),
                      child: _selectedProvider == option
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Text(option, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context) {
    final histories = [
      {'provider': 'BCA', 'account': '1234567890'},
      {'provider': 'OVO', 'account': '081234567890'},
    ];

    return Column(
      children: histories.map((history) {
        return _buildHistoryItem(
          context,
          provider: history['provider']!,
          account: history['account']!,
        );
      }).toList(),
    );
  }

  Widget _buildHistoryItem(BuildContext context, {required String provider, required String account}) {
    return InkWell(
      onTap: () {
        // Direct to Amount Screen bypassing selection
        Navigator.push(context, MaterialPageRoute(builder: (context) => TopUpAmountScreen(provider: provider)));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(provider.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E48C9))),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(provider, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 2),
                  Text('Berhasil Top Up', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    return SafeArea(
      child: Container(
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
          onPressed: _selectedProvider != null
              ? () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => TopUpAmountScreen(provider: _selectedProvider!)));
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E48C9),
            disabledBackgroundColor: Colors.grey.shade300,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text('Lanjutkan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ),
      ),
    );
  }
}
