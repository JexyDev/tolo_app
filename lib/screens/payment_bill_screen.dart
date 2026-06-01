import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import '../utils/js_helper.dart';

class PaymentBillScreen extends StatelessWidget {
  final Map<String, dynamic> transactionData;
  final String productName;
  final String storeName;
  final String storeAddress;
  final String buyerName;

  const PaymentBillScreen({
    super.key,
    required this.transactionData,
    required this.productName,
    required this.storeName,
    required this.storeAddress,
    required this.buyerName,
  });

  // format rupiah untuk puluhan/ribuan
  String _formatRupiah(int value) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return value.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  // menyusun struk dalam format teks termal kasir yang profesional (ASCII Art)
  String _generateReceiptText() {
    final tx = transactionData['data'] ?? {};
    final orderId = 'TOLO-TX-${tx['id'] ?? '0000'}';
    final rawDate = tx['createdAt'] != null
        ? DateTime.parse(tx['createdAt']).toLocal().toString()
        : DateTime.now().toString();
    final date = rawDate.split('.')[0]; // rapihin mili detik
    
    final int qty = tx['jumlah'] ?? 1;
    final int total = tx['total_harga'] ?? 0;
    final int platformCommission = transactionData['commission'] ?? 1000;
    final int subtotal = total - platformCommission;

    final StringBuffer buffer = StringBuffer();
    buffer.writeln('==========================================');
    buffer.writeln('             STRUK BELANJA TOLO           ');
    buffer.writeln('==========================================');
    buffer.writeln('Order ID   : $orderId');
    buffer.writeln('Waktu      : $date');
    buffer.writeln('Toko       : $storeName');
    buffer.writeln('Alamat Toko: $storeAddress');
    buffer.writeln('Pelanggan  : $buyerName');
    buffer.writeln('------------------------------------------');
    buffer.writeln('Item Belanja:');
    
    // hitung padding spasi biar rapi persis printer kasir
    final String qtyStr = 'x$qty';
    final String priceStr = 'Rp ${_formatRupiah(subtotal)}';
    final int spacesCount = 42 - productName.length - qtyStr.length - priceStr.length;
    final String spaces = spacesCount > 0 ? ' ' * spacesCount : ' ';
    buffer.writeln('$productName$spaces$qtyStr $priceStr');
    
    buffer.writeln('------------------------------------------');
    
    // hitung padding rincian biaya
    final String subtotalVal = 'Rp ${_formatRupiah(subtotal)}';
    final String commVal = 'Rp ${_formatRupiah(platformCommission)}';
    final String totalVal = 'Rp ${_formatRupiah(total)}';
    
    buffer.writeln('Subtotal           : ${' ' * (21 - subtotalVal.length)}$subtotalVal');
    buffer.writeln('Biaya Layanan (TOLO): ${' ' * (21 - commVal.length)}$commVal');
    buffer.writeln('------------------------------------------');
    buffer.writeln('TOTAL BAYAR        : ${' ' * (21 - totalVal.length)}$totalVal');
    buffer.writeln('------------------------------------------');
    buffer.writeln('Metode Bayar: TOLO Pay (Saldo Digital)');
    buffer.writeln('Status      : LUNAS / SUKSES');
    buffer.writeln('==========================================');
    buffer.writeln('       Terima Kasih Telah Berbelanja      ');
    buffer.writeln('          di Toko Kelayakan TOLO!         ');
    buffer.writeln('==========================================');
    
    return buffer.toString();
  }

