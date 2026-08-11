import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MidtransService {
  // TODO: MASUKKAN SERVER KEY MIDTRANS ANDA DI SINI.
  // Pastikan untuk menggunakan Server Key Sandbox saat testing,
  // dan Server Key Production saat aplikasi sudah rilis.
  static String get serverKey => dotenv.env['MIDTRANS_SERVER_KEY'] ?? '';
  
  // Endpoint URL (Gunakan https://app.sandbox.midtrans.com/snap/v1/transactions untuk Sandbox)
  static const String apiUrl = 'https://app.sandbox.midtrans.com/snap/v1/transactions';

  static Future<String?> createTransaction(String orderId, int grossAmount) async {
    try {
      final String basicAuth = 'Basic ${base64Encode(utf8.encode('$serverKey:'))}';

      final Map<String, dynamic> body = {
        'transaction_details': {
          'order_id': orderId,
          'gross_amount': grossAmount,
        },
        // Batasi metode pembayaran hanya untuk e-wallet dan m-banking tertentu (VA)
        'enabled_payments': [
          'gopay',
          'shopeepay',
          'bca_va',
          'bni_va',
          'bri_va',
          'mandiri_va',
          'permata_va'
        ],
      };

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['redirect_url']; // URL Halaman Pembayaran Snap
      } else {
        throw Exception('Midtrans Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Exception during Midtrans transaction: $e');
      throw Exception(e.toString());
    }
  }

  static Future<String> checkTransactionStatus(String orderId) async {
    try {
      final String basicAuth = 'Basic ${base64Encode(utf8.encode('$serverKey:'))}';
      
      // Gunakan api.sandbox.midtrans.com untuk sandbox, atau api.midtrans.com untuk production
      String statusApiUrl = apiUrl.contains('sandbox') 
          ? 'https://api.sandbox.midtrans.com/v2/$orderId/status'
          : 'https://api.midtrans.com/v2/$orderId/status';

      final response = await http.get(
        Uri.parse(statusApiUrl),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['transaction_status'] ?? 'pending';
      } else if (response.statusCode == 404) {
        // Jika 404 berarti belum ada transaksi (atau belum terbuat di Midtrans)
        return 'not_found';
      } else {
        throw Exception('Gagal mengecek status: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception during check status: $e');
      throw Exception(e.toString());
    }
  }
}
