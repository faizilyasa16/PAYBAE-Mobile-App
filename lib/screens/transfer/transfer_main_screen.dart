import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'transfer_provider_screen.dart';
import 'transfer_amount_screen.dart';

class TransferMainScreen extends StatelessWidget {
  const TransferMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildBalanceCard(),
              const SizedBox(height: 32),
              _buildTransferMethods(context),
              _buildHistoryList(context),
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
              Text('Transfer Dana', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87)),
              Text('Kirim uang dengan mudah', style: TextStyle(fontSize: 12, color: Colors.black87)),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Saldo', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 8),
              Text(formattedBalance, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }
    );
  }

  Widget _buildTransferMethods(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildMethodItem(
          icon: Icons.account_balance,
          label: 'Bank',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const TransferProviderScreen(type: 'Bank')));
          },
        ),
        _buildMethodItem(
          icon: Icons.account_balance_wallet,
          label: 'E-Wallet',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const TransferProviderScreen(type: 'E-Wallet')));
          },
        ),
        _buildMethodItem(
          icon: Icons.qr_code_scanner,
          label: 'Virtual Account',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const TransferProviderScreen(type: 'Virtual Account')));
          },
        ),
      ],
    );
  }

  Widget _buildMethodItem({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD3E0FF)),
            ),
            child: Icon(icon, color: const Color(0xFF2E48C9), size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .where('uid', isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        List<Map<String, dynamic>> allTx = [];
        for (var doc in snapshot.data!.docs) {
          var data = doc.data() as Map<String, dynamic>;
          if (data['category'] == 'Transfer' && data['isIncome'] == false) {
             DateTime dt = DateTime.fromMillisecondsSinceEpoch(0);
             if (data['timestamp'] != null) {
                dt = (data['timestamp'] as Timestamp).toDate();
             }
             data['timestamp_val'] = dt.millisecondsSinceEpoch;
             allTx.add(data);
          }
        }
        
        allTx.sort((a, b) => (b['timestamp_val'] as int).compareTo(a['timestamp_val'] as int));
        
        // Remove duplicates by account
        final uniqueTx = <String, Map<String, dynamic>>{};
        for (var tx in allTx) {
          String acc = tx['va'] ?? '-';
          if (!uniqueTx.containsKey(acc)) {
            uniqueTx[acc] = tx;
          }
        }
        
        final top10 = uniqueTx.values.take(10).toList();

        if (top10.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            const Text('Transaksi Terakhir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            const SizedBox(height: 16),
            ...top10.map((tx) {
              String name = (tx['title'] as String? ?? '').replaceAll('Transfer ke ', '');
              String account = tx['va'] ?? '';
              return _buildHistoryItem(
                context,
                provider: 'Transfer',
                name: name,
                account: account,
              );
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildHistoryItem(BuildContext context, {required String provider, required String name, required String account}) {
    return InkWell(
      onTap: () {
        // Direct to Amount Screen bypassing Provider selection
        Navigator.push(context, MaterialPageRoute(builder: (context) => TransferAmountScreen(provider: provider, name: name, account: account)));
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
                  Text(provider, style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}
