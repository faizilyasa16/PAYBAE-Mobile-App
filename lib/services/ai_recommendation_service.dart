import 'dart:convert';
import 'package:http/http.dart' as http;

class AIRecommendationService {
  // Ganti URL ini jika API di-deploy ke server lain (Railway, etc)
  static const String _baseUrl = 'http://localhost:8004';

  /// Memanggil endpoint /deep-recommend untuk mendapatkan rekomendasi AI
  static Future<Map<String, dynamic>> getRecommendation({
    required double monthlyIncome,
    required double balance,
    required double savingsRate,
    required int dayOfMonth,
    List<double>? transactionHistory,
    double? avgExpense7d,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'monthly_income': monthlyIncome,
        'balance': balance,
        'savings_rate': savingsRate.clamp(-1.0, 1.0),
        'day_of_month': dayOfMonth.clamp(1, 31),
      };

      if (transactionHistory != null && transactionHistory.isNotEmpty) {
        body['transaction_history'] = transactionHistory;
      }
      if (avgExpense7d != null) {
        body['avg_expense_7d'] = avgExpense7d;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/deep-recommend'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // Jika API tidak tersedia, kembalikan default
      return _defaultResponse();
    }
  }

  /// Respons default jika API belum jalan / tidak bisa dihubungi
  static Map<String, dynamic> _defaultResponse() {
    return {
      'action_id': 0,
      'action_name': 'Pertahankan pengeluaran',
      'advice': 'AI sedang offline. Jalankan API server terlebih dahulu untuk mendapatkan rekomendasi real-time.',
      'confidence': 0.0,
      'spending_pattern': 'Belum Diketahui',
      'spending_pattern_confidence': 0.0,
      'action_probabilities': {},
      'predicted_savings': {
        'per_day': 0.0,
        'for_7_days': 0.0,
        'for_30_days': 0.0,
      },
      'input_source': 'offline_default',
      'is_offline': true,
    };
  }

  /// Cek apakah API server sedang aktif
  static Future<bool> isServerRunning() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
