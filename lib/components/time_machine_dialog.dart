import 'package:flutter/material.dart';

class TimeMachineDialog extends StatefulWidget {
  const TimeMachineDialog({super.key});

  @override
  State<TimeMachineDialog> createState() => _TimeMachineDialogState();
}

class _TimeMachineDialogState extends State<TimeMachineDialog> {
  bool isSimulated = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.blue.shade100, shape: BoxShape.circle),
                      child: const Icon(Icons.access_time, color: Colors.blue, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text('Time Matchine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Masukkan harga barang yang ingin kamu beli hari ini. AI UrBae akan memprediksi dampaknya ke keuanganmu.',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Text('Rp', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        border: InputBorder.none, 
                        hintText: 'Misal: 15.000', 
                        hintStyle: TextStyle(fontSize: 14, color: Colors.black26, fontWeight: FontWeight.normal)
                      ),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (!isSimulated)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isSimulated = true;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E48C9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simulasikan Dampaknya', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              )
            else ...[
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E48C9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Dampak yang dihasilkan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Jika Tidak Beli', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        SizedBox(height: 4),
                        Text('Rp 4.559.003', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF2E48C9))),
                      ],
                    ),
                    const Icon(Icons.arrow_forward, color: Colors.grey, size: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: const [
                        Text('Jika Beli', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.trending_down, color: Colors.red, size: 12),
                            SizedBox(width: 4),
                            Text('Rp 4.544.003', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade100)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Analisis UrBae:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.blue)),
                          SizedBox(height: 4),
                          Text('Pengeluaran ini masih dalam batas wajar, pastikan barang ini adalah kebutuhan yang bermanfaat.', style: TextStyle(fontSize: 10, color: Colors.blue)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade100)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.trending_down, color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Dampak Tabungan:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.red)),
                          SizedBox(height: 4),
                          Text('Rasio tabunganmu akan turun menjadi 0.33%.', style: TextStyle(fontSize: 10, color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
