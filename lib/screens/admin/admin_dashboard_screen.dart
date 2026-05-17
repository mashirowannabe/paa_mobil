// ignore_for_file: prefer_interpolation_to_compose_strings, use_super_parameters, library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../car/car_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final BookingService _bookingService = BookingService();
  
  // KUNCI UTAMA: Kita pakai List<dynamic> untuk bypass model yang suka crash
  List<dynamic> _allBookings = []; 
  bool _isLoading = true;

  int totalUsers = 0;
  int totalCars = 0;
  int totalBookings = 0;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    setState(() { _isLoading = true; });
    try {
      String? token = await AuthService.getToken();
      if (token != null) {
        // Tarik data mentah utuh
        final data = await _bookingService.getAdminDashboardData(token);
        
        setState(() { 
          // 1. Update List Riwayat
          if (data['recentBookings'] != null) {
            _allBookings = List<dynamic>.from(data['recentBookings']);
          }
          // 2. Update Angka Statistik Nyata dari Database
          if (data['stats'] != null) {
            totalUsers = data['stats']['totalUsers'] ?? 0;
            totalCars = data['stats']['totalCars'] ?? 0;
            totalBookings = data['stats']['totalBookings'] ?? 0;
          }
        });
      }
    } catch (e) {
      print("CRASH PADA UI ADMIN: $e");
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  void _handleUpdateStatus(String bookingId, String status) async {
    try {
      String? token = await AuthService.getToken();
      if (token == null) return;

      await _bookingService.confirmBooking(bookingId, status, token);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status pemesanan berhasil diubah ke $status')),
      );
      _loadAdminData(); // Refresh list otomatis setelah klik
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard - Sewa Mobil'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.directions_car),
            tooltip: 'Menu Mobil',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CarListScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAdminData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistik Sistem',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatCard('Total User', '$totalUsers', Colors.blue),
                        _buildStatCard('Total Mobil', '$totalCars', Colors.orange),
                        _buildStatCard('Pemesanan', '$totalBookings', Colors.purple),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Riwayat Pemesanan Masuk',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    
                    _allBookings.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: Text('Belum ada pesanan mobil.'),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _allBookings.length,
                            itemBuilder: (context, index) {
                              
                              // EKSTRAK DATA LANGSUNG DARI JSON
                              final booking = _allBookings[index];
                              
                              final String kode = booking['bookingCode']?.toString() ?? 'BK-NEW';
                              final String statusRaw = booking['status']?.toString() ?? 'pending';
                              final String harga = booking['totalPrice']?.toString() ?? '0';
                              
                              // Ambil ID dengan aman (mendukung '_id' atau 'id')
                              final String id = booking['_id']?.toString() ?? booking['id']?.toString() ?? '';
                              
                              String pelanggan = 'Pelanggan';
                              if (booking['user'] is Map) {
                                pelanggan = booking['user']['name']?.toString() ?? 'Pelanggan';
                              }

                              String mobil = 'Mobil Rental';
                              if (booking['car'] is Map) {
                                mobil = booking['car']['name']?.toString() ?? 'Mobil';
                              }

                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(kode, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          Chip(
                                            label: Text(statusRaw),
                                            backgroundColor: statusRaw == 'confirmed' ? Colors.green[100] : Colors.amber[100],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text('Pelanggan: $pelanggan'),
                                      Text('Mobil: $mobil'),
                                      Text('Total Bayar: Rp $harga'),
                                      const Divider(height: 24),
                                      
                                      // TOMBOL AKSI ADMIN 
                                      if (statusRaw == 'pending')
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            OutlinedButton(
                                              onPressed: () => _handleUpdateStatus(id, 'cancelled'),
                                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                              child: const Text('Tolak'),
                                            ),
                                            const SizedBox(width: 8),
                                            ElevatedButton(
                                              onPressed: () => _handleUpdateStatus(id, 'confirmed'),
                                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                              child: const Text('Konfirmasi'),
                                            ),
                                          ],
                                        )
                                      else
                                        const Text(
                                          'Pesanan telah diproses',
                                          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                                        )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: color.withOpacity(0.3))),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[700], fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}