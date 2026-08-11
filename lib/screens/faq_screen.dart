import 'package:flutter/material.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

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
              const SizedBox(height: 48),
              _buildIconBlock(),
              const SizedBox(height: 24),
              const Text(
                'Frequently Asked Question (FAQ)',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                'Cari tahu bagaimana teknologi PAYBAE\nmembantu kamu mengelola pengeluaran\nsecara cerdas.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 32),
              _buildFaqList(),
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
              Text('Frequently Asked Question (FAQ)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
              Text('Apa saja yang sering ditanyakan oleh user.', style: TextStyle(fontSize: 11, color: Colors.black87)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildIconBlock() {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        decoration: const BoxDecoration(
          color: Color(0xFF2E48C9),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.help_outline, size: 40, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFaqList() {
    final faqs = [
      {
        'q': 'Apa itu PAYBAE?',
        'a': 'PAYBAE adalah aplikasi pencatatan dan pengelolaan keuangan otomatis berbasis Artificial Intelligence (AI). Sistem ini dirancang untuk mempermudah kamu dalam menganalisa pengeluaran, memberikan rekomendasi batas tabungan (5%, 10%, 20%), serta memantau kesehatan finansial harian.',
      },
      {
        'q': 'Bagaimana cara mengisi saldo (Top Up) di PAYBAE?',
        'a': 'Fitur Top Up saat ini sedang dalam pengembangan melalui pihak ketiga (Xendit). Segera kamu dapat mengisi saldo bank maupun e-Wallet kamu secara otomatis.',
      },
      {
        'q': 'Apakah aman melakukan transaksi seperti Transfer dan QR Scan di PAYBAE?',
        'a': 'Aman. Kami menggunakan protokol enkripsi standar industri dan kami tidak menyimpan PIN transaksi di plain text. Semua riwayat transaksi dijaga kerahasiaannya.',
      },
      {
        'q': 'Bagaimana fitur AI Prediksi & Rekomendasi di PAYBAE bekerja?',
        'a': 'Fitur AI kami membaca pola pengeluaran kamu selama periode waktu tertentu menggunakan algoritma LSTM. Dari data tersebut, sistem kami akan memperkirakan pengeluaran kamu hingga 7 hari ke depan lalu menyarankan rasio pemangkasan belanja (hemat) yang realistis.',
      },
      {
        'q': 'Mengapa PAYBAE menggunakan LSTM?',
        'a': 'LSTM (Long Short-Term Memory) sangat akurat untuk membaca pola data berurutan (time-series) seperti histori transaksi belanja. Ini meminimalisir kesalahan prediksi dibanding perhitungan rata-rata biasa.',
      },
      {
        'q': 'Apa arti nilai "Rekomendasi Hemat" (Kurangi 20%, 10%, 5% atau Pertahankan)?',
        'a': 'Jika AI melihat potensi pemborosan berdasarkan sisa saldo dan pola belanjamu, ia akan menyarankan kamu menekan anggaran harian. "Kurangi 20%" berarti kurangi pengeluaranmu sebesar 20% dari prediksi hari ini.',
      },
      {
        'q': 'Mengapa akun saya yang baru terdaftar memiliki prediksi Rp0?',
        'a': 'Model AI memerlukan data historis transaksi setidaknya 1-2 minggu (tergantung frekuensi belanja) untuk dapat mengenali pola kamu dan menghasilkan prediksi pengeluaran yang masuk akal.',
      },
      {
        'q': 'Apakah data transaksi keuangan saya dikirim ke pihak luar demi pengolahan AI?',
        'a': 'Tidak. Seluruh inferensi/penyimpulan algoritma AI diproses murni di server internal PAYBAE (100% lokal). Kami tidak mengirim riwayat finansialmu ke API eksternal (seperti OpenAI GPT).',
      },
    ];

    return Column(
      children: faqs.map((faq) => _buildFaqItem(faq['q']!, faq['a']!)).toList(),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Theme(
          data: ThemeData().copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            title: Text(
              question,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
            ),
            childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            children: [
              Text(
                answer,
                style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
