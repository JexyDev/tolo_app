import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tolo_app/providers/transaction_provider.dart';
import 'package:tolo_app/screens/payment_bill_screen.dart';
import '../providers/auth_providers.dart';
import '../providers/store_provider.dart';
import '../services/api_service.dart';

class StoreDetailScreen extends StatefulWidget {
  final int storeId;
  const StoreDetailScreen({super.key, required this.storeId});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _reviewKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      context.read<StoreProvider>().fetchStoreDetail(widget.storeId);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // hitung jam operasional biar ketahuan buka tutup
  bool _isStoreOpen(String jamOperasional) {
    try {
      final parts = jamOperasional.split('-');
      if (parts.length != 2) return true;
      
      final startParts = parts[0].trim().split(':');
      final endParts = parts[1].trim().split(':');
      
      final now = TimeOfDay.now();
      final start = TimeOfDay(hour: int.parse(startParts[0]), minute: int.parse(startParts[1]));
      final end = TimeOfDay(hour: int.parse(endParts[0]), minute: int.parse(endParts[1]));
      
      final double nowDouble = now.hour + now.minute / 60.0;
      final double startDouble = start.hour + start.minute / 60.0;
      final double endDouble = end.hour + end.minute / 60.0;
      
      if (startDouble <= endDouble) {
        return nowDouble >= startDouble && nowDouble <= endDouble;
      } else {
        // kalau lewat tengah malam
        return nowDouble >= startDouble || nowDouble <= endDouble;
      }
    } catch (e) {
      return true; // kalau formatnya aneh, anggap buka aja dulu
    }
  }

  // cari rata-rata bintang ulasan
  double _calculateAverageRating(List<dynamic> reviews) {
    if (reviews.isEmpty) return 4.5; // default bintang kalau review masih kosong
    double total = 0;
    for (var r in reviews) {
      total += r.rating;
    }
    return total / reviews.length;
  }

