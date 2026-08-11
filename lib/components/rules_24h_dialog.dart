import 'package:flutter/material.dart';

class Rules24HourDialog extends StatefulWidget {
  const Rules24HourDialog({super.key});

  @override
  State<Rules24HourDialog> createState() => _Rules24HourDialogState();
}

class _Rules24HourDialogState extends State<Rules24HourDialog> {
  int _currentPage = 0;
  final int _totalPages = 5;

  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.shopping_bag_outlined,
      'title': 'Impulse Buying Malam Hari?',
      'desc': 'Pernahkah kamu tiba-tiba melihat barang di keranjang Shopee/TikTok Shop di malam hari, checkout dengan cepat, lalu menyesal saat barangnya sampai?',
    },
    {
      'icon': Icons.pause_circle_outline,
      'title': 'Gunakan Aturan 24 Jam',
      'desc': 'Setiap melihat barang keinginan (wants) yang ingin kamu checkout, TAHAN dulu. Masukkan keranjang belanja, matikan aplikasi e-commerce, dan tunggu 24 jam sebelum membayarnya.',
    },
    {
      'icon': Icons.celebration_outlined,
      'title': '80% Keinginan Hilang!',
      'desc': 'Setelah 24 jam berlalu, emosi impulsif kamu akan mereda. Faktanya, 80% orang akan lupa atau merasa tidak lagi membutuhkan barang tersebut. Selamat, kamu berhasil menyelamatkan uangmu!',
    },
    {
      'icon': Icons.fitness_center_outlined,
      'title': 'Aksi Nyata Hari Ini',
      'desc': "Mulai hari ini, setiap tergoda beli barang non-kebutuhan, katakan: 'Saya akan beli besok sore jika masih ingin'. Terapkan ini untuk melatih disiplin diri!",
    },
    {
      'icon': Icons.school_outlined,
      'title': 'Tips Selesai!',
      'desc': 'Hebat! Kamu telah memahami konsep Aturan 24 Jam (The 24-Hour Rule). Kunci sukses keuangan adalah konsistensi mempraktikkannya.',
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Progress Bar
            Row(
              children: List.generate(
                _totalPages,
                (index) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 4,
                    decoration: BoxDecoration(
                      color: index <= _currentPage ? const Color(0xFF2E48C9) : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Badge
            Align(
              alignment: Alignment.topLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('MINDSET', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
            ),
            const SizedBox(height: 16),
            
            // Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade100, blurRadius: 10, spreadRadius: 2)
                ]
              ),
              child: Icon(_pages[_currentPage]['icon'], color: const Color(0xFF2E48C9), size: 40),
            ),
            const SizedBox(height: 24),
            
            // Title
            Text(
              _pages[_currentPage]['title'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Description
            Text(
              _pages[_currentPage]['desc'],
              style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Footer Navigation
            if (_currentPage < 4)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _currentPage > 0 ? () {
                      setState(() {
                        _currentPage--;
                      });
                    } : null,
                    child: Text('< Kembali', style: TextStyle(fontSize: 12, color: _currentPage > 0 ? Colors.grey : Colors.transparent)),
                  ),
                  Text('${_currentPage + 1}/4', style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _currentPage++;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E48C9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: Size.zero,
                    ),
                    child: const Text('Lanjut >', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E48C9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Selesai & Keluar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
