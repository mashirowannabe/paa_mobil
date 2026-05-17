import 'package:flutter/material.dart';
import 'package:contoh_modul6/services/auth_service.dart';
import 'package:contoh_modul6/screens/auth/login_screen.dart';
import 'package:contoh_modul6/screens/auth/register_screen.dart';
import 'package:contoh_modul6/screens/car/car_list_screen.dart';
import 'package:contoh_modul6/screens/car/booking_form_screen.dart';
import 'package:contoh_modul6/screens/car/booking_history_screen.dart';
import 'package:contoh_modul6/screens/admin/admin_dashboard_screen.dart';
import 'package:contoh_modul6/models/car_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car Rental',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A1A2E),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      // Layar awal tetap menggunakan splash screen buatanmu
      home: const InitialScreen(),
      
      // Menambahkan daftar rute untuk halaman-halaman baru
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/car-list': (context) => const CarListScreen(),
        '/booking-history': (context) => const BookingHistoryScreen(),
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
      },
      
      // Menambahkan onGenerateRoute untuk menangani pengiriman data mobil
      onGenerateRoute: (settings) {
        if (settings.name == '/booking-form') {
          final car = settings.arguments as CarModel;
          return MaterialPageRoute(
            builder: (context) => BookingFormScreen(car: car),
          );
        }
        return null;
      },
    );
  }
}

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mengecek apakah user sudah memiliki token yang valid
    final isAuth = await AuthService.isLoggedIn(); // Pastikan fungsi ini ada di auth_service kamu
    
    if (mounted) {
      if (isAuth) {
        // Jika sudah login, arahkan ke halaman utama list mobil
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CarListScreen()),
        );
      } else {
        // Jika belum login, arahkan ke halaman login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF1A1A2E),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car, size: 80, color: Colors.white),
            SizedBox(height: 24),
            Text(
              'Car Rental',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Colors.orange),
          ],
        ),
      ),
    );
  }
}