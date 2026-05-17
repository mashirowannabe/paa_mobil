import 'dart:typed_data'; // Untuk handle berkas di Web browser
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../services/payment_service.dart';
import '../../services/auth_service.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({Key? key}) : super(key: key);

  @override
  _BookingHistoryScreenState createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  final BookingService _bookingService = BookingService();
  final PaymentService _paymentService = PaymentService();
  
  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      String? token = await AuthService.getToken();
      if (token != null) {
        final data = await _bookingService.getBookings(token);
        setState(() { _bookings = data; });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat riwayat: $e')),
      );
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _uploadPayment(String bookingId, double amount) async {
    final ImagePicker picker = ImagePicker();
    // Membuka galeri browser/HP
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image == null) return;

    try {
      String? token = await AuthService.getToken();
      if (token == null) return;

      // JALUR TIKUS WEB: Konversi berkas pilihan menjadi bentuk Bytes Data
      final Uint8List imageBytes = await image.readAsBytes();

      // Kirim data bytes ke Service
      await _paymentService.createPayment(
        bookingId: bookingId,
        amount: amount,
        paymentMethod: 'transfer',
        imageBytes: imageBytes, 
        fileName: image.name,   
        token: token,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bukti pembayaran berhasil diunggah!')),
      );
      _fetchHistory(); // Segarkan tampilan setelah sukses
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengunggah bukti: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemesanan Saya'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? const Center(child: Text('Belum ada pesanan.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _bookings.length,
                  itemBuilder: (context, index) {
                    final booking = _bookings[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16), // Menggunakan .only agar bebas error
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  booking.bookingCode ?? 'KODE-PENDING',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Chip(
                                  label: Text(booking.status.toUpperCase()),
                                  backgroundColor: booking.status == 'confirmed' 
                                      ? Colors.green[100] 
                                      : Colors.amber[100],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Mobil: ${booking.car?.name ?? 'Memuat...'}'),
                            Text('Durasi: ${booking.totalDays} Hari'),
                            Text('Total Biaya: Rp ${booking.totalPrice.toStringAsFixed(0)}'),
                            const SizedBox(height: 12),
                            if (booking.status.toLowerCase() == 'pending')
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _uploadPayment(booking.id!, booking.totalPrice),
                                  icon: const Icon(Icons.upload_file),
                                  label: const Text('Upload Bukti Bayar'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}