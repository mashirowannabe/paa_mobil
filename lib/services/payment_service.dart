import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class PaymentService {
  Future<Map<String, String>> _getHeaders(String token) async {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> createPayment({
    required String bookingId,
    required double amount,
    required String paymentMethod,
    required Uint8List imageBytes, // Tetap dipertahankan agar tidak mengubah UI
    required String fileName,      // Tetap dipertahankan agar tidak mengubah UI
    required String token,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}'); 
    
    final response = await http.post(
      uri,
      headers: await _getHeaders(token),
      body: json.encode({
        'bookingId': bookingId,
        'amount': amount,
        'method': 'transfer_bank', 
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return; // Sukses meluncur ke server
    } else {
      throw Exception('Server menolak: ${response.body}');
    }
  }
}