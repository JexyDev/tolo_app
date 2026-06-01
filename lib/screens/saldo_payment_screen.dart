import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_providers.dart';

class SaldoPaymentScreen extends StatefulWidget {
  const SaldoPaymentScreen({super.key});

  @override
  State<SaldoPaymentScreen> createState() => _SaldoPaymentScreenState();
}

class _SaldoPaymentScreenState extends State<SaldoPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nominalController = TextEditingController();
  String _selectedMethod = 'BCA'; // default pembayaran

  // list bank transfer & e-wallet untuk top up
  final List<Map<String, dynamic>> _paymentMethods = [
    {'code': 'BCA', 'name': 'BCA Virtual Account', 'icon': Icons.account_balance_rounded},
    {'code': 'MANDIRI', 'name': 'Mandiri Virtual Account', 'icon': Icons.account_balance_rounded},
    {'code': 'BRI', 'name': 'BRI Virtual Account', 'icon': Icons.account_balance_rounded},
    {'code': 'BNI', 'name': 'BNI Virtual Account', 'icon': Icons.account_balance_rounded},
    {'code': 'GOPAY', 'name': 'GoPay E-Wallet', 'icon': Icons.wallet_rounded},
    {'code': 'OVO', 'name': 'OVO Cash', 'icon': Icons.wallet_rounded},
  ];

  @override
  void dispose() {
    _nominalController.dispose();
    super.dispose();
  }

  // format rupiah untuk nominal di layar
  String _formatRupiah(int value) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return value.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  void _processTopUp() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProviders>();
    final String cleanNominal = _nominalController.text.replaceAll('.', '').trim();
    final int nominal = int.parse(cleanNominal);

    final success = await authProvider.topUpSaldo(nominal);

    if (mounted) {
      if (success) {
        _nominalController.clear();
        _showSuccessDialog(nominal);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.errorMessage ?? 'Gagal memproses pengisian saldo.',
              style: GoogleFonts.beVietnamPro(),
            ),
            backgroundColor: Colors.red[800],
          ),
        );
      }
    }
  }

  void _showSuccessDialog(int nominal) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: const Color(0xFFFAF6F2),
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                    size: 54,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Top Up Berhasil!',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A342F),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Saldo TOLO Pay Anda telah berhasil ditambahkan sebesar:',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    color: const Color(0xFF7A6F6D),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Rp ${_formatRupiah(nominal)}',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // tutup dialog
                      Navigator.pop(context); // kembali ke halaman profil
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A342F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Selesai',
                      style: GoogleFonts.beVietnamPro(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProviders>();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2),
      appBar: AppBar(
        title: Text(
          'TOLO Pay',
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
          // Background blobs
          Positioned.fill(
            child: CustomPaint(
              painter: SaldoBackgroundPainter(),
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
                    // KARTU TAMPILAN SALDO UTAMA
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4A342F),
                            Color(0xFF8D6E63),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4A342F).withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'TOTAL SALDO ANDA',
                                style: GoogleFonts.beVietnamPro(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFFFFA000),
                                size: 18,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Rp ${_formatRupiah(authProvider.saldo)}',
                            style: GoogleFonts.beVietnamPro(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.security_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  authProvider.role == 'merchant'
                                      ? 'Saku Keuangan Merchant TOLO'
                                      : 'Dompet Pembelian Konsumen TOLO',
                                  style: GoogleFonts.beVietnamPro(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // INPUT NOMINAL TOP UP
                    Text(
                      'Masukkan Nominal Top Up (Rp)',
                      style: GoogleFonts.beVietnamPro(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A342F),
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nominalController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        RupiahPaymentFormatter(),
                      ],
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A342F),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Masukkan jumlah saldo (Contoh: 50.000)',
                        hintStyle: GoogleFonts.beVietnamPro(
                          color: const Color(0xFF9A8E8A),
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                        prefixIcon: const Icon(Icons.add_card_rounded, color: Color(0xFF7A6F6D), size: 20),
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
                        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nominal saldo wajib diisi';
                        }
                        final clean = value.replaceAll('.', '').trim();
                        final int? parsed = int.tryParse(clean);
                        if (parsed == null || parsed <= 0) {
                          return 'Masukkan jumlah nominal yang valid';
                        }
                        if (parsed < 10000) {
                          return 'Minimal pengisian saldo adalah Rp 10.000';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // METODE PEMBAYARAN BANK
                    Text(
                      'Pilih Metode Transfer',
                      style: GoogleFonts.beVietnamPro(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A342F),
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _paymentMethods.length,
                      itemBuilder: (context, index) {
                        final method = _paymentMethods[index];
                        final bool isSelected = _selectedMethod == method['code'];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF4A342F) : const Color(0xFFE3D4CD),
                              width: isSelected ? 1.8 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF4A342F).withOpacity(0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: ListTile(
                            onTap: () {
                              setState(() {
                                _selectedMethod = method['code'];
                              });
                            },
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF3EBE7) : const Color(0xFFFAF6F2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                method['icon'],
                                color: isSelected ? const Color(0xFF4A342F) : const Color(0xFF7A6F6D),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              method['name'],
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: const Color(0xFF1E1B1A),
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.radio_button_checked_rounded,
                                    color: Color(0xFF4A342F),
                                  )
                                : const Icon(
                                    Icons.radio_button_off_rounded,
                                    color: Color(0xFFE3D4CD),
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // BUTTON ISI SALDO
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: authProvider.isLoading ? null : _processTopUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A342F),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          disabledBackgroundColor: const Color(0xFF4A342F).withOpacity(0.6),
                          elevation: 2,
                        ),
                        child: authProvider.isLoading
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
                                'Konfirmasi Isi Saldo',
                                style: GoogleFonts.beVietnamPro(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Formatter khusus Rupiah di field nominal
class RupiahPaymentFormatter extends TextInputFormatter {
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

// Background painter untuk TOLO Pay
class SaldoBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3EBE7).withOpacity(0.4)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.95, size.height * 0.05), 140, paint);
    canvas.drawCircle(Offset(size.width * -0.15, size.height * 0.7), 200, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
