// Import library material design Flutter dan halaman home
import 'package:flutter/material.dart';
//import 'package:flutter_application_2/Login_page.dart'; //sesuaikan dengan nama project kalian
// ignore: depend_on_referenced_packages
import 'home_screen.dart';
// LoginPage adalah StatefulWidget karena membutuhkan state management
// untuk form input dan toggle visibility password

// Widget utama untuk halaman login.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

// State untuk widget LoginPage.
class _LoginPageState extends State<LoginPage> {
  // GlobalKey untuk validasi form.
  final _formKey = GlobalKey<FormState>();

  // Controller untuk mengelola teks di input field.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // State untuk mengontrol visibilitas password.
  bool _isObscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Fungsi untuk menangani aksi login.
  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      // Logic login akan ditaruh di sini
      // Misalnya, memanggil API autentikasi

      // Untuk demo, kita langsung navigasi ke HomePage.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Scaffold tidak memiliki AppBar agar tampilan lebih bersih.
      body: Container(
        // Desain gradien latar belakang yang lebih kalem.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE0F7FA), // Light Cyan
              Color(0xFFB3E5FC), // Light Blue
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo dan animasi Hero.
                const Hero(
                  tag: 'logo',
                  child: Icon(
                    Icons.note_add_outlined,
                    size: 100,
                    color: Color(0xFF0288D1), // Deep Sky Blue
                  ),
                ),
                const SizedBox(height: 24),
                // Judul yang lebih menarik.
                const Text(
                  'Selamat Datang Kembali!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1), // Dark Blue
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Silakan masuk untuk melanjutkan',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 40),
                // Card untuk form login.
                Card(
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize
                            .min, // Agar column tidak memenuhi tinggi Card
                        children: [
                          // Text field untuk email.
                          TextFormField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              hintText: 'user@example.com',
                              prefixIcon: const Icon(Icons.email,
                                  color: Color(0xFF0288D1)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor:
                                  const Color(0xFFF1F8E9), // Light Greenish
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Mohon masukkan email Anda';
                              }
                              if (!value.contains('@')) {
                                return 'Email tidak valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          // Text field untuk password.
                          TextFormField(
                            controller: _passwordController,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock,
                                  color: Color(0xFF0288D1)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor:
                                  const Color(0xFFF1F8E9), // Light Greenish
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isObscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.black54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isObscure = !_isObscure;
                                  });
                                },
                              ),
                            ),
                            obscureText: _isObscure,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Mohon masukkan password Anda';
                              }
                              if (value.length < 6) {
                                return 'Password minimal 6 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          // Tombol "Forgot Password?".
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {},
                              child: const Text(
                                'Lupa Password?',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Tombol login yang lebih stylish.
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF0277BD), // Darker Blue
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 8,
                                shadowColor: Colors.black45,
                              ),
                              onPressed: _handleLogin,
                              child: const Text(
                                'LOGIN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Tombol sign up
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    "Belum punya akun? Daftar",
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
