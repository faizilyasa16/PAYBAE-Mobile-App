import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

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
                title: 'Data Transaksi & Finansial yang Kami Proses',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Untuk menghasilkan prediksi pengeluaran 7 hari dan rekomendasi hemat yang akurat melalui AI, kami mengolah:',
                      style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                    ),
                    const SizedBox(height: 8),
                    _buildBulletText('Data Transaksi: Nilai nominal pengeluaran harian dan tanggal transaksi.'),
                    _buildBulletText('Informasi Rekening: Nilai saldo aktif dompet Paybae saat ini serta pemasukan bulanan terdaftar.'),
                    _buildBulletText('Savings Rate: Rasio tabungan kamu yang dihitung secara matematis berdasarkan saldo dibanding pendapatan bulanan kamu.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '02.',
                title: 'Kebijakan Keamanan AI Lokal (Tanpa API Pihak Ketiga)',
                content: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4F5D6), // Soft light green
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('100% PROSES LOKAL & MANDIRI:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF22543D))),
                      SizedBox(height: 12),
                      Text(
                        'Kami tidak mengirimkan data transaksi, riwayat belanja, atau identitas pribadi kamu ke server AI luar/pihak ketiga (seperti OpenAI GPT, Google Gemini, dll).',
                        style: TextStyle(fontSize: 11, color: Color(0xFF22543D), height: 1.4),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Semua proses pelatihan (training) dan penyimpulan (inference) model LSTM dilakukan di dalam server lokal internal PAYBAE sendiri. Hal ini meminimalkan risiko kebocoran data finansial kamu di internet secara absolut.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF22543D), height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '03.',
                title: 'Bagaimana Kami Menggunakan Informasi Kamu',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi yang dikumpulkan digunakan semata-mata untuk kepentingan internal fungsionalitas PAYBAE:',
                      style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    _buildNumberedBullet('1', 'Menghitung statistik pengeluaran mingguan/bulanan kamu pada dashboard.'),
                    const SizedBox(height: 8),
                    _buildNumberedBullet('2', 'Memberikan input sekuensial kepada model LSTM untuk memprediksi potensi keborosan pengeluaran kamu.'),
                    const SizedBox(height: 8),
                    _buildNumberedBullet('3', 'Menampilkan draf rekomendasi hemat harian yang dipersonalisasi.'),
                    const SizedBox(height: 8),
                    _buildNumberedBullet('4', 'Melacak status transaksi top-up saldo via Xendit Payment Gateway secara aman.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '04.',
                title: 'Enkripsi dan Penyimpanan Data',
                content: const Text(
                  'Semua data keuangan dilindungi menggunakan enkripsi standar industri saat transit dan saat disimpan di database. Kami membatasi akses personel terhadap server database, memastikan hanya sistem internal PAYBAE yang berhak membaca transaksi sekuensial untuk kebutuhan penyajian rekomendasi.',
                  style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              _buildSection(
                number: '05.',
                title: 'Perubahan Syarat dan Ketentuan', // This is exactly what the screenshot shows even though it's privacy policy
                content: const Text(
                  'Pengguna memiliki kendali penuh atas data mereka. Kamu berhak menghapus riwayat transaksi kamu atau meminta penutupan akun secara permanen, yang secara otomatis akan menghapus seluruh data masukan latih kamu dari sistem penyimpanan database PAYBAE.',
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
              Text('Kebijakan Privasi PAYBAE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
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
            'Di PAYBAE, perlindungan dan privasi data finansial kamu adalah prioritas utama kami. Dokumen Kebijakan Privasi ini menjelaskan jenis data transaksi yang kami kumpulkan, mekanisme pengolahan AI lokal kami, serta komitmen kami untuk menjaga data kamu tetap aman.',
            style: TextStyle(color: Colors.white, fontSize: 12, height: 1.5),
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

  Widget _buildSection({required String number, required String title, required Widget content}) {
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

  Widget _buildBulletText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6.0, right: 8.0, left: 4.0),
            child: Icon(Icons.circle, size: 6, color: Colors.black87),
          ),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.black87, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
