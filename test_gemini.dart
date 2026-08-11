import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  const apiKey = 'YOUR_API_KEY_HERE'; // Ganti dengan key dari .env saat test
  const model = 'gemini-flash-latest';
  final url = 'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey';

  final requestBody = {
    'contents': [
      {
        'role': 'user',
        'parts': [{'text': 'Halo'}]
      }
    ],
  };

  print('Calling $url');
  final response = await http.post(
    Uri.parse(url),
    headers: {'Content-Type': 'application/json'},
    body: json.encode(requestBody),
  );

  print('Status: ${response.statusCode}');
  print('Body: ${response.body}');
}