  // format rupiah untuk puluhan/ribuan/jutaan
  String _formatHarga(int value) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return value.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  // scroll otomatis pas ulasan diklik
  void _scrollToReviews() {
    final context = _reviewKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  // bottom sheet buat hubungi penjual
  void _showContactMerchantSheet(String merchantName, String storeName) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: const Color(0xFFFAF6F2),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.green, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Hubungi Penjual',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E1B1A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Terhubung langsung dengan Kak $merchantName (Pemilik $storeName) melalui layanan pesan instan.',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 13.5,
                  color: const Color(0xFF7A6F6D),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: Image.network(
                    'https://cdn-icons-png.flaticon.com/512/124/124034.png',
                    width: 24,
                    height: 24,
                    errorBuilder: (ctx, err, stack) => const Icon(Icons.phone, color: Colors.green),
                  ),
                ),
                title: Text(
                  'WhatsApp Chat Bisnis',
                  style: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
                subtitle: Text('Balasan cepat • Online', style: GoogleFonts.beVietnamPro(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF7A6F6D)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Menghubungkan ke WhatsApp Kak $merchantName...'),
                      backgroundColor: const Color(0xFF4A342F),
                    ),
                  );
                },
              ),
              const Divider(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3D4CD),
                  child: Icon(Icons.phone_in_talk_rounded, color: Color(0xFF4A342F)),
                ),
                title: Text(
                  'Panggil Telepon Langsung',
                  style: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
                subtitle: Text('Nomor GSM Mitra', style: GoogleFonts.beVietnamPro(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF7A6F6D)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Memanggil telepon Kak $merchantName...'),
                      backgroundColor: const Color(0xFF4A342F),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoreProvider>();
    final store = provider.selectedStoreDetail;

    // hitung rata-rata rating
    final double avgRating = store != null ? _calculateAverageRating(provider.reviews) : 4.5;
    // cek apakah toko buka tutup
    final bool isOpen = store != null ? _isStoreOpen(store['jam_operasional'] ?? '09:00 - 21:00') : true;
    // hitung simulasi jarak
    final double distance = store != null ? (((store['id'] as int) * 7) % 5 + 8) / 10.0 : 1.2;

    // ambil nama merchant pemilik
    final String merchantName = store != null && store['User'] != null
        ? store['User']['nama_lengkap']
        : 'Siti Rahmawati'; // fallback data nama pemilik

    // list fasilitas toko sesuai kategorinya
    final List<String> facilities = store != null
        ? (store['kategori'] == 'Kuliner'
            ? ['📶 WiFi Gratis', '🅿️ Parkir Luas', '❄️ Ruangan AC', '🚻 Toilet Bersih', '💳 QRIS/Cashless']
            : ['🅿️ Parkir Nyaman', '🚻 Toilet', '🛍️ Kantong Ramah Lingkungan', '💳 QRIS'])
        : ['📶 WiFi', '🅿️ Parkir'];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2), // background krem hangat
      body: provider.isDetailLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4A342F)))
          : store == null
              ? const Center(child: Text('Gagal memuat data toko.'))
              : Stack(
                  children: [
                    CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        // sliver app bar banner foto toko
                        SliverAppBar(
                          expandedHeight: 260,
                          pinned: true,
                          elevation: 0,
                          backgroundColor: const Color(0xFF4A342F),
                          leading: Container(
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.4),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          flexibleSpace: FlexibleSpaceBar(
                            background: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  "${ApiService.uploadsUrl}/${store['foto']}",
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => Container(
                                    color: const Color(0xFFE3D4CD),
                                    child: const Icon(Icons.store_rounded, size: 64, color: Color(0xFF4A342F)),
                                  ),
                                ),
                                // gradien overlay biar teks kebaca
                                const Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black38,
                                          Colors.transparent,
                                          Colors.black54,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // isi konten detail toko
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // nama toko & alamat
                                Text(
                                  store['nama_toko'],
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1E1B1A),
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded, color: Color(0xFFC68B59), size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        store['alamat'],
                                        style: GoogleFonts.beVietnamPro(
                                          fontSize: 13.5,
                                          color: const Color(0xFF7A6F6D),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // stats bar (rating, status, jarak)
                                Row(
                                  children: [
                                    // bintang & ulasan
                                    GestureDetector(
                                      onTap: _scrollToReviews,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFDF7F4),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: const Color(0xFFE3D4CD)),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                                            const SizedBox(width: 4),
                                            Text(
                                              avgRating.toStringAsFixed(1),
                                              style: GoogleFonts.beVietnamPro(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13.5,
                                                color: const Color(0xFF1E1B1A),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '(${provider.reviews.length} Ulasan)',
                                              style: GoogleFonts.beVietnamPro(
                                                fontSize: 11.5,
                                                color: const Color(0xFF7A6F6D),
                                                decoration: TextDecoration.underline,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),

                                    // jarak hp ke toko
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFDF7F4),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFE3D4CD)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.navigation_rounded, color: Color(0xFFC68B59), size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$distance km',
                                            style: GoogleFonts.beVietnamPro(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.5,
                                              color: const Color(0xFF1E1B1A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // status buka tutup & jam operasional
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isOpen 
                                        ? const Color(0xFFE8F5E9).withOpacity(0.6)
                                        : const Color(0xFFFFEBEE).withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isOpen ? const Color(0xFFA5D6A7) : const Color(0xFFEF9A9A),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.access_time_filled_rounded,
                                        color: isOpen ? Colors.green[800] : Colors.red[800],
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: GoogleFonts.beVietnamPro(
                                              fontSize: 13.5,
                                              color: const Color(0xFF1E1B1A),
                                            ),
                                            children: [
                                              TextSpan(
                                                text: isOpen ? 'BUKA NOW • ' : 'TUTUP NOW • ',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: isOpen ? Colors.green[800] : Colors.red[800],
                                                ),
                                              ),
                                              TextSpan(
                                                text: 'Jam operasional: ${store['jam_operasional'] ?? '08:00 - 21:00'}',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // card profil pemilik toko
                                Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF4A342F).withOpacity(0.04),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      )
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 26,
                                        backgroundColor: const Color(0xFFE3D4CD),
                                        backgroundImage: const NetworkImage(
                                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256&auto=format&fit=crop',
                                        ),
                                        child: Text(
                                          merchantName[0],
                                          style: GoogleFonts.beVietnamPro(
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF4A342F),
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              merchantName,
                                              style: GoogleFonts.beVietnamPro(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15.5,
                                                color: const Color(0xFF1E1B1A),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Pemilik Toko (Merchant Mitra)',
                                              style: GoogleFonts.beVietnamPro(
                                                fontSize: 12,
                                                color: const Color(0xFF9A8E8A),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // tombol hubungi
                                      ElevatedButton.icon(
                                        onPressed: () => _showContactMerchantSheet(merchantName, store['nama_toko']),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF4A342F),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        ),
                                        icon: const Icon(Icons.chat_rounded, size: 15),
                                        label: Text(
                                          'Hubungi',
                                          style: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 28),

                                // daftar fasilitas toko
                                Text(
                                  'Fasilitas Toko',
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1E1B1A),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: facilities.map((facility) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3EBE7),
                                        borderRadius: BorderRadius.circular(30),
                                        border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
                                      ),
                                      child: Text(
                                        facility,
                                        style: GoogleFonts.beVietnamPro(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF4A342F),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 32),

                                // cek stok & daftar produk
                                Row(
                                  children: [
                                    Text(
                                      'Menu Produk',
                                      style: GoogleFonts.beVietnamPro(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF1E1B1A),
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F5E9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check_circle, color: Colors.green, size: 12),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Cek Stok Aktif',
                                            style: GoogleFonts.beVietnamPro(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green[800],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                provider.products.isEmpty
                                    ? Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(24),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Column(
                                          children: [
                                            const Icon(Icons.restaurant_menu_rounded, color: Color(0xFF9A8E8A), size: 40),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Belum ada produk dari toko ini.',
                                              style: GoogleFonts.beVietnamPro(
                                                fontStyle: FontStyle.italic,
                                                color: const Color(0xFF7A6F6D),
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : ListView.builder(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: provider.products.length,
                                        itemBuilder: (context, index) {
                                          final product = provider.products[index];
                                          
                                          // badge status stok
                                          Color stockColor;
                                          Color stockBgColor;
                                          String stockText;
                                          if (product.stok == 0) {
                                            stockText = '🚫 Habis';
                                            stockColor = const Color(0xFFC62828);
                                            stockBgColor = const Color(0xFFFFEBEE);
                                          } else if (product.stok <= 5) {
                                            stockText = '⚠️ Sisa ${product.stok} porsi';
                                            stockColor = const Color(0xFFEF6C00);
                                            stockBgColor = const Color(0xFFFFF3E0);
                                          } else {
                                            stockText = ' Ready: ${product.stok} porsi';
                                            stockColor = const Color(0xFF2E7D32);
                                            stockBgColor = const Color(0xFFE8F5E9);
                                          }

                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 14),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(18),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF4A342F).withOpacity(0.02),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 2),
                                                )
                                              ],
                                            ),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(18),
                                              onTap: product.stok > 0
                                                  ? () {
                                                      _showCheckoutDialog(
                                                        context,
                                                        product.id,
                                                        product.namaProduk,
                                                        product.harga,
                                                      );
                                                    }
                                                  : () {
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        const SnackBar(
                                                          content: Text('Produk sedang habis, silakan tanya merchant!'),
                                                          backgroundColor: Color(0xFFC62828),
                                                        ),
                                                      );
                                                    },
                                              child: Padding(
                                                padding: const EdgeInsets.all(14.0),
                                                child: Row(
                                                  children: [
                                                    // icon dummy produk
                                                    Container(
                                                      width: 72,
                                                      height: 72,
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFF3EBE7),
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: const Icon(
                                                        Icons.fastfood_rounded,
                                                        color: Color(0xFF4A342F),
                                                        size: 28,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 14),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            product.namaProduk,
                                                            style: GoogleFonts.beVietnamPro(
                                                              fontWeight: FontWeight.bold,
                                                              fontSize: 15,
                                                              color: const Color(0xFF1E1B1A),
                                                            ),
                                                          ),
                                                          const SizedBox(height: 6),
                                                          // badge stok
                                                          Container(
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                            decoration: BoxDecoration(
                                                              color: stockBgColor,
                                                              borderRadius: BorderRadius.circular(6),
                                                            ),
                                                            child: Text(
                                                              stockText,
                                                              style: GoogleFonts.beVietnamPro(
                                                                fontSize: 10.5,
                                                                fontWeight: FontWeight.bold,
                                                                color: stockColor,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.end,
                                                      children: [
                                                        Text(
                                                          'Rp ${product.formattedHarga}',
                                                          style: GoogleFonts.beVietnamPro(
                                                            color: const Color(0xFFC68B59),
                                                            fontWeight: FontWeight.bold,
                                                            fontSize: 15,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 6),
                                                        // tombol order
                                                        Container(
                                                          padding: const EdgeInsets.all(6),
                                                          decoration: BoxDecoration(
                                                            color: product.stok > 0 
                                                                ? const Color(0xFF4A342F) 
                                                                : Colors.grey[300],
                                                            shape: BoxShape.circle,
                                                          ),
                                                          child: const Icon(
                                                            Icons.arrow_forward_rounded,
                                                            color: Colors.white,
                                                            size: 14,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                const SizedBox(height: 32),

                                // ulasan pelanggan
                                                             Container(
                                  key: _reviewKey,
                                  child: Row(
                                    children: [
                                      Text(
                                        'Ulasan Pelanggan',
                                        style: GoogleFonts.beVietnamPro(
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1E1B1A),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        children: [
                                          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                                          const SizedBox(width: 4),
                                          Text(
                                            avgRating.toStringAsFixed(1),
                                            style: GoogleFonts.beVietnamPro(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      TextButton.icon(
                                        onPressed: () => _showWriteReviewBottomSheet(context),
                                        icon: const Icon(Icons.rate_review_outlined, size: 16, color: Color(0xFF4A342F)),
                                        label: Text(
                                          'Tulis Ulasan',
                                          style: GoogleFonts.beVietnamPro(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF4A342F),
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                            side: const BorderSide(color: Color(0xFFE3D4CD)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                provider.reviews.isEmpty
                                    ? Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(24),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Column(
                                          children: [
                                            const Icon(Icons.rate_review_rounded, color: Color(0xFF9A8E8A), size: 36),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Toko ini belum memiliki ulasan belanja.',
                                              style: GoogleFonts.beVietnamPro(
                                                fontStyle: FontStyle.italic,
                                                color: const Color(0xFF7A6F6D),
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : ListView.builder(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: provider.reviews.length,
                                        itemBuilder: (context, index) {
                                          final review = provider.reviews[index];
                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 14),
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF4A342F).withOpacity(0.01),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 1),
                                                )
                                              ],
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 16,
                                                      backgroundColor: const Color(0xFFF3EBE7),
                                                      child: Text(
                                                        review.namaPengulas[0],
                                                        style: GoogleFonts.beVietnamPro(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.bold,
                                                          color: const Color(0xFF4A342F),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        review.namaPengulas,
                                                        style: GoogleFonts.beVietnamPro(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 13.5,
                                                          color: const Color(0xFF1E1B1A),
                                                        ),
                                                      ),
                                                    ),
                                                    Row(
                                                      children: List.generate(
                                                        5,
                                                        (i) => Icon(
                                                          Icons.star_rounded,
                                                          color: i < review.rating ? Colors.amber : Colors.grey[300],
                                                          size: 14,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  review.komentar,
                                                  style: GoogleFonts.beVietnamPro(
                                                    color: const Color(0xFF4E4745),
                                                    fontSize: 13,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }

  // bottom sheet pembayaran TOLO Pay
  void _showCheckoutDialog(
    BuildContext context,
    int productId,
    String namaProduk,
    int hargaSatuan,
  ) {
    int jumlahBeli = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFAF6F2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final txProvider = context.watch<TransactionProvider>();
            int totalBayar = hargaSatuan * jumlahBeli;

            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 30,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3D4CD),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Konfirmasi TOLO Pay',
                    style: GoogleFonts.beVietnamPro(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E1B1A)),
                  ),
                  const Divider(height: 24, color: Color(0xFFE3D4CD)),
                  Text(
                    namaProduk,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A342F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatHarga(hargaSatuan)} / porsi',
                    style: GoogleFonts.beVietnamPro(color: const Color(0xFF7A6F6D), fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // atur jumlah beli
                  Row(
                    children: [
                      Text(
                        'Jumlah Beli:',
                        style: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, color: const Color(0xFF1E1B1A), fontSize: 14),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: jumlahBeli > 1
                            ? () => setModalState(() => jumlahBeli--)
                            : null,
                        icon: const Icon(
                          Icons.remove_circle_outline_rounded,
                          color: Color(0xFF4A342F),
                        ),
                      ),
                      Text(
                        '$jumlahBeli',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E1B1A),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setModalState(() => jumlahBeli++),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: Color(0xFF4A342F),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFE3D4CD)),

                  // hitung total bayar
                  Row(
                    children: [
                      Text(
                        'Total Pembayaran:',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF7A6F6D),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Rp ${_formatHarga(totalBayar)}',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFC68B59),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (txProvider.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Color(0xFFC62828), size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              txProvider.errorMessage!,
                              style: GoogleFonts.beVietnamPro(color: const Color(0xFFC62828), fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // tombol bayar sekarang
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A342F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: txProvider.isLoading
                          ? null
                          : () async {
                              final txResult = await context
                                  .read<TransactionProvider>()
                                  .processPayment(productId, jumlahBeli);

                              if (txResult != null && context.mounted) {
                                Navigator.pop(context); // tutup bottom sheet konfirmasi
                                txProvider.clearMessages();

                                // Refresh detail toko untuk memperbarui stok & refresh profil saldo user
                                context.read<StoreProvider>().fetchStoreDetail(widget.storeId);
                                final store = context.read<StoreProvider>().selectedStoreDetail;
                                context.read<AuthProviders>().fetchUserProfile();

                                // Pindah ke layar Struk Pembayaran Kasir TOLO
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PaymentBillScreen(
                                      transactionData: txResult,
                                      productName: namaProduk,
                                      storeName: store?['nama_toko'] ?? 'Toko TOLO',
                                      storeAddress: store?['alamat'] ?? 'Alamat Toko',
                                      buyerName: context.read<AuthProviders>().namaLengkap ?? 'Konsumen TOLO',
                                    ),
                                  ),
                                );
                              }
                            },
                      child: txProvider.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'BAYAR SEKARANG',
                              style: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, fontSize: 14.5),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).then(
      (_) => context.read<TransactionProvider>().clearMessages(),
    );
  }

  void _showWriteReviewBottomSheet(BuildContext context) {
    int selectedRating = 5;
    final TextEditingController komentarController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter sheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFAF6F2),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 24,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3D4CD),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Berikan Ulasan Anda',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: const Color(0xFF4A342F),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bagikan pengalaman belanja Anda di toko ini.',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 13,
                      color: const Color(0xFF7A6F6D),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Star Rating Selector
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final starValue = index + 1;
                        return IconButton(
                          onPressed: () {
                            sheetState(() {
                              selectedRating = starValue;
                            });
                          },
                          icon: Icon(
                            selectedRating >= starValue
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 40,
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Comment Input
                  Text(
                    'Tulis Komentar (Opsional)',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: const Color(0xFF4A342F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE3D4CD), width: 1.2),
                    ),
                    child: TextField(
                      controller: komentarController,
                      maxLines: 3,
                      style: GoogleFonts.beVietnamPro(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Ketik ulasan Anda di sini...',
                        hintStyle: GoogleFonts.beVietnamPro(color: const Color(0xFF9A8E8A)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context); // Close bottom sheet
                        final storeProvider = context.read<StoreProvider>();
                        
                        final success = await storeProvider.addStoreReview(
                          storeId: widget.storeId,
                          rating: selectedRating,
                          komentar: komentarController.text.trim(),
                        );
                        
                        if (context.mounted) {
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Terima kasih! Ulasan Anda berhasil ditambahkan.',
                                  style: GoogleFonts.beVietnamPro(),
                                ),
                                backgroundColor: const Color(0xFF4A342F),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  storeProvider.errorMessage ?? 'Gagal menambahkan ulasan.',
                                  style: GoogleFonts.beVietnamPro(),
                                ),
                                backgroundColor: Colors.red[800],
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A342F),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Kirim Ulasan',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
