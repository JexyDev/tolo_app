import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tolo_app/providers/auth_providers.dart';
import 'package:tolo_app/providers/store_provider.dart';
import 'home_screen.dart';

class RegisterMerchantScreen extends StatefulWidget {
  const RegisterMerchantScreen({super.key});

  @override
  State<RegisterMerchantScreen> createState() => _RegisterMerchantScreenState();
}

class _RegisterMerchantScreenState extends State<RegisterMerchantScreen> {
  // controller buat biodata merchant
  final TextEditingController _namaLengkapController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // controller buat info toko
  final TextEditingController _namaTokoController = TextEditingController();
  final TextEditingController _alamatTokoController = TextEditingController();
  final TextEditingController _jamOperasionalController = TextEditingController(text: '08:00 - 21:00');
  
  String _kategoriToko = 'Kuliner';
  bool _obscurePassword = true;
  String? _stepError;
  bool _isProcessing = false;
  String _processingMessage = '';

  // state buat simpen file foto toko (menggunakan bytes agar kompatibel dengan Web & Mobile)
  Uint8List? _tokoImageBytes;
  String? _tokoImageName;
  final ImagePicker _picker = ImagePicker();

  // bytes gambar dummy png transparan 1x1 pixel
  final Uint8List _dummyBytes = Uint8List.fromList([
    137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 96, 64, 5, 0, 0, 2, 0, 1, 79, 169, 135, 17, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130
  ]);

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _namaTokoController.dispose();
    _alamatTokoController.dispose();
    _jamOperasionalController.dispose();
    super.dispose();
  }

  // fungsi buat milih foto dari galeri
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // kompres foto biar gampang diupload
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _tokoImageBytes = bytes;
          _tokoImageName = pickedFile.name;
          _stepError = null; // bersihin error
        });
      }
    } catch (e) {
      setState(() {
        _stepError = 'Gagal mengambil gambar: $e';
      });
    }
  }

  // alur daftar merchant: register -> login -> register toko
  Future<void> _handleRegisterMerchantFlow() async {
    // cek apakah inputan masih ada yang kosong
    if (_namaLengkapController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty ||
        _namaTokoController.text.trim().isEmpty ||
        _alamatTokoController.text.trim().isEmpty) {
      setState(() {
        _stepError = 'Harap isi semua kolom identitas secara lengkap!';
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _stepError = null;
      _processingMessage = '1. Mendaftarkan Akun Merchant Anda...';
    });

    final authProvider = context.read<AuthProviders>();
    final storeProvider = context.read<StoreProvider>();

    try {
      // step 1: register akun rolenya merchant
      bool isUserRegistered = await authProvider.register(
        _namaLengkapController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
        role: 'merchant', // role diset merchant
      );

      if (!isUserRegistered) {
        // UX Patch: Jika ternyata akun sudah sempat terbuat pada percobaan sebelumnya
        // namun pendaftaran toko sempat terputus/gagal, kita jangan langsung tolak.
        // Kita langsung coba otomatis loginkan untuk melanjutkan pendaftaran tokonya!
        final errMsg = authProvider.errorMessage ?? '';
        if (!errMsg.toLowerCase().contains('terdaftar') && 
            !errMsg.toLowerCase().contains('already') && 
            !errMsg.toLowerCase().contains('exist')) {
          setState(() {
            _isProcessing = false;
            _stepError = authProvider.errorMessage ?? 'Gagal mendaftarkan akun merchant.';
          });
          return;
        }
      }

      // step 2: login otomatis biar dapet jwt token
      setState(() {
        _processingMessage = '2. Membuka Sesi Login Merchant...';
      });

      bool isLoginSuccess = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!isLoginSuccess) {
        setState(() {
          _isProcessing = false;
          _stepError = 'Registrasi akun sukses, namun gagal masuk otomatis. Silakan login manual.';
        });
        return;
      }

      // step 3: tentuin foto toko
      setState(() {
        _processingMessage = '3. Menyiapkan Berkas Foto Toko...';
      });
      
      Uint8List uploadBytes;
      String uploadFilename;
      if (_tokoImageBytes != null) {
        uploadBytes = _tokoImageBytes!;
        uploadFilename = _tokoImageName ?? 'foto_toko.png';
      } else {
        uploadBytes = _dummyBytes;
        uploadFilename = 'placeholder_toko_default.png';
      }

      // step 4: daftarin toko ke backend
      setState(() {
        _processingMessage = '4. Mendaftarkan & Mengunggah Toko Baru Anda...';
      });

      bool isStoreRegistered = await storeProvider.registerStore(
        namaToko: _namaTokoController.text.trim(),
        alamat: _alamatTokoController.text.trim(),
        kategori: _kategoriToko,
        jamOperasional: _jamOperasionalController.text.trim(),
        fotoBytes: uploadBytes,
        filename: uploadFilename,
      );

      if (!isStoreRegistered) {
        setState(() {
          _isProcessing = false;
          _stepError = storeProvider.errorMessage ?? 'Akun terdaftar, namun gagal mendaftarkan detail toko.';
        });
        return;
      }

      // pendaftaran sukses, tampilin modal
      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        _showSuccessDialog();
      }

    } catch (e) {
      setState(() {
        _isProcessing = false;
        _stepError = 'Terjadi kesalahan sistem: $e';
      });
    }
  }

  // modal dialog kalau pendaftaran sukses
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6F2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFF4A342F),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              Text(
                'Pendaftaran Sukses!',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1B1A),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Toko ${_namaTokoController.text} dan Akun Merchant Anda telah berhasil dibuat serta dihubungkan ke backend database!',
                textAlign: TextAlign.center,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 13.5,
                  color: const Color(0xFF7A6F6D),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4E342E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context); // Tutup dialog
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                      (route) => false, // Bersihkan riwayat rute navigasi
                    );
                  },
                  child: Text(
                    'Mulai Kelola Toko',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2), // background krem aesthetic
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF4A342F)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Daftar Toko Merchant',
          style: GoogleFonts.beVietnamPro(
            color: const Color(0xFF1A1311),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // form inputan
          SingleChildScrollView(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // judul bagian biodata
                Row(
                  children: [
                    const Icon(Icons.account_circle, color: Color(0xFF755850)),
                    const SizedBox(width: 8),
                    Text(
                      '1. Identitas Akun Merchant',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4E342E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // input nama pemilik
                _buildInputField(
                  controller: _namaLengkapController,
                  hintText: 'Nama Lengkap Pemilik',
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),

                // input email pemilik
                _buildInputField(
                  controller: _emailController,
                  hintText: 'Email Pemilik',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),

                // input password
                _buildInputField(
                  controller: _passwordController,
                  hintText: 'Password Akun',
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscurePassword,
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
                ),
                const SizedBox(height: 32),

                // judul bagian info toko
                Row(
                  children: [
                    const Icon(Icons.storefront_rounded, color: Color(0xFF755850)),
                    const SizedBox(width: 8),
                    Text(
                      '2. Identitas Fisik Toko',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4E342E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // area upload foto toko
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 160,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EBE7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE3D4CD),
                        width: 1.5,
                      ),
                    ),
                    child: _tokoImageBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Stack(
                              children: [
                                // preview foto pilihan
                                Positioned.fill(
                                  child: Image.memory(
                                    _tokoImageBytes!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                // teks ubah foto
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    color: Colors.black.withOpacity(0.5),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.photo_library_rounded, color: Colors.white, size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Ketuk untuk mengubah foto toko',
                                          style: GoogleFonts.beVietnamPro(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // tombol hapus foto
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _tokoImageBytes = null;
                                        _tokoImageName = null;
                                      });
                                    },
                                    child: CircleAvatar(
                                      radius: 14,
                                      backgroundColor: Colors.black.withOpacity(0.6),
                                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 48,
                                color: Color(0xFF7A6F6D),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Pilih Foto Toko dari Galeri',
                                style: GoogleFonts.beVietnamPro(
                                  color: const Color(0xFF4E342E),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '(Opsional - Otomatis default jika dilewati)',
                                style: GoogleFonts.beVietnamPro(
                                  color: const Color(0xFF9A8E8A),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 18),

                // input nama toko
                _buildInputField(
                  controller: _namaTokoController,
                  hintText: 'Nama Toko Anda',
                  icon: Icons.store_rounded,
                ),
                const SizedBox(height: 14),

                // input alamat toko
                _buildInputField(
                  controller: _alamatTokoController,
                  hintText: 'Alamat Toko Lengkap',
                  icon: Icons.map_rounded,
                ),
                const SizedBox(height: 14),

                // dropdown kategori toko
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EBE7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE3D4CD), width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _kategoriToko,
                      isExpanded: true,
                      dropdownColor: const Color(0xFFFAF6F2),
                      style: GoogleFonts.beVietnamPro(
                        color: const Color(0xFF1E1B1A),
                        fontSize: 15,
                      ),
                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF7A6F6D)),
                      items: <String>['Kuliner', 'Sembako', 'Jasa', 'Kerajinan', 'Fashion', 'Lainnya']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _kategoriToko = newValue;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // input jam operasional
                _buildInputField(
                  controller: _jamOperasionalController,
                  hintText: 'Jam Operasional (Contoh: 08:00 - 21:00)',
                  icon: Icons.access_time_rounded,
                ),

                // notif merah kalau inputan salah
                if (_stepError != null) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.error, color: Color(0xFFC62828), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _stepError!,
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

                const SizedBox(height: 36),

                // tombol submit merchant
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4E342E), // Coklat tua persis login
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _isProcessing ? null : _handleRegisterMerchantFlow,
                    child: Text(
                      'Daftarkan Toko Sekarang',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // loading overlay pas request ke backend
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: Center(
                child: Card(
                  color: const Color(0xFFFAF6F2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  margin: const EdgeInsets.all(32),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Color(0xFF4A342F)),
                        const SizedBox(height: 24),
                        Text(
                          'Sedang Memproses',
                          style: GoogleFonts.beVietnamPro(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: const Color(0xFF1E1B1A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _processingMessage,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 13.5,
                            color: const Color(0xFF7A6F6D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // widget helper bikin textfield
  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3EBE7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3D4CD), width: 1.2),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: GoogleFonts.beVietnamPro(
          fontSize: 15,
          color: const Color(0xFF1E1B1A),
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.beVietnamPro(color: const Color(0xFF9A8E8A)),
          prefixIcon: Icon(icon, color: const Color(0xFF7A6F6D)),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
