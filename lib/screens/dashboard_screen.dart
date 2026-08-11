import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
import '../components/time_machine_dialog.dart';
import '../components/bottom_nav_bar.dart';
import '../services/ai_recommendation_service.dart';
import 'edu_finance_screen.dart';
import 'history_screen.dart';
import 'transfer/transfer_main_screen.dart';
import 'topup/topup_main_screen.dart';
import 'chatbot_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceVisible = false;
  
  // AI Recommendation state
  Map<String, dynamic>? _aiResult;
  bool _isAILoading = true;
  bool _aiServerOnline = false;
  double _avgExpense7d = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchAIRecommendation();
  }

  Future<void> _fetchAIRecommendation() async {
    if (!mounted) return;
    setState(() => _isAILoading = true);

    try {
      // Cek apakah server AI aktif
      _aiServerOnline = await AIRecommendationService.isServerRunning();

      // Ambil data user dari Firestore
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final userDocRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final userDoc = await userDocRef.get();
      final userData = userDoc.data() ?? {};
      
      // Auto-generate account number if not exists
      if (!userData.containsKey('account_number') || userData['account_number'] == null) {
        final random = math.Random();
        String acc = '7292'; // 7292 melambangkan PAYB
        for (int i = 0; i < 8; i++) acc += random.nextInt(10).toString();
        await userDocRef.set({'account_number': acc}, SetOptions(merge: true));
      }

      int balance = (userData['balance'] ?? 0) is num 
          ? (userData['balance'] as num).toInt() : 0;

      // Ambil transaksi pengeluaran 30 hari terakhir
      final txSnap = await FirebaseFirestore.instance
          .collection('transactions')
          .where('uid', isEqualTo: user.uid)
          .get();

      List<double> expenseHistory = [];
      double totalExpense = 0;
      double totalIncome = 0;

      for (var doc in txSnap.docs) {
        var data = doc.data();
        String amountStr = (data['amount'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
        double amt = double.tryParse(amountStr) ?? 0;
        
        if (data['isIncome'] == true) {
          totalIncome += amt;
        } else {
          expenseHistory.add(amt);
          totalExpense += amt;
        }
      }

      // Hitung savings rate
      double savingsRate = totalIncome > 0 
          ? ((totalIncome - totalExpense) / totalIncome).clamp(-1.0, 1.0)
          : 0.0;

      // Hitung avg expense 7 hari
      double avgExpense7d = expenseHistory.isNotEmpty 
          ? expenseHistory.take(7).reduce((a, b) => a + b) / expenseHistory.take(7).length
          : 0;

      // Panggil AI API
      final result = await AIRecommendationService.getRecommendation(
        monthlyIncome: totalIncome > 0 ? totalIncome : 1500000, // default 1.5jt jika belum ada
        balance: balance.toDouble(),
        savingsRate: savingsRate,
        dayOfMonth: DateTime.now().day,
        transactionHistory: expenseHistory.isNotEmpty ? expenseHistory : null,
        avgExpense7d: avgExpense7d > 0 ? avgExpense7d : null,
      );

      if (mounted) {
        setState(() {
          _aiResult = result;
          _avgExpense7d = avgExpense7d;
          _isAILoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiResult = null;
          _isAILoading = false;
        });
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: CustomBottomNavBar(
            activeIndex: 0,
            onTabSelected: (index) {},
          ),
        ),
      ),
      floatingActionButton: CustomBottomNavBar.buildChatbotFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100, left: 16, right: 16, top: 16),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('transactions')
                    .where('uid', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  int totalIncome = 0;
                  int totalOutcome = 0;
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

                      bool isIncome = data['isIncome'] ?? false;
                      String amountStr = (data['amount'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
                      int amtValue = int.tryParse(amountStr) ?? 0;

                      if (isIncome) totalIncome += amtValue;
                      else totalOutcome += amtValue;

                      allTx.add({
                        'title': data['title'] ?? 'Transaksi',
                        'category': data['category'] ?? '-',
                        'amount': data['amount'] ?? 'Rp 0',
                        'isIncome': isIncome,
                        'date': dateStr,
                        'timestamp_val': dt.millisecondsSinceEpoch,
                      });
                    }
                    allTx.sort((a, b) => (b['timestamp_val'] as int).compareTo(a['timestamp_val'] as int));
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      _buildBalanceCard(context),
                      const SizedBox(height: 24),
                      _buildTransactionSummary(totalIncome, totalOutcome),
                      const SizedBox(height: 24),
                      _buildAIPrediction(),
                      const SizedBox(height: 16),
                      _buildFeatureBox(
                        icon: Icons.track_changes, 
                        title: 'Aturan 24 Jam', 
                        desc: 'Tahan checkout barang keinginan di Shopee. Tunggu 24 jam untuk melatih emosi belanja Anda.',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const EduFinanceScreen()));
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildFeatureBox(
                        icon: Icons.timelapse, 
                        title: 'Simulasi "What If?"', 
                        desc: 'Cek dampak pengeluaran hari ini terhadap masa depan keuanganmu sebelum membelinya.',
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => const TimeMachineDialog(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      _buildFinancialAnalysis(totalIncome, totalOutcome),
                      const SizedBox(height: 24),
                      _buildRecentTransactions(allTx),
                    ],
                  );
                }
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Selamat Datang, User', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            SizedBox(height: 4),
            Text('Kendalikan keuanganmu dengan mudah.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFF2E48C9),
          child: Icon(Icons.person, color: Colors.white),
        )
      ],
    );
  }

  Widget _buildBalanceCard(BuildContext context) {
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
        
        String accNum = '-';
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          accNum = data['account_number'] ?? '-';
        }

        String formattedBalance = _isBalanceVisible 
            ? NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(balance)
            : 'Rp •••••••';

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3855D6), Color(0xFF1E38A3)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Saldo Utama', style: TextStyle(color: Colors.white, fontSize: 14)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isBalanceVisible = !_isBalanceVisible;
                      });
                    },
                    child: Icon(_isBalanceVisible ? Icons.visibility : Icons.visibility_off, color: Colors.white, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(formattedBalance, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
          Row(
            children: [
              Text('$accNum - Paybae', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  if (accNum != '-') {
                    Clipboard.setData(ClipboardData(text: accNum));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nomor Rekening disalin!'), duration: Duration(seconds: 2)),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: const [
                      Icon(Icons.copy, color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text('Salin', style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCardButton(Icons.send, 'Transfer', isPrimary: true, onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const TransferMainScreen()));
              }),
              _buildCardButton(Icons.add_box_outlined, 'Top Up', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const TopUpMainScreen()));
              }),
              _buildCardButton(Icons.history, 'Riwayat', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
              }),
            ],
          )
        ],
      ),
    );
      },
    );
  }

  Widget _buildCardButton(IconData icon, String label, {bool isPrimary = false, VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isPrimary ? Colors.white.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isPrimary ? Colors.white : const Color(0xFF2E48C9), size: 16),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: isPrimary ? Colors.white : const Color(0xFF2E48C9), fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildTransactionSummary(int totalIncome, int totalOutcome) {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ringkasan Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
                },
                child: Row(
                  children: const [
                    Text('Lihat Semua', style: TextStyle(color: Color(0xFF2E48C9), fontSize: 12)),
                    Icon(Icons.arrow_forward, color: Color(0xFF2E48C9), size: 14),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFE8F0FE), borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pemasukan', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text('+${fmt.format(totalIncome)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2E48C9))),
                      const SizedBox(height: 4),
                      const Text('Sebulan terakhir', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEECEB), borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pengeluaran', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text('-${fmt.format(totalOutcome)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                      const SizedBox(height: 4),
                      const Text('Sebulan terakhir', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAIPrediction() {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    // Data dari AI
    String spendingPattern = _aiResult?['spending_pattern'] ?? 'Memuat...';
    String actionName = _aiResult?['action_name'] ?? '-';
    
    // Membersihkan string advice dari awalan "[Deep Learning] Pola pengeluaran Anda:..."
    String advice = _aiResult?['advice'] ?? '-';
    if (advice.contains('). ')) {
      advice = advice.substring(advice.indexOf('). ') + 3);
    } else if (advice.contains('Rekomendasi: ')) {
      advice = advice.substring(advice.indexOf('Rekomendasi: '));
    }

    double confidence = (_aiResult?['confidence'] ?? 0).toDouble();
    double patternConfidence = (_aiResult?['spending_pattern_confidence'] ?? 0).toDouble();
    Map<String, dynamic> savings = _aiResult?['predicted_savings'] ?? {};
    double save1d = (savings['per_day'] ?? 0).toDouble();
    double save7d = (savings['for_7_days'] ?? 0).toDouble();
    double save30d = (savings['for_30_days'] ?? 0).toDouble();
    bool isOffline = _aiResult?['is_offline'] == true;
    bool dailyWarning = _aiResult?['daily_warning'] == true;
    String? alertMessage = _aiResult?['alert_message'];
    
    // Tentukan warna & text berdasarkan spending pattern
    Color patternColor;
    String statusTitle = 'Status Pengeluaran Kedepan';
    IconData statusIcon;
    if (spendingPattern == 'Hemat') {
      patternColor = Colors.green;
      statusIcon = Icons.insights;
    } else if (spendingPattern == 'Normal') {
      patternColor = Colors.orange;
      statusIcon = Icons.insights;
    } else if (spendingPattern == 'Boros') {
      patternColor = Colors.red;
      statusIcon = Icons.insights;
    } else {
      patternColor = Colors.grey;
      statusIcon = Icons.hourglass_empty;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF2E48C9),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.memory, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('AI Prediksi & Rekomendasi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(
                        'Berdasarkan pola transaksi bulan ini',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                // Refresh button
                GestureDetector(
                  onTap: _fetchAIRecommendation,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _isAILoading 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.refresh, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
          if (_isAILoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFF2E48C9)),
                  SizedBox(height: 12),
                  Text('AI sedang menganalisis keuanganmu...', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Teks merah pindah ke alert transfer, tidak lagi muncul di Dashboard
                  // 1. Status Pengeluaran Kedepan
                  _buildAIListItem(
                    icon: statusIcon, 
                    iconColor: patternColor, 
                    title: statusTitle, 
                    value: spendingPattern.toUpperCase(),
                    subtitle: 'Prediksi pengeluaran 7 hari:\n${fmt.format(_avgExpense7d * 7)}',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  // 2. Rekomendasi Hemat
                  _buildAIListItem(
                    icon: Icons.schedule, 
                    iconColor: Colors.green, 
                    title: 'Rekomendasi Hemat', 
                    subtitle: isOffline ? 'Jalankan API server untuk rekomendasi real-time.' : advice,
                    badgeText: save1d > 0 ? 'Hemat ${fmt.format(save1d)}/hari' : 'Pengeluaran Sudah Ideal',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  // 3. Prediksi Tabungan Kedepan
                  _buildAIListItem(
                    icon: Icons.receipt_long, 
                    iconColor: const Color(0xFF2E48C9), 
                    title: 'Prediksi Tabungan Kedepan', 
                    subtitle: 'Jika mengikuti rekomendasi, potensi hemat kamu yang akan datang adalah:',
                    extraContent: Column(
                      children: [
                        _buildPredictionBox('7 HARI', '+${fmt.format(save7d)}'),
                        const SizedBox(height: 8),
                        _buildPredictionBox('30 HARI', '+${fmt.format(save30d)}'),
                      ],
                    ),
                  ),
                ],
              ),
            )
        ],
      ),
    );
  }

  Widget _buildAIListItem({
    required IconData icon, 
    required Color iconColor, 
    required String title, 
    String? value,
    required String subtitle, 
    String? badgeText, 
    Widget? extraContent
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconColor, 
            borderRadius: BorderRadius.circular(12)
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: iconColor)),
              if (value != null) ...[
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.black87)),
              ],
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.black54)),
              if (badgeText != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, color: Colors.white, size: 12),
                      const SizedBox(width: 4),
                      Text(badgeText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                    ],
                  ),
                )
              ],
              if (extraContent != null) ...[
                const SizedBox(height: 12),
                extraContent,
              ]
            ],
          ),
        )
      ],
    );
  }

  Widget _buildPredictionBox(String label, String amount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2E48C9), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2E48C9))),
        ],
      ),
    );
  }

  Widget _buildFeatureBox({required IconData icon, required String title, required String desc, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF2E48C9), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF2E48C9))),
                    Row(
                      children: const [
                        Text('Mulai', style: TextStyle(color: Color(0xFF2E48C9), fontSize: 10)),
                        Icon(Icons.arrow_forward, color: Color(0xFF2E48C9), size: 10),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 10, color: Colors.black87)),
              ],
            ),
          )
        ],
      ),
      ),
    );
  }

  Widget _buildFinancialAnalysis(int totalIncome, int totalOutcome) {
    int net = totalIncome - totalOutcome;
    // Hitung total untuk pie chart agar mencakup ketiga komponen
    int pieTotal = totalIncome + totalOutcome + (net > 0 ? net : 0);
    
    double incomePct = pieTotal > 0 ? (totalIncome / pieTotal) * 100 : 0;
    double outcomePct = pieTotal > 0 ? (totalOutcome / pieTotal) * 100 : 0;
    double netPct = pieTotal > 0 && net > 0 ? (net / pieTotal) * 100 : 0;

    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          const Text('Analisis Keuangan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(fmt.format(totalIncome + totalOutcome), style: const TextStyle(color: Color(0xFF2E48C9), fontWeight: FontWeight.bold, fontSize: 14)),
          const Text('Total arus kas bulan ini', style: TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 16),
          // Donut chart real
          SizedBox(
            height: 150,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: pieTotal == 0 ? 0 : 2,
                    centerSpaceRadius: 50,
                    sections: pieTotal == 0 
                      ? [PieChartSectionData(color: Colors.grey.shade200, value: 1, radius: 25, showTitle: false)]
                      : [
                          PieChartSectionData(color: Colors.green, value: totalIncome.toDouble(), radius: 25, showTitle: false),
                          PieChartSectionData(color: Colors.red, value: totalOutcome.toDouble(), radius: 25, showTitle: false),
                          if (net > 0) PieChartSectionData(color: const Color(0xFF2E48C9), value: net.toDouble(), radius: 25, showTitle: false),
                        ],
                  ),
                ),
                Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildAnalysisRow('Pemasukan', fmt.format(totalIncome), '${incomePct.toStringAsFixed(0)}%', Colors.green),
          const SizedBox(height: 8),
          _buildAnalysisRow('Pengeluaran', fmt.format(totalOutcome), '${outcomePct.toStringAsFixed(0)}%', Colors.red),
          const SizedBox(height: 8),
          _buildAnalysisRow('Sisa Saldo', fmt.format(net), '${netPct.toStringAsFixed(0)}%', const Color(0xFF2E48C9)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(DateFormat('dd MMMM yyyy').format(DateTime.now()), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
              Row(
                children: const [
                  Text('Lihat Detail', style: TextStyle(color: Color(0xFF2E48C9), fontSize: 10)),
                  Icon(Icons.arrow_forward, color: Color(0xFF2E48C9), size: 10),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAnalysisRow(String title, String amount, String percentage, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                  Text(amount, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
          Text(percentage, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(List<Map<String, dynamic>> allTx) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Transaksi Terbaru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
                },
                child: Row(
                  children: const [
                    Text('Lihat Semua', style: TextStyle(color: Color(0xFF2E48C9), fontSize: 12)),
                    Icon(Icons.arrow_forward, color: Color(0xFF2E48C9), size: 14),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          if (allTx.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('Belum ada transaksi', style: TextStyle(color: Colors.grey))),
            )
          else
            Column(
              children: allTx.take(3).map((tx) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: _buildTransactionItem(
                    tx['title'] ?? 'Transaksi',
                    'Kategori: ${tx['category'] ?? '-'}',
                    tx['date'] ?? '',
                    tx['amount'] ?? 'Rp 0',
                    tx['isIncome'] ?? false
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(String title, String subtitle, String date, String amount, bool isIncome) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isIncome ? const Color(0xFFE8F0FE) : const Color(0xFFFEECEB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? const Color(0xFF2E48C9) : Colors.red, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                Text(date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          Text(amount, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isIncome ? const Color(0xFF2E48C9) : Colors.red)),
        ],
      ),
    );
  }

}
