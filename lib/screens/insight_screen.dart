import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../components/bottom_nav_bar.dart';

class InsightScreen extends StatefulWidget {
  const InsightScreen({super.key});

  @override
  State<InsightScreen> createState() => _InsightScreenState();
}

class _InsightScreenState extends State<InsightScreen> {
  String _selectedCategoryTab = 'Pengeluaran';
  int _selectedMonth = DateTime.now().month;

  final List<String> _monthNames = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Harap login terlebih dahulu')));
    }

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF7F8FA),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: CustomBottomNavBar(
            activeIndex: 3,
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
            // ==== Proses Data Firebase ====
            int totalIncome = 0;
            int totalOutcome = 0;
            Map<String, int> incomeByCategory = {};
            Map<String, int> outcomeByCategory = {};
            List<Map<String, dynamic>> allTx = [];

            if (snapshot.hasData) {
              for (var doc in snapshot.data!.docs) {
                var data = doc.data() as Map<String, dynamic>;

                String dateStr = '';
                DateTime dt = DateTime.now();
                if (data['timestamp'] != null) {
                  dt = (data['timestamp'] as Timestamp).toDate();
                  dateStr = DateFormat('dd MMM yyyy, HH:mm').format(dt);
                }

                // Filter berdasarkan bulan yang dipilih dan tahun ini
                if (dt.month != _selectedMonth || dt.year != DateTime.now().year) {
                  continue;
                }

                bool isIncome = data['isIncome'] ?? false;
                String category = data['category'] ?? 'Lainnya';
                String amountStr = (data['amount'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
                int amtValue = int.tryParse(amountStr) ?? 0;

                allTx.add({
                  'title': data['title'] ?? 'Transaksi',
                  'category': category,
                  'amount': data['amount'] ?? 'Rp 0',
                  'isIncome': isIncome,
                  'status': data['status'] ?? 'Selesai',
                  'date': dateStr,
                  'timestamp_val': dt.millisecondsSinceEpoch,
                });

                if (isIncome) {
                  totalIncome += amtValue;
                  incomeByCategory[category] = (incomeByCategory[category] ?? 0) + amtValue;
                } else {
                  totalOutcome += amtValue;
                  outcomeByCategory[category] = (outcomeByCategory[category] ?? 0) + amtValue;
                }
              }
              allTx.sort((a, b) => (b['timestamp_val'] as int).compareTo(a['timestamp_val'] as int));
            }

            int netBalance = totalIncome - totalOutcome;
            int totalCashFlow = totalIncome + totalOutcome;

            final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 20),
                  const SizedBox(height: 20),
                  _buildOverviewCards(fmt, totalCashFlow, netBalance),
                  const SizedBox(height: 12),
                  _buildSummaryBoxes(fmt, totalIncome, totalOutcome),
                  const SizedBox(height: 24),
                  const Text('Kategori Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  _buildCategoryTabs(),
                  const SizedBox(height: 20),
                  _buildDonutChart(
                    _selectedCategoryTab == 'Pengeluaran' ? outcomeByCategory : incomeByCategory,
                    _selectedCategoryTab == 'Pengeluaran' ? totalOutcome : totalIncome,
                    fmt,
                  ),
                  const SizedBox(height: 24),
                  const Text('Detail Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  _buildCategoryProgress(
                    _selectedCategoryTab == 'Pengeluaran' ? outcomeByCategory : incomeByCategory,
                    _selectedCategoryTab == 'Pengeluaran' ? totalOutcome : totalIncome,
                    fmt,
                  ),
                  const SizedBox(height: 24),
                  const Text('Transaksi Terbaru (5 Teratas)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  _buildRecentTransactions(allTx, fmt),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    int currentMonth = DateTime.now().month;
    List<int> availableMonths = List.generate(currentMonth, (index) => index + 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Insight Akun', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
        const Text('Ringkasan aktivitas keuanganmu', style: TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 12),
        Row(
          children: [
            InkWell(
              onTap: _selectedMonth > 1 
                ? () => setState(() => _selectedMonth--) 
                : null,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedMonth > 1 ? const Color(0xFF2E48C9) : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_left, color: Colors.white, size: 16),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 32,
              child: Text(
                _monthNames[_selectedMonth - 1].substring(0, 3),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: _selectedMonth < currentMonth
                ? () => setState(() => _selectedMonth++) 
                : null,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedMonth < currentMonth ? const Color(0xFF2E48C9) : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_right, color: Colors.white, size: 16),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCards(NumberFormat fmt, int totalCashFlow, int netBalance) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Color(0xFF2E48C9), shape: BoxShape.circle),
                  child: const Icon(Icons.trending_up, color: Colors.white, size: 16),
                ),
                const SizedBox(height: 12),
                const Text('Total CashFlow', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(fmt.format(totalCashFlow), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                const SizedBox(height: 14), // spacer
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: netBalance >= 0 ? const Color(0xFF2E48C9) : Colors.red.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.attach_money, color: Colors.white, size: 16),
                ),
                const SizedBox(height: 12),
                const Text('Net Balance', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  (netBalance >= 0 ? '+' : '') + fmt.format(netBalance),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: netBalance >= 0 ? Colors.black87 : Colors.red),
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryBoxes(NumberFormat fmt, int totalIncome, int totalOutcome) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2E48C9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    const Text('Pemasukan', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(fmt.format(totalIncome), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2E48C9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    const Text('Pengeluaran', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(fmt.format(totalOutcome), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategoryTab = 'Pemasukan'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedCategoryTab == 'Pemasukan' ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _selectedCategoryTab == 'Pemasukan'
                      ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Center(
                  child: Text('Pemasukan', style: TextStyle(
                    fontWeight: _selectedCategoryTab == 'Pemasukan' ? FontWeight.bold : FontWeight.normal,
                    color: _selectedCategoryTab == 'Pemasukan' ? Colors.black87 : Colors.grey,
                  )),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategoryTab = 'Pengeluaran'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedCategoryTab == 'Pengeluaran' ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _selectedCategoryTab == 'Pengeluaran'
                      ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Center(
                  child: Text('Pengeluaran', style: TextStyle(
                    fontWeight: _selectedCategoryTab == 'Pengeluaran' ? FontWeight.bold : FontWeight.normal,
                    color: _selectedCategoryTab == 'Pengeluaran' ? Colors.red : Colors.grey,
                  )),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart(Map<String, int> categoryMap, int total, NumberFormat fmt) {
    final List<Color> colors = [
      const Color(0xFF2E48C9),
      const Color(0xFF34D399),
      const Color(0xFFF472B6),
      const Color(0xFFFACC15),
      const Color(0xFF60A5FA),
      const Color(0xFF2DD4BF),
      const Color(0xFFFB923C),
    ];

    bool isEmpty = categoryMap.isEmpty || total == 0;

    final sortedEntries = categoryMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final sections = isEmpty
        ? [PieChartSectionData(color: Colors.grey.shade300, value: 1, radius: 40, showTitle: false)]
        : sortedEntries.asMap().entries.map((entry) {
            return PieChartSectionData(
              color: colors[entry.key % colors.length],
              value: entry.value.value.toDouble(),
              radius: 40,
              showTitle: false,
            );
          }).toList();

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Stack(
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: isEmpty ? 0 : 2,
                  centerSpaceRadius: 60,
                  sections: sections,
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedCategoryTab == 'Pengeluaran' ? 'Total pengeluaran' : 'Total pemasukan',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEmpty ? fmt.format(0) : fmt.format(total),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!isEmpty)
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: sortedEntries.asMap().entries.map((entry) {
              double pct = (entry.value.value / total) * 100;
              Color color = colors[entry.key % colors.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text(
                    '${entry.value.key} (${pct.toStringAsFixed(0)}%)',
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              );
            }).toList(),
          )
        else
          const Text('Belum ada data', style: TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildCategoryProgress(Map<String, int> categoryMap, int total, NumberFormat fmt) {
    if (categoryMap.isEmpty || total == 0) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text(fmt.format(0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Tidak ada data', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0,
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.grey),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 4),
            const Text('0%', style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      );
    }

    // Warna untuk tiap kategori
    final List<Color> colors = [
      const Color(0xFF2E48C9),
      const Color(0xFF34D399),
      const Color(0xFFF472B6),
      const Color(0xFFFACC15),
      const Color(0xFF60A5FA),
      const Color(0xFF2DD4BF),
      const Color(0xFFFB923C),
    ];

    final sortedEntries = categoryMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(fmt.format(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 20),
          ...sortedEntries.asMap().entries.map((entry) {
            int idx = entry.key;
            String catName = entry.value.key;
            int catAmt = entry.value.value;
            double pct = catAmt / total;
            Color color = colors[idx % colors.length];
            String pctStr = '${(pct * 100).toStringAsFixed(1)}%';
            String prefix = _selectedCategoryTab == 'Pemasukan' ? '+' : '-';

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Text(catName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Text(
                        '$prefix${fmt.format(catAmt)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _selectedCategoryTab == 'Pemasukan' ? const Color(0xFF34A853) : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(pct == 0 ? Colors.grey.shade300 : color),
                            minHeight: 8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(pctStr, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(List<Map<String, dynamic>> allTx, NumberFormat fmt) {
    if (allTx.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text('Belum ada transaksi', style: TextStyle(color: Colors.grey))),
      );
    }

    final recent = allTx.take(5).toList();

    return Column(
      children: recent.map((tx) {
        bool isIncome = tx['isIncome'] as bool;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isIncome ? const Color(0xFFE8F0FE) : const Color(0xFFFEECEB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isIncome ? const Color(0xFF2E48C9) : Colors.red,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(tx['date'] ?? '', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ),
              Text(
                tx['amount'] ?? '',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isIncome ? const Color(0xFF34A853) : Colors.red,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
