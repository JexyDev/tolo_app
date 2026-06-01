import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tolo_app/providers/auth_providers.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'register_merchant_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _showMockError = false; // state buat iseng nyoba tampilin error

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // dialog lupa password
  void _showForgotPasswordDialog() {
    final TextEditingController emailResetController = TextEditingController();
    String? dialogError;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Lupa Kata Sandi',
                style: GoogleFonts.beVietnamPro(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1311),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Masukkan email akun Anda untuk menerima tautan pemulihan kata sandi.',
                    style: GoogleFonts.beVietnamPro(
                      color: const Color(0xFF5A4D4A),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // input email
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EBE7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE3D4CD)),
                    ),
                    child: TextField(
                      controller: emailResetController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.beVietnamPro(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Masukkan Email Anda',
                        hintStyle: GoogleFonts.beVietnamPro(color: const Color(0xFF9A8E8A)),
                        prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF7A6F6D)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),

                  // notif merah kalau email salah
                  if (dialogError != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.error, color: Color(0xFFC62828), size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dialogError!,
                            style: GoogleFonts.beVietnamPro(
                              color: const Color(0xFFC62828),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.beVietnamPro(
                      color: const Color(0xFF7A6F6D),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E342E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final email = emailResetController.text;
                    if (email.isEmpty || !email.contains('@')) {
                      setDialogState(() {
                        dialogError = 'Alamat email tidak terdaftar atau format salah!';
                      });
                    } else {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Tautan pemulihan telah dikirim ke $email!',
                            style: GoogleFonts.beVietnamPro(),
                          ),
                          backgroundColor: Colors.green[700],
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Kirim',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProviders>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2), // background krem aesthetic
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                
                // icon bulat coklat tua
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4E342E), // Coklat tua persis gambar
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // tulisan selamat datang
                Text(
                  'Selamat Datang',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B1A),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),

                // subjudul
                Text(
                  'Temukan keaslian toko lokal di sekitarmu',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 14,
                    color: const Color(0xFF7A6F6D),
                  ),
                ),
                const SizedBox(height: 36),

                // input nomor hp atau email
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EBE7), // Background pastel soft krem
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE3D4CD), width: 1.2),
                  ),
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 15,
                      color: const Color(0xFF1E1B1A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Nomor HP atau Email',
                      hintStyle: GoogleFonts.beVietnamPro(color: const Color(0xFF9A8E8A)),
                      prefixIcon: const Icon(Icons.person, color: Color(0xFF7A6F6D)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // input password
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EBE7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE3D4CD), width: 1.2),
                  ),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 15,
                      color: const Color(0xFF1E1B1A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Kata Sandi',
                      hintStyle: GoogleFonts.beVietnamPro(color: const Color(0xFF9A8E8A)),
                      prefixIcon: const Icon(Icons.lock, color: Color(0xFF7A6F6D)),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility : Icons.visibility_off,
                          color: const Color(0xFF7A6F6D),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),

                // notif error kalau login gagal
                if (authProvider.errorMessage != null || _showMockError) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.error, color: Color(0xFFC62828), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Nomor HP atau kata sandi salah', // Notif merah persis gambar
                          style: GoogleFonts.beVietnamPro(
                            color: const Color(0xFFC62828),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // tombol lupa kata sandi
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPasswordDialog,
                    child: Text(
                      'Lupa Kata Sandi?',
                      style: GoogleFonts.beVietnamPro(
                        color: const Color(0xFF4E342E), // Coklat tua tebal
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // tombol masuk
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E342E), // Warna coklat tua sesuai gambar
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: authProvider.isLoading
                        ? null
                        : () async {
                            setState(() {
                              _showMockError = false;
                            });
                            bool sukses = await context.read<AuthProviders>().login(
                                  _emailController.text,
                                  _passwordController.text,
                                );
                            if (sukses && context.mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const HomeScreen()),
                              );
                            } else {
                              setState(() {
                                _showMockError = true;
                              });
                            }
                          },
                    child: authProvider.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'Masuk',
                            style: GoogleFonts.beVietnamPro(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // pembatas 'atau'
                Row(
                  children: [
                    const Expanded(child: Divider(color: Color(0xFFE3D4CD), thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'atau',
                        style: GoogleFonts.beVietnamPro(
                          color: const Color(0xFF9A8E8A),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFFE3D4CD), thickness: 1)),
                  ],
                ),
                const SizedBox(height: 24),

                // tombol login google
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE3D4CD)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    // Google login Mock UI
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Fitur login Google sedang dalam mode pengembangan!',
                          style: GoogleFonts.beVietnamPro(),
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF14336), // Warna Merah Google
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'G',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            fontFamily: 'Arial',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Lanjutkan dengan Google',
                        style: GoogleFonts.beVietnamPro(
                          color: const Color(0xFF1E1B1A),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // tombol login facebook
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE3D4CD)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    // Facebook login Mock UI
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Fitur login Facebook sedang dalam mode pengembangan!',
                          style: GoogleFonts.beVietnamPro(),
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1877F2), // Warna Biru Facebook
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'f',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            fontFamily: 'Arial',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Lanjutkan dengan Facebook',
                        style: GoogleFonts.beVietnamPro(
                          color: const Color(0xFF1E1B1A),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // tombol daftar akun baru
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum punya akun? ',
                      style: GoogleFonts.beVietnamPro(
                        color: const Color(0xFF7A6F6D),
                        fontSize: 14,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RegisterScreen()),
                        );
                      },
                      child: Text(
                        'Daftar Sekarang',
                        style: GoogleFonts.beVietnamPro(
                          color: const Color(0xFF4E342E),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // tombol daftar toko merchant
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterMerchantScreen()),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Daftarkan Toko Anda',
                          style: GoogleFonts.beVietnamPro(
                            color: const Color(0xFF755850),
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward,
                          color: Color(0xFF755850),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}