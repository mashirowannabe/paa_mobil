import 'car_model.dart';
import 'user_model.dart';

class BookingModel {
  final String? id;
  final String? bookingCode;
  final UserModel? user;       
  final String? userId;      
  final CarModel? car;       
  final String? carId;       
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final double totalPrice;
  final String status;        
  final DateTime? createdAt;

  BookingModel({
    this.id,
    this.bookingCode,
    this.user,
    this.userId,
    this.car,
    this.carId,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.totalPrice,
    this.status = 'pending',
    this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'] as String?,
      bookingCode: json['bookingCode'] as String?,
      user: json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      userId: json['user'] is String ? json['user'] as String : json['userId'] as String?,
      car: json['car'] is Map<String, dynamic>
          ? CarModel.fromJson(json['car'] as Map<String, dynamic>)
          : null,
      carId: json['car'] is String ? json['car'] as String : json['carId'] as String?,
      startDate: json['startDate'] != null 
          ? DateTime.parse(json['startDate']) 
          : DateTime.now(),
      endDate: json['endDate'] != null 
          ? DateTime.parse(json['endDate']) 
          : DateTime.now(),
      totalDays: json['totalDays'] as int? ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt']) 
          : null,
    );
  }

Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'car': carId ?? car?.id, 
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      // TAMBAHKAN DUA BARIS INI UNTUK MEMENUHI SYARAT BACKEND:
      'pickupLocation': 'Kantor Rental (Ambil Sendiri)',
      'returnLocation': 'Kantor Rental (Kembalikan Sendiri)',
    };
    
    if (id != null) map['status'] = status; 
    
    return map;
  }
}