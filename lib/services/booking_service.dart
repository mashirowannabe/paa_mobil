import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/booking_model.dart';

class BookingService {
  Future<Map<String, String>> _getHeaders(String token) async {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<BookingModel>> getBookings(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}'),
      headers: await _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final dynamic decodedData = json.decode(response.body);
      List<dynamic> rawList = [];

      if (decodedData is List) {
        rawList = decodedData;
      } else if (decodedData is Map<String, dynamic>) {
        if (decodedData['bookings'] is List) {
          rawList = decodedData['bookings'];
        } else if (decodedData['data'] is List) {
          rawList = decodedData['data'];
        } else if (decodedData['data'] is Map && decodedData['data']['bookings'] is List) {
          rawList = decodedData['data']['bookings'];
        }
      }
      return rawList.map((item) => BookingModel.fromJson(item as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Gagal memuat riwayat: ${response.statusCode}');
    }
  }

  Future<BookingModel> createBooking(BookingModel booking, String token) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}'),
      headers: await _getHeaders(token),
      body: json.encode(booking.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return BookingModel.fromJson(data['data']);
    } else {
      throw Exception('Gagal membuat booking: ${response.body}');
    }
  }

  Future<BookingModel> confirmBooking(String bookingId, String status, String token) async {
    String actionRoute = '';
    if (status == 'confirmed') {
      actionRoute = '/confirm';
    } else if (status == 'cancelled') {
      actionRoute = '/cancel';
    }

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId$actionRoute'),
      headers: await _getHeaders(token),
      // KITA TAMBAHKAN BODY LAGI DI SINI AGAR SERVER TIDAK ERROR 500
      body: json.encode({
        'status': status,
        'reason': 'Dibatalkan oleh Admin' 
      }),
    );

    // Kita terima response 200 (OK) atau 201 (Created)
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseBody = json.decode(response.body);
      
      if (responseBody['data'] != null && responseBody['data']['booking'] != null) {
        return BookingModel.fromJson(responseBody['data']['booking']);
      }
      return BookingModel.fromJson(responseBody['data'] ?? {});
    } else {
      throw Exception('${response.statusCode}'); // Cuma tampilkan angka errornya
    }
  }

  Future<List<BookingModel>> getAllBookingsForAdmin(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final dynamic decodedData = json.decode(response.body);
      List<dynamic> rawList = [];
      try {
        if (decodedData != null && decodedData['data'] != null) {
          if (decodedData['data']['recentBookings'] != null) {
            rawList = List.from(decodedData['data']['recentBookings']);
          }
        }
      } catch (e) {}

      List<BookingModel> parsedBookings = [];
      for (var item in rawList) {
        try { parsedBookings.add(BookingModel.fromJson(item)); } catch (e) {}
      }
      return parsedBookings;
    } else {
      throw Exception('Gagal memuat data: ${response.statusCode}');
    }
  }

  // 👇👇👇 FUNGSI DASHBOARD DENGAN ENDPOINT YANG SUDAH BENAR 👇👇👇
  Future<Map<String, dynamic>> getAdminDashboardData(String token) async {
    // PERBAIKAN: Menembak rute /api/users/stats sesuai dokumen Swagger kamu
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/users/stats'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final dynamic decodedData = json.decode(response.body);
      if (decodedData != null && decodedData['data'] != null) {
        return Map<String, dynamic>.from(decodedData['data']);
      }
      return {};
    } else {
      throw Exception('Gagal memuat data dashboard: ${response.statusCode}');
    }
  }
}