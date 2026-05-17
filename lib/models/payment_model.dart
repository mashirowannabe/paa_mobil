import 'booking_model.dart';

class PaymentModel {
  final String? id;
  final BookingModel? booking; // Relasi ke objek Booking jika dikembalikan utuh
  final String? bookingId;     // ID booking untuk request body
  final double amount;
  final String paymentMethod;  // 'transfer', 'cash', dll.
  final String? proofOfPayment; // URL gambar bukti pembayaran dari server
  final String status;         // 'pending', 'verified', 'rejected'
  final DateTime? paymentDate;

  PaymentModel({
    this.id,
    this.booking,
    this.bookingId,
    required this.amount,
    required this.paymentMethod,
    this.proofOfPayment,
    this.status = 'pending',
    this.paymentDate,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id'] as String?,
      booking: json['booking'] is Map<String, dynamic>
          ? BookingModel.fromJson(json['booking'] as Map<String, dynamic>)
          : null,
      bookingId: json['booking'] is String ? json['booking'] as String : json['bookingId'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['paymentMethod'] as String? ?? 'transfer',
      proofOfPayment: json['proofOfPayment'] as String?,
      status: json['status'] as String? ?? 'pending',
      paymentDate: json['paymentDate'] != null 
          ? DateTime.tryParse(json['paymentDate']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'amount': amount,
      'paymentMethod': paymentMethod,
    };
    if (bookingId != null) map['bookingId'] = bookingId;
    return map;
  }
}