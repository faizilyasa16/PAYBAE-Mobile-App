import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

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
              _buildBanner(),
              const SizedBox(height: 24),
              _buildSection(
                number: '01.',
                title: 'Deskripsi Layanan AI PAYBAE',
                content: const Text(
                  'PAYBAE menyediakan manajemen keuangan otomatis berbasis Artificial Intelligence (AI) dengan arsitektur Long Short-Term Memory (LSTM) dengan Temporal Attention Mechanism. Sistem AI kami melakukan analisis deret waktu (time-series) terhadap catatan transaksi pengeluaran harian, rasio pendapatan, dan saldo dompet kamu untuk memproyeksikan pengeluaran 7 hari ke depan serta menyarankan pemangkasan anggaran hemat (5%, 10%, 20% atau 0%).',
                  style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '02.',
                title: 'Batasan Tanggung Jawab & Disclaimer Layanan AI',
                content: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEEBC8), // Soft yellow/orange
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.warning_amber_rounded, color: Color(0xFFDD6B20), size: 20),
                          SizedBox(width: 8),
                          Text('DISCLAIMER KEUANGAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF744210))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Seluruh prediksi pengeluaran, saran persentase hemat harian, dan proyeksi potensi tabungan yang ditampilkan oleh AI PAYBAE adalah hasil kalkulasi probabilitas matematis berbasis data historis.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF744210), height: 1.4),
                      ),
                    ],
                  ),
                ),
                bottomContent: const Padding(
                  padding: EdgeInsets.only(top: 16.0),
                  child: Text(
                    'PAYBAE tidak bertanggung jawab atas keputusan alokasi dana, kekurangan saldo, atau kerugian finansial pribadi yang timbul akibat kepatuhan atau ketidakpatuhan pengguna terhadap saran/proyeksi sistem AI ini.',
                    style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '03.',
                title: 'Kewajiban & Keabsahan Data Pengguna',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Akurasi prediksi dan ketepatan saran penghematan AI sangat bergantung pada kebenaran data transaksi yang kamu inputkan. Pengguna diwajibkan untuk:',
                      style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    _buildNumberedBullet('1', 'Mencatatkan transaksi pengeluaran dan pemasukan secara berkala dan jujur.'),
                    const SizedBox(height: 8),
                    _buildNumberedBullet('2', 'Menghindari manipulasi data transaksi fiktif yang dapat merusak pola latih model AI.'),
                    const SizedBox(height: 8),
                    _buildNumberedBullet('3', 'Menjaga kerahasiaan kredensial login akun dan PIN transaksi dompet Paybae secara pribadi.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '04.',
                title: 'Ketersediaan Layanan Inferensi AI',
                content: const Text(
                  'Layanan API rekomendasi AI berjalan pada port internal sistem secara terus-menerus. Kami berusaha menjaga agar layanan ini selalu aktif. Namun, kami berhak menangguhkan akses API sementara waktu demi kebutuhan pemeliharaan server, pembaruan model, atau migrasi infrastruktur tanpa pemberitahuan tertulis terlebih dahulu.',
                  style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '05.',
                title: 'Perubahan Syarat dan Ketentuan',
                content: const Text(
                  'PAYBAE berhak untuk mengubah draf syarat dan ketentuan ini kapan saja. Perubahan ketentuan baru akan diumumkan melalui aplikasi. Melanjutkan penggunaan layanan PAYBAE setelah adanya pembaruan berarti kamu menyetujui versi syarat dan ketentuan yang baru.',
                  style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                ),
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
              Text('Syarat & Ketentuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87)),
              Text('Harap baca sebelum menggunakan layanan PAYBAE.', style: TextStyle(fontSize: 11, color: Colors.black87)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1D55D8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Selamat datang di PAYBAE. Dengan mengakses dan menggunakan layanan PAYBAE, kamu dianggap telah membaca, memahami, dan menyetujui seluruh syarat dan ketentuan penggunaan yang tertera di bawah ini.',
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
          ),
          SizedBox(height: 16),
          Text(
            'Terakhir diperbarui: 25 Mei 2026',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String number, required String title, required Widget content, Widget? bottomContent}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(number, style: const TextStyle(color: Colors.black45, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87))),
            ],
          ),
          const SizedBox(height: 16),
          content,
          if (bottomContent != null) bottomContent,
        ],
      ),
    );
  }

  Widget _buildNumberedBullet(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(number, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4)),
        ),
      ],
    );
  }
}
