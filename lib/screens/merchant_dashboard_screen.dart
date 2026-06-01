import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';
import '../models/product_model.dart';
import '../widgets/sales_chart_widget.dart';
import 'add_edit_product_screen.dart';

class MerchantDashboardScreen extends StatefulWidget {
  const MerchantDashboardScreen({super.key});

  @override
  State<MerchantDashboardScreen> createState() => _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // load data produk & report merchant pas screen dibuka
    Future.delayed(Duration.zero, () {
      if (mounted) {
        context.read<StoreProvider>().fetchMerchantProducts();
        context.read<StoreProvider>().fetchSalesReport();
      }
    });
  }

  // popup konfirmasi hapus produk
  void _showDeleteDialog(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6F2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFE3D4CD), width: 1),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFE56A54), size: 28),
              const SizedBox(width: 10),
              Text(
                'Hapus Produk?',
                style: GoogleFonts.beVietnamPro(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4A342F),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${product.namaProduk}"? Tindakan ini tidak dapat dibatalkan.',
            style: GoogleFonts.beVietnamPro(
              color: const Color(0xFF7A6F6D),
              fontSize: 14.5,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Batal',
                style: GoogleFonts.beVietnamPro(
                  color: const Color(0xFF7A6F6D),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext); // close dialog dulu
                final success = await context.read<StoreProvider>().deleteProduct(product.id);
                if (context.mounted) {
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Produk berhasil dihapus!',
                          style: GoogleFonts.beVietnamPro(),
                        ),
                        backgroundColor: const Color(0xFF4A342F),
                      ),
                    );
                  } else {
                    final err = context.read<StoreProvider>().errorMessage;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ?? 'Gagal menghapus produk.',
                          style: GoogleFonts.beVietnamPro(),
                        ),
                        backgroundColor: Colors.red[800],
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE56A54),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Hapus',
                style: GoogleFonts.beVietnamPro(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // trigger download pdf report
  void _downloadPDF(BuildContext context, String storeName) async {
    // loading spinner modal
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6F2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFE3D4CD), width: 1),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(
                  color: Color(0xFFC68B59),
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Menghasilkan Laporan PDF...',
                style: GoogleFonts.beVietnamPro(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: const Color(0xFF4A342F),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mengambil data penjualan & merancang berkas PDF formal.',
                textAlign: TextAlign.center,
                style: GoogleFonts.beVietnamPro(
                  color: const Color(0xFF7A6F6D),
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    final path = await context.read<StoreProvider>().downloadSalesReportPDF(storeName);
    
    if (context.mounted) {
      Navigator.pop(context); // close loading
    }

    if (path != null) {
      // modal dialog sukses download
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: Color(0xFFE3D4CD), width: 1),
              ),
              title: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'Unduhan Berhasil!',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A342F),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Laporan Penjualan Anda telah berhasil disimpan ke perangkat.',
                    style: GoogleFonts.beVietnamPro(
                      color: const Color(0xFF7A6F6D),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Lokasi Penyimpanan:',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A342F),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
                    ),
                    child: SelectableText(
                      path,
                      style: GoogleFonts.beVietnamPro(
                        color: const Color(0xFFC68B59),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Petunjuk: Buka File Manager / Berkas perangkat Anda untuk melihat dokumen PDF formal ini.',
                    style: GoogleFonts.beVietnamPro(
                      color: const Color(0xFF9A8E8A),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A342F),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Selesai',
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
    } else {
      if (context.mounted) {
        final err = context.read<StoreProvider>().errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err ?? 'Gagal mengunduh laporan PDF.',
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
    final storeProvider = context.watch<StoreProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF6F2),
        appBar: AppBar(
          title: Text(
            'Kelola Toko Saya',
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
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFF4A342F)),
              onPressed: () {
                storeProvider.fetchMerchantProducts();
                storeProvider.fetchSalesReport();
              },
            ),
          ],
          bottom: TabBar(
            labelColor: const Color(0xFF4A342F),
            unselectedLabelColor: const Color(0xFF9A8E8A),
            indicatorColor: const Color(0xFFC68B59),
            indicatorWeight: 3.0,
            labelStyle: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, fontSize: 13.5),
            unselectedLabelStyle: GoogleFonts.beVietnamPro(fontWeight: FontWeight.w600, fontSize: 13.5),
            tabs: const [
              Tab(
                icon: Icon(Icons.inventory_2_rounded, size: 20),
                text: 'Katalog Produk',
              ),
              Tab(
                icon: Icon(Icons.analytics_rounded, size: 20),
                text: 'Laporan & Grafik',
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: DashboardBackgroundPainter(),
              ),
            ),
            SafeArea(
              child: TabBarView(
                children: [
                  _buildProductTab(context, storeProvider),
                  _buildReportTab(context, storeProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // tab halaman katalog produk
  Widget _buildProductTab(BuildContext context, StoreProvider storeProvider) {
    if (storeProvider.isProductLoading && storeProvider.merchantProducts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF4A342F),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: () => storeProvider.fetchMerchantProducts(),
        color: const Color(0xFF4A342F),
        backgroundColor: const Color(0xFFFAF6F2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // summary header inventori
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF4E342E),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A342F).withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.inventory_2_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rangkuman Inventori',
                            style: GoogleFonts.beVietnamPro(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${storeProvider.merchantProducts.length} Total Produk Toko',
                            style: GoogleFonts.beVietnamPro(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 16.0, bottom: 8.0),
              child: Text(
                'Katalog Produk',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1B1A),
                ),
              ),
            ),

            // list data produk merchant
            Expanded(
              child: storeProvider.merchantProducts.isEmpty
                  ? const EmptyProductsState()
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      itemCount: storeProvider.merchantProducts.length,
                      itemBuilder: (context, index) {
                        final product = storeProvider.merchantProducts[index];
                        return MerchantProductCard(
                          product: product,
                          onDelete: () => _showDeleteDialog(context, product),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditProductScreen(),
            ),
          );
          if (result == true) {
            storeProvider.fetchMerchantProducts();
          }
        },
        backgroundColor: const Color(0xFF4A342F),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Tambah Produk',
          style: GoogleFonts.beVietnamPro(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // tab halaman laporan penjualan & grafik
  Widget _buildReportTab(BuildContext context, StoreProvider storeProvider) {
    if (storeProvider.isReportLoading && storeProvider.salesReport == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF4A342F),
        ),
      );
    }

    final report = storeProvider.salesReport;
    if (report == null) {
      return RefreshIndicator(
        onRefresh: () async {
          await storeProvider.fetchSalesReport();
        },
        color: const Color(0xFF4A342F),
        child: Center(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.analytics_outlined, size: 64, color: Color(0xFF9A8E8A)),
                const SizedBox(height: 16),
                Text(
                  'Laporan Penjualan Belum Tersedia',
                  style: GoogleFonts.beVietnamPro(fontWeight: FontWeight.bold, color: const Color(0xFF4A342F)),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => storeProvider.fetchSalesReport(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A342F),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Muat Ulang'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final summary = report['summary'] ?? {};
    final storeInfo = report['store'] ?? {};
    final storeName = storeInfo['nama_toko'] ?? 'Toko Saya';
    
    final int omzetKotor = (summary['totalOmzetKotor'] as num?)?.toInt() ?? 0;
    final int komisiPlatform = (summary['totalKomisiPlatform'] as num?)?.toInt() ?? 0;
    final int pendapatanBersih = (summary['totalPendapatanBersih'] as num?)?.toInt() ?? 0;
    final int volumePenjualan = (summary['volumePenjualan'] as num?)?.toInt() ?? 0;

    final chartData = report['chartData'] as List<dynamic>? ?? [];
    final List<dynamic> transactions = report['transactions'] as List<dynamic>? ?? [];

    return RefreshIndicator(
      onRefresh: () async {
        await storeProvider.fetchSalesReport();
      },
      color: const Color(0xFF4A342F),
      backgroundColor: const Color(0xFFFAF6F2),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // summary cards baris 1
            Row(
              children: [
                Expanded(
                  child: MerchantSummaryCard(
                    title: 'Omzet Kotor',
                    value: 'Rp ${omzetKotor.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                    icon: Icons.monetization_on_rounded,
                    iconColor: const Color(0xFFC68B59),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MerchantSummaryCard(
                    title: 'Pendapatan Bersih',
                    value: 'Rp ${pendapatanBersih.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                    icon: Icons.payments_rounded,
                    iconColor: Colors.green[700]!,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // summary cards baris 2
            Row(
              children: [
                Expanded(
                  child: MerchantSummaryCard(
                    title: 'Komisi Platform',
                    value: 'Rp ${komisiPlatform.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: const Color(0xFFE56A54),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MerchantSummaryCard(
                    title: 'Volume Penjualan',
                    value: '$volumePenjualan Pcs',
                    icon: Icons.shopping_bag_rounded,
                    iconColor: const Color(0xFF4E342E),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // tombol ekspor pdf laporan
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _downloadPDF(context, storeName),
                icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
                label: Text(
                  'Unduh Laporan Penjualan (PDF)',
                  style: GoogleFonts.beVietnamPro(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A342F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  shadowColor: const Color(0xFF4A342F).withOpacity(0.3),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // widget grafik 7 hari (CustomPainter)
            SalesChartWidget(chartData: chartData),

            const SizedBox(height: 28),

            Text(
              'Riwayat Transaksi Penjualan',
              style: GoogleFonts.beVietnamPro(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E1B1A),
              ),
            ),
            const SizedBox(height: 12),

            // list riwayat transaksi sukses
            transactions.isEmpty
                ? const EmptyTransactionsState()
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      return MerchantTransactionCard(tx: tx);
                    },
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// EXTRA SUB-WIDGETS (PECAHAN WIDGET AGAR LEBIH CLEAN)
// ==========================================

// widget card produk dalam katalog
class MerchantProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onDelete;

  const MerchantProductCard({
    super.key,
    required this.product,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLowStock = product.stok <= 5;
    final bool isOutOfStock = product.stok == 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE3D4CD),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A342F).withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // line hiasan kiri
              Container(
                width: 6,
                color: const Color(0xFF4A342F),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              product.namaProduk,
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1E1B1A),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // badge penunjuk sisa stok
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isOutOfStock
                                  ? Colors.red[50]
                                  : isLowStock
                                      ? Colors.orange[50]
                                      : Colors.green[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isOutOfStock
                                    ? Colors.red[200]!
                                    : isLowStock
                                        ? Colors.orange[200]!
                                        : Colors.green[200]!,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              isOutOfStock
                                  ? 'Habis'
                                  : isLowStock
                                      ? 'Stok Limit: ${product.stok}'
                                      : 'Stok: ${product.stok}',
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isOutOfStock
                                    ? Colors.red[800]
                                    : isLowStock
                                        ? Colors.orange[800]
                                        : Colors.green[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${product.formattedHarga}',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFC68B59),
                        ),
                      ),
                      const Divider(color: Color(0xFFE3D4CD), height: 24, thickness: 0.6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddEditProductScreen(product: product),
                                ),
                              );
                              if (result == true && context.mounted) {
                                context.read<StoreProvider>().fetchMerchantProducts();
                              }
                            },
                            icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF4A342F)),
                            label: Text(
                              'Ubah',
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF4A342F),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: onDelete,
                            icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFE56A54)),
                            label: Text(
                              'Hapus',
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFE56A54),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              foregroundColor: Colors.red[50],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// widget card baris transaksi penjualan
class MerchantTransactionCard extends StatelessWidget {
  final Map<String, dynamic> tx;

  const MerchantTransactionCard({
    super.key,
    required this.tx,
  });

  @override
  Widget build(BuildContext context) {
    final product = tx['product'] ?? {};
    final buyer = tx['buyer'] ?? {};
    final productName = product['nama_produk'] ?? 'Produk Dihapus';
    final buyerName = buyer['nama_lengkap'] ?? 'Konsumen';
    
    final int qty = (tx['jumlah'] as num?)?.toInt() ?? 0;
    final int totalHarga = (tx['total_harga'] as num?)?.toInt() ?? 0;
    final int platformCommission = totalHarga >= 1000 ? 1000 : 0;
    final int netEarning = totalHarga - platformCommission;

    final String dateRaw = tx['createdAt'] ?? '';
    String dateFormatted = 'Baru saja';
    if (dateRaw.isNotEmpty) {
      try {
        final parsed = DateTime.parse(dateRaw).toLocal();
        dateFormatted = '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year.toString().substring(2)} - ${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A342F).withOpacity(0.01),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFF3EBE7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Color(0xFF4A342F),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: GoogleFonts.beVietnamPro(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B1A),
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Pembeli: $buyerName • Qty: $qty',
                  style: GoogleFonts.beVietnamPro(
                    color: const Color(0xFF7A6F6D),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateFormatted,
                  style: GoogleFonts.beVietnamPro(
                    color: const Color(0xFF9A8E8A),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Rp ${netEarning.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                style: GoogleFonts.beVietnamPro(
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Bersih (Net)',
                style: GoogleFonts.beVietnamPro(
                  color: const Color(0xFF9A8E8A),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// widget item kotak summary metrik finansial
class MerchantSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;

  const MerchantSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A342F).withOpacity(0.015),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.beVietnamPro(
              color: const Color(0xFF9A8E8A),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.beVietnamPro(
                color: const Color(0xFF1E1B1A),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// screen placeholder kalau katalog kosong
class EmptyProductsState extends StatelessWidget {
  const EmptyProductsState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28.0),
              decoration: BoxDecoration(
                color: const Color(0xFFF3EBE7),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE3D4CD), width: 1.5),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                size: 54,
                color: Color(0xFF9A8E8A),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum ada produk terdaftar',
              style: GoogleFonts.beVietnamPro(
                fontWeight: FontWeight.bold,
                fontSize: 16.5,
                color: const Color(0xFF1E1B1A),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Text(
                'Mulai daftarkan barang/produk tokomu sekarang agar pembeli dapat melihatnya.',
                textAlign: TextAlign.center,
                style: GoogleFonts.beVietnamPro(
                  color: const Color(0xFF7A6F6D),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// screen placeholder kalau belum ada transaksi
class EmptyTransactionsState extends StatelessWidget {
  const EmptyTransactionsState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
      ),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_rounded, size: 48, color: Color(0xFF9A8E8A)),
          const SizedBox(height: 12),
          Text(
            'Belum Ada Transaksi',
            style: GoogleFonts.beVietnamPro(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A342F),
              fontSize: 14.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Transaksi pembelian produk Anda akan muncul di sini secara real-time.',
            textAlign: TextAlign.center,
            style: GoogleFonts.beVietnamPro(
              color: const Color(0xFF7A6F6D),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// painter background aesthetic dasbor
class DashboardBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3EBE7).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.2), 100, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.9), 140, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
