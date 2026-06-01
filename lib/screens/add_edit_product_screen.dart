
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/store_provider.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;

  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _hargaController;
  late TextEditingController _stokController;

  String _formatRupiah(int value) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return value.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.product?.namaProduk ?? '');
    _hargaController = TextEditingController(
        text: widget.product != null ? _formatRupiah(widget.product!.harga) : '');
    _stokController = TextEditingController(
        text: widget.product != null ? widget.product!.stok.toString() : '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final storeProvider = context.read<StoreProvider>();
    final String nama = _namaController.text.trim();
    final String hargaClean = _hargaController.text.replaceAll('.', '').trim();
    final int harga = int.parse(hargaClean);
    final int stok = int.parse(_stokController.text.trim());

    bool success;
    if (widget.product == null) {
      success = await storeProvider.addProduct(
        namaProduk: nama,
        harga: harga,
        stok: stok,
      );
    } else {
      success = await storeProvider.updateProduct(
        id: widget.product!.id,
        namaProduk: nama,
        harga: harga,
        stok: stok,
      );
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.product == null
                  ? 'Produk berhasil ditambahkan!'
                  : 'Produk berhasil diperbarui!',
              style: GoogleFonts.beVietnamPro(),
            ),
            backgroundColor: const Color(0xFF4A342F),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              storeProvider.errorMessage ?? 'Terjadi kesalahan.',
              style: GoogleFonts.beVietnamPro(),
            ),
            backgroundColor: Colors.red[800],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.product != null;
    final storeProvider = context.watch<StoreProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2),
      appBar: AppBar(
        title: Text(
          isEdit ? 'Ubah Produk' : 'Tambah Produk Baru',
          style: GoogleFonts.beVietnamPro(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A342F),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF4A342F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Background Painter
          Positioned.fill(
            child: CustomPaint(
              painter: FormBackgroundPainter(),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEdit
                          ? 'Perbarui detail produk toko Anda.'
                          : 'Lengkapi formulir untuk menambahkan produk baru.',
                      style: GoogleFonts.beVietnamPro(
                        color: const Color(0xFF7A6F6D),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Input Nama Produk
                    _buildFieldTitle('Nama Produk'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _namaController,
                      style: GoogleFonts.beVietnamPro(fontSize: 14.5),
                      decoration: _buildInputDecoration(
                        'Masukkan nama produk',
                        Icons.shopping_bag_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama produk tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Input Harga
                    _buildFieldTitle('Harga Produk (Rp)'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _hargaController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        RupiahInputFormatter(),
                      ],
                      style: GoogleFonts.beVietnamPro(fontSize: 14.5),
                      decoration: _buildInputDecoration(
                        'Masukkan harga produk',
                        Icons.payments_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Harga tidak boleh kosong';
                        }
                        final cleanValue = value.replaceAll('.', '').trim();
                        if (int.tryParse(cleanValue) == null || int.parse(cleanValue) < 0) {
                          return 'Harga harus berupa angka positif';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Input Stok
                    _buildFieldTitle('Stok Produk'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _stokController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.beVietnamPro(fontSize: 14.5),
                      decoration: _buildInputDecoration(
                        'Masukkan jumlah stok',
                        Icons.inventory_2_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Stok tidak boleh kosong';
                        }
                        if (int.tryParse(value) == null || int.parse(value) < 0) {
                          return 'Stok harus berupa angka positif';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 48),

                    // Button Simpan
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: storeProvider.isProductLoading ? null : _saveProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A342F),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xFF4A342F).withOpacity(0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        child: storeProvider.isProductLoading
                            ? const Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                              )
                            : Text(
                                isEdit ? 'Simpan Perubahan' : 'Tambah Produk',
                                style: GoogleFonts.beVietnamPro(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.beVietnamPro(
        fontWeight: FontWeight.bold,
        color: const Color(0xFF4A342F),
        fontSize: 14.5,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hintText, IconData icon) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.beVietnamPro(
        color: const Color(0xFF9A8E8A),
        fontSize: 14,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFF7A6F6D), size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE3D4CD), width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE3D4CD), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF4A342F), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red[300]!, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red[800]!, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }
}

// Background painter for a gorgeous premium touch matching Tolo's aesthetic
class FormBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3EBE7).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // Draw beautiful decorative blob/circle in the background
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.1), 120, paint);
    canvas.drawCircle(Offset(size.width * -0.1, size.height * 0.85), 180, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Formatter khusus Rupiah dengan pemisah ribuan titik (.) secara real-time
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Hanya izinkan digit angka
    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final double value = double.parse(cleanText);
    final String formattedText = _formatNumberWithThousandSeparator(value.toInt());

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }

  String _formatNumberWithThousandSeparator(int value) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return value.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }
}
