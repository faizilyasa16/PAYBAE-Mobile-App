import 'package:flutter/material.dart';
import '../components/rules_24h_dialog.dart';

class EduFinanceScreen extends StatefulWidget {
  const EduFinanceScreen({super.key});

  @override
  State<EduFinanceScreen> createState() => _EduFinanceScreenState();
}

class _EduFinanceScreenState extends State<EduFinanceScreen> {
  String _selectedFilter = 'Semua Tips';
  Set<String> _completedTips = {};

  final List<Map<String, dynamic>> _allTips = [
    {
      'id': '24h',
      'icon': Icons.schedule,
      'category': 'MINDSET',
      'title': 'Aturan 24 Jam (The 24-Hour Rule)',
      'desc': 'Trik psikologis ampuh mencegah belanja impulsif atau checkout barang keinginan tidak penting.',
      'slides': 4,
    },
    {
      'id': 'fomo',
      'icon': Icons.psychology_outlined,
      'category': 'PSIKOLOGI',
      'title': 'FOMO VS JOMO',
      'desc': 'Bagaimana cara bangga menolak ajakan nongkrong mahal demi masa depan finansialmu.',
      'slides': 4,
    },
    {
      'id': 'latte',
      'icon': Icons.coffee_outlined,
      'category': 'KEBIASAAN',
      'title': "Misteri 'Bocor Halus' (Latte Factor)",
      'desc': 'Mengungkap pengeluaran receh harian yang diam-diam menguras isi dompet digitalmu.',
      'slides': 4,
    },
    {
      'id': '503020',
      'icon': Icons.pie_chart_outline,
      'category': 'BUDGETING',
      'title': 'Metode Anggaran 50/30/20',
      'desc': 'Rumus paling sederhana membagi uang saku mingguan/bulanan agar tidak habis sebelum waktunya.',
      'slides': 4,
    },
    {
      'id': 'sinking',
      'icon': Icons.track_changes_outlined,
      'category': 'TABUNGAN',
      'title': 'Sinking Fund (Tabungan Wishlist)',
      'desc': 'Cara asyik membeli barang idaman atau tiket konser tanpa mengganggu uang jajan pokok.',
      'slides': 4,
    },
    {
      'id': 'darurat',
      'icon': Icons.warning_amber_rounded,
      'category': 'PROTEKSI',
      'title': 'Dana Darurat Versi Pelajar',
      'desc': 'Mengapa kamu butuh dana khusus untuk hal darurat tak terduga (ban bocor, HP rusak).',
      'slides': 4,
    },
    {
      'id': 'promo',
      'icon': Icons.local_offer_outlined,
      'category': 'SHOPPING HACK',
      'title': 'Jebakan Promo & Paylater',
      'desc': 'Bagaimana e-commerce memicu impulse buying dengan diskon semu dan cicilan instan.',
      'slides': 4,
    },
    {
      'id': 'ai',
      'icon': Icons.settings_outlined,
      'category': 'FITUR AI',
      'title': 'Pentingnya Kategori Transaksi',
      'desc': 'Cara membantu model AI PAYBAE agar memberikan rekomendasi yang sangat akurat.',
      'slides': 4,
    },
  ];

  List<Map<String, dynamic>> get _filteredTips {
    if (_selectedFilter == 'Semua Tips') return _allTips;
    
    return _allTips.where((tip) {
      if (_selectedFilter == 'Mindset & Psikolog') {
        return tip['category'] == 'MINDSET' || tip['category'] == 'PSIKOLOGI';
      }
      if (_selectedFilter == 'Trik Budgeting') {
        return tip['category'] == 'BUDGETING' || tip['category'] == 'KEBIASAAN' || tip['category'] == 'SHOPPING HACK';
      }
      if (_selectedFilter == 'Tabungan & Proteksi') {
        return tip['category'] == 'TABUNGAN' || tip['category'] == 'PROTEKSI';
      }
      if (_selectedFilter == 'Fitur AI') {
        return tip['category'] == 'FITUR AI';
      }
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildMainBanner(),
              const SizedBox(height: 20),
              _buildFilterBar(),
              const SizedBox(height: 20),
              
              // Tip Cards List
              ..._filteredTips.map((tip) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildTipCard(
                    context,
                    id: tip['id'],
                    icon: tip['icon'],
                    category: tip['category'],
                    title: tip['title'],
                    desc: tip['desc'],
                    slides: tip['slides'],
                  ),
                );
              }).toList(),
              
              const SizedBox(height: 32), // bottom padding
            ],
          ),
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
            child: const Icon(Icons.arrow_back, color: Colors.grey, size: 20),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Ur Bae', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            Text('Edu-Finance Partner', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        )
      ],
    );
  }

  Widget _buildMainBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.pink.shade100),
            ),
            child: const Icon(Icons.psychology, color: Colors.pink, size: 32),
          ),
          const SizedBox(height: 16),
          const Text('Kuasai Uangmu Sebelum Diatur Uang!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
            'Selamat datang di akademi finansial mini Ur Bae. Di sini kamu bisa belajar dasar pengelolaan uang, psikologi belanja, dan hacks dompet digital lewat rangkuman sependek Instagram Stories.',
            style: TextStyle(fontSize: 10, color: Colors.grey, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium, color: Color(0xFF2E48C9), size: 14),
                const SizedBox(width: 8),
                Text('${_completedTips.length} / ${_allTips.length} Selesai', style: const TextStyle(color: Color(0xFF2E48C9), fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('Semua Tips', Icons.grid_view),
          const SizedBox(width: 8),
          _buildFilterChip('Mindset & Psikolog', Icons.book_outlined),
          const SizedBox(width: 8),
          _buildFilterChip('Trik Budgeting', Icons.trending_up),
          const SizedBox(width: 8),
          _buildFilterChip('Tabungan & Proteksi', Icons.shield_outlined),
          const SizedBox(width: 8),
          _buildFilterChip('Fitur AI', Icons.auto_awesome),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    bool isActive = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
          border: isActive ? Border.all(color: Colors.grey.shade300) : null,
          boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isActive ? Colors.black87 : Colors.grey),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 12, color: isActive ? Colors.black87 : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(BuildContext context, {required String id, required IconData icon, required String category, required String title, required String desc, required int slides}) {
    bool isCompleted = _completedTips.contains(id);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Icon(icon, color: Colors.red, size: 24),
                ),
                const SizedBox(height: 16),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Text(desc, style: const TextStyle(fontSize: 10, color: Colors.grey, height: 1.5)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$slides Slide Tips', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                    InkWell(
                      onTap: () async {
                        if (id == '24h') {
                          final result = await showDialog(
                            context: context,
                            builder: (context) => const Rules24HourDialog(),
                          );
                          if (result == true) {
                            setState(() {
                              _completedTips.add(id);
                            });
                          }
                        } else {
                          setState(() {
                            _completedTips.add(id);
                          });
                        }
                      },
                      child: Row(
                        children: const [
                          Text('Mulai Baca', style: TextStyle(fontSize: 10, color: Color(0xFF2E48C9), fontWeight: FontWeight.bold)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios, color: Color(0xFF2E48C9), size: 8),
                        ],
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
          if (isCompleted)
            Positioned(
              top: -1,
              right: -1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const BoxDecoration(
                  color: Color(0xFF2E48C9),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.check_circle, color: Colors.white, size: 10),
                    SizedBox(width: 4),
                    Text('Selesai', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            )
          else
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(category, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
            ),
        ],
      ),
    );
  }
}