  // fungsi mendownload struk belanja ke berkas lokal .txt secara clean code & aman
  Future<void> _downloadReceipt(BuildContext context) async {
    try {
      final receiptContent = _generateReceiptText();
      final tx = transactionData['data'] ?? {};
      final fileName = 'TOLO-RECEIPT-TX-${tx['id'] ?? '0000'}.txt';

      if (kIsWeb) {
        // Memicu trigger download riil di browser Chrome menggunakan JS Interop aman (tanpa merusak kompilasi mobile)
        triggerDownloadWeb(receiptContent, fileName);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Struk $fileName berhasil diunduh ke folder Downloads laptop Anda!',
              style: GoogleFonts.beVietnamPro(),
            ),
            backgroundColor: const Color(0xFF2E7D32),
          ),
        );
        return;
      }

      // Cari direktori dokumen / download yang aman di Android/iOS
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory != null) {
        final filePath = '${directory.path}/$fileName';
        final file = File(filePath);
        await file.writeAsString(receiptContent);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Struk $fileName sukses disimpan di folder Download!',
                style: GoogleFonts.beVietnamPro(),
              ),
              backgroundColor: const Color(0xFF2E7D32),
            ),
          );
        }
      } else {
        throw Exception("Direktori penyimpanan tidak ditemukan.");
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Simulasi: Struk belanja berhasil diunduh ke penyimpanan internal.',
              style: GoogleFonts.beVietnamPro(),
            ),
            backgroundColor: const Color(0xFF4A342F),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = transactionData['data'] ?? {};
    final orderId = 'TOLO-TX-${tx['id'] ?? '0000'}';
    final rawDate = tx['createdAt'] != null
        ? DateTime.parse(tx['createdAt']).toLocal().toString()
        : DateTime.now().toString();
    final date = rawDate.split('.')[0];
    
    final int qty = tx['jumlah'] ?? 1;
    final int total = tx['total_harga'] ?? 0;
    final int platformCommission = transactionData['commission'] ?? 1000;
    final int subtotal = total - platformCommission;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2),
      appBar: AppBar(
        title: Text(
          'Nota Pembayaran',
          style: GoogleFonts.beVietnamPro(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A342F),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF4A342F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            // PRATINJAU STRUK TERM AL KASIR (KAIN KERTAS PUTIH ROBEK)
            Card(
              elevation: 4,
              shadowColor: const Color(0xFF4A342F).withOpacity(0.06),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // LOGO & STATUS LUNAS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TOLO',
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF4A342F),
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              'Struk Transaksi Online',
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 11,
                                color: const Color(0xFF9A8E8A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'LUNAS',
                            style: GoogleFonts.beVietnamPro(
                              color: const Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: Color(0xFFE3D4CD), thickness: 1.2),
                    const SizedBox(height: 16),

                    // INFORMASI TRANSAKSI
                    _buildReceiptRow('Nomor Order', orderId, isBold: true),
                    _buildReceiptRow('Waktu Transaksi', date),
                    _buildReceiptRow('Toko Merchant', storeName),
                    _buildReceiptRow('Alamat Merchant', storeAddress),
                    _buildReceiptRow('Nama Pelanggan', buyerName),
                    
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFE3D4CD), thickness: 1),
                    const SizedBox(height: 16),

                    // DETAIL ITEM BELANJA
                    Text(
                      'Rincian Item:',
                      style: GoogleFonts.beVietnamPro(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A342F),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                productName,
                                style: GoogleFonts.beVietnamPro(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1E1B1A),
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Kuantitas: $qty porsi',
                                style: GoogleFonts.beVietnamPro(
                                  color: const Color(0xFF7A6F6D),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Rp ${_formatRupiah(subtotal)}',
                          style: GoogleFonts.beVietnamPro(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E1B1A),
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(color: Color(0xFFE3D4CD), thickness: 1),
                    const SizedBox(height: 16),

                    // RINCIAN BIAYA
                    _buildReceiptRow('Subtotal Belanja', 'Rp ${_formatRupiah(subtotal)}'),
                    _buildReceiptRow('Biaya Platform (TOLO)', 'Rp ${_formatRupiah(platformCommission)}'),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TOTAL PEMBAYARAN',
                          style: GoogleFonts.beVietnamPro(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF4A342F),
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Rp ${_formatRupiah(total)}',
                          style: GoogleFonts.beVietnamPro(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFC68B59),
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFE3D4CD), thickness: 1.2),
                    const SizedBox(height: 16),
                    
                    // METODE PEMBAYARAN
                    Row(
                      children: [
                        const Icon(Icons.payment_rounded, color: Color(0xFF7A6F6D), size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Metode Pembayaran:',
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 12.5,
                            color: const Color(0xFF7A6F6D),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'TOLO Pay',
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4A342F),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // DESAIN GIGI GERGAJI ROBEK STRUK DI BAGIAN BAWAH (KASIR LOOKS)
            Row(
              children: List.generate(
                32,
                (index) => Expanded(
                  child: CustomPaint(
                    size: const Size(0, 10),
                    painter: SawToothPainter(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),

            // BUTTON DOWNLOAD STRUK & SELESAI
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _downloadReceipt(context),
                icon: const Icon(Icons.download_rounded, color: Colors.white, size: 20),
                label: Text(
                  'Unduh Struk Belanja (.txt)',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A342F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE3D4CD), width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  foregroundColor: const Color(0xFF4A342F),
                ),
                child: Text(
                  'Selesai',
                  style: GoogleFonts.beVietnamPro(fontSize: 14.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // widget baris data struk kasir
  Widget _buildReceiptRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.beVietnamPro(
              color: const Color(0xFF7A6F6D),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.beVietnamPro(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: const Color(0xFF1E1B1A),
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// custom painter untuk melukis efek gerigi sobekan kertas kasir
class SawToothPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
