import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../components/bottom_nav_bar.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'Semua';
  String _searchQuery = '';

  List<Map<String, dynamic>> _filterTransactions(List<Map<String, dynamic>> allTransactions) {
    return allTransactions.where((t) {
      // 1. Filter by category
      if (_selectedFilter == 'Pemasukan' && t['isIncome'] == false) return false;
      if (_selectedFilter == 'Pengeluaran' && t['isIncome'] == true) return false;

      // 2. Filter by search query
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      final titleMatch = t['title'].toString().toLowerCase().contains(q);
      final catMatch = t['category'].toString().toLowerCase().contains(q);
      return titleMatch || catMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Harap login terlebih dahulu')));
    }

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFF7F8FA),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: CustomBottomNavBar(
            activeIndex: 1, // History tab is active
            onTabSelected: (index) {},
          ),
        ),
      ),
      floatingActionButton: CustomBottomNavBar.buildChatbotFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('transactions')
              .where('uid', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            List<Map<String, dynamic>> allTx = [];
            int totalIncome = 0;
            int totalOutcome = 0;

            if (snapshot.hasData) {
              for (var doc in snapshot.data!.docs) {
                var data = doc.data() as Map<String, dynamic>;
                
                // Parse date
                String dateStr = '';
                DateTime dt = DateTime.now();
                if (data['timestamp'] != null) {
                  dt = (data['timestamp'] as Timestamp).toDate();
                  dateStr = DateFormat('dd MMM yyyy, HH:mm').format(dt);
                }

                allTx.add({
                  'title': data['title'] ?? 'Transaksi',
                  'category': data['category'] ?? '-',
                  'amount': data['amount'] ?? 'Rp 0',
                  'isIncome': data['isIncome'] ?? false,
                  'status': data['status'] ?? 'Selesai',
                  'date': dateStr,
                  'timestamp_val': dt.millisecondsSinceEpoch,
                  'va': data['va'] ?? '-',
                });

                // Hitung total untuk summary
                String cleanAmt = (data['amount'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
                int amtValue = int.tryParse(cleanAmt) ?? 0;
                if (data['isIncome'] == true) {
                  totalIncome += amtValue;
                } else {
                  totalOutcome += amtValue;
                }
              }
              // Sort descending by timestamp
              allTx.sort((a, b) => (b['timestamp_val'] as int).compareTo(a['timestamp_val'] as int));
            }

            final filteredTx = _filterTransactions(allTx);
            
            final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildSummaryCards(formatCurrency.format(totalIncome), formatCurrency.format(totalOutcome)),
                  const SizedBox(height: 24),
                  _buildSearchAndFilter(),
                  const SizedBox(height: 20),
                  
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: Text('Terjadi kesalahan: ${snapshot.error}', style: const TextStyle(color: Colors.red))),
                    )
                  else if (filteredTx.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('Belum ada transaksi', style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  else
                    ...filteredTx.map((tx) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildTransactionCard(tx),
                    )).toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('Riwayat Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
        Text('Pantau semua aktivitas keuanganmu disini.', style: TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSummaryCards(String totalIncome, String totalOutcome) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0FE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.arrow_downward, color: Color(0xFF2E48C9), size: 16),
                    ),
                    const SizedBox(width: 8),
                    const Text('Pemasukan', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('+$totalIncome', style: const TextStyle(color: Color(0xFF2E48C9), fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEECEB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.arrow_upward, color: Colors.red, size: 16),
                    ),
                    const SizedBox(width: 8),
                    const Text('Pengeluaran', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('-$totalOutcome', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.grey),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Cari transaksi atau nama...',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildFilterChip('Semua'),
              const SizedBox(width: 8),
              _buildFilterChip('Pemasukan'),
              const SizedBox(width: 8),
              _buildFilterChip('Pengeluaran'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isActive = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2E48C9) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black87,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> tx) {
    bool isIncome = tx['isIncome'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isIncome ? const Color(0xFFE8F0FE) : const Color(0xFFFEECEB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward, 
              color: isIncome ? const Color(0xFF2E48C9) : Colors.red, 
              size: 20
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text('Kategori: ${tx['category']} • VA:\n${tx['va']}', style: const TextStyle(fontSize: 10, color: Colors.grey, height: 1.5)),
                const SizedBox(height: 4),
                Text(tx['date'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tx['amount'], 
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  fontSize: 12, 
                  color: isIncome ? const Color(0xFF34A853) : Colors.red
                )
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, color: Color(0xFF34A853), size: 6),
                    const SizedBox(width: 4),
                    Text(tx['status'], style: const TextStyle(color: Color(0xFF34A853), fontSize: 8, fontWeight: FontWeight.bold)),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
