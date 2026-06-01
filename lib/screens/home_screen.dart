import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tolo_app/screens/store_detail_screen.dart';
import 'package:tolo_app/screens/login_screen.dart';
import 'package:tolo_app/screens/merchant_dashboard_screen.dart';
import 'package:tolo_app/screens/saldo_payment_screen.dart';
import '../providers/store_provider.dart';
import '../providers/auth_providers.dart';
import '../services/api_service.dart';
import '../widgets/tolo_ai_chat_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0; // 0: Beranda, 1: Eksplorasi, 2: Favorit, 3: Profil
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  String _formatRupiah(int value) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return value.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  @override
  void initState() {
    super.initState();
    // panggil API otomatis pas halaman pertama kali dibuka
    Future.delayed(Duration.zero, () {
      if (mounted) {
        context.read<StoreProvider>().fetchAllStores();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // list kategori statis biar mirip mockup
  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Kuliner',
      'icon': Icons.restaurant_rounded,
      'color': const Color(0xFF4A342F),
    },
    {
      'name': 'Sembako',
      'icon': Icons.shopping_bag_rounded,
      'color': const Color(0xFF4A342F),
    },
    {
      'name': 'Jasa',
      'icon': Icons.handyman_rounded,
      'color': const Color(0xFF4A342F),
    },
    {
      'name': 'Kerajinan',
      'icon': Icons.palette_rounded,
      'color': const Color(0xFF4A342F),
    },
  ];

  // modal sheet buat chat bot AI TOLO
  void _showAISearchDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const ToloAIChatSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final storeProvider = context.watch<StoreProvider>();
    final authProvider = context.watch<AuthProviders>();

    final searchQuery = _searchController.text.trim().toLowerCase();

    // ambil data toko real dari database backend
    final List<Map<String, dynamic>> displayedStores = [];

    int storeIndex = 0;
    for (var store in storeProvider.stores) {
      // filter pencarian teks lokal real-time
      if (searchQuery.isNotEmpty &&
          !store.namaToko.toLowerCase().contains(searchQuery) &&
          !store.alamat.toLowerCase().contains(searchQuery) &&
          !store.kategori.toLowerCase().contains(searchQuery)) {
        storeIndex++;
        continue;
      }

      // filter kategori kalau ada yang dipilih
      if (_selectedCategory != null &&
          store.kategori.toLowerCase() != _selectedCategory!.toLowerCase()) {
        storeIndex++;
        continue;
      }

      // kasih warna dinamis biar keliatan premium
      final List<Color> bgColors = [
        const Color(0xFF1E3A3A), // Dark slate/teal
        const Color(0xFFE56A54), // Warm orange/red
        const Color(0xFF5A4945), // Default premium brown
        const Color(0xFF2E7D32), // Forest green
        const Color(0xFF1565C0), // Royal blue
      ];
      final Color dynamicBgColor = bgColors[storeIndex % bgColors.length];

      // hitung grade toko biar dinamis, nanti diganti sesuai rating
      final List<String> grades = ['Grade A', 'Grade B', 'Grade C'];
      final String dynamicGrade = grades[storeIndex % grades.length];

      displayedStores.add({
        'isMock': false,
        'realStore': store,
        'id': store.id,
        'nama_toko': store.namaToko,
        'kategori': store.kategori,
        'alamat': store.alamat,
        'jarak':
            '${(1.0 + (storeIndex * 0.3)).toStringAsFixed(1)} km', // Simulasi jarak dinamis
        'rating': store.ratingAvg.toStringAsFixed(1),
        'ulasan': store.ulasanCount > 0 ? '${store.ulasanCount} ulasan' : 'Belum ada ulasan',
        'grade': dynamicGrade,
        'bgColor': dynamicBgColor,
      });
      storeIndex++;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2), // latar krem hangat buat seluruh app
      body: Stack(
        children: [
          // gambar background lingkaran estetik biar mirip halaman onboarding
          Positioned.fill(child: CustomPaint(painter: CircleGridPainter())),

          // pindah tab body pas menunya di-klik
          _currentTab == 3
              ? _buildProfileScreen(authProvider)
              : _currentTab == 1
              ? _buildPlaceholderScreen('Eksplorasi')
              : _currentTab == 2
              ? _buildPlaceholderScreen('Favorit')
              : _buildBerandaScreen(displayedStores),
        ],
      ),
      // nav bar bawah dengan tombol AI di tengah
      bottomNavigationBar: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A342F).withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            // tab beranda utama toko
            Expanded(
              child: Center(
                child: _buildNavItem(0, Icons.home_rounded, 'Beranda'),
              ),
            ),
            // 2. Tab Eksplorasi
            Expanded(
              child: Center(
                child: _buildNavItem(1, Icons.explore_rounded, 'Eksplorasi'),
              ),
            ),

            // tombol bulat AI Tolo di tengah
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _showAISearchDialog,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: const BoxDecoration(
                          color: Color(0xFF4E342E), // Coklat gelap premium
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF4E342E),
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded, // Sparkling Sparkles icon
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      Text(
                        'AI Tolo',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4E342E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Tab Favorit
            Expanded(
              child: Center(
                child: _buildNavItem(2, Icons.favorite_rounded, 'Favorit'),
              ),
            ),
            // 5. Tab Profil
            Expanded(
              child: Center(
                child: _buildNavItem(3, Icons.person_rounded, 'Profil'),
              ),
            ),
          ],
        ),
      ),
      // tombol melayang buat kelola toko khusus merchant (hanya tampil di tab beranda)
      floatingActionButton: (authProvider.role == 'merchant' && _currentTab == 0)
          ? Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MerchantDashboardScreen(),
                    ),
                  );
                },
                backgroundColor: const Color(0xFF4A342F),
                icon: const Icon(Icons.storefront_rounded, color: Colors.white),
                label: Text(
                  'Kelola Toko',
                  style: GoogleFonts.beVietnamPro(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  // beranda utama buat nampilin list toko
  Widget _buildBerandaScreen(List<Map<String, dynamic>> displayedStores) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<StoreProvider>().fetchAllStores(),
        color: const Color(0xFF4A342F),
        backgroundColor: const Color(0xFFFAF6F2),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header atas: logo TOLO sama icon lonceng
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'TOLO',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF4A342F),
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFFFFA000),
                        size: 18,
                      ),
                    ],
                  ),
                  // Notifikasi Bell
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF4A342F),
                          size: 28,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Tidak ada notifikasi baru saat ini.',
                                style: GoogleFonts.beVietnamPro(),
                              ),
                              backgroundColor: const Color(0xFF4A342F),
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // kolom cari toko pake AI
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A342F).withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  onSubmitted: (value) {
                    _showAISearchDialog();
                  },
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 14.5,
                    color: const Color(0xFF1E1B1A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari toko atau produk lokal...',
                    hintStyle: GoogleFonts.beVietnamPro(
                      color: const Color(0xFF9A8E8A),
                    ),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFFFA000),
                            size: 18,
                          ),
                          SizedBox(width: 4),
                        ],
                      ),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, color: Color(0xFF7A6F6D)),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : const Icon(
                            Icons.my_location_rounded,
                            color: Color(0xFF7A6F6D),
                          ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // banner promo toko baru terdekat
              Container(
                width: double.infinity,
                height: 160,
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
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF6F2).withOpacity(0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'BARU',
                              style: GoogleFonts.beVietnamPro(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Toko Baru di\nSekitarmu',
                            style: GoogleFonts.beVietnamPro(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Temukan harta karun lokal.',
                            style: GoogleFonts.beVietnamPro(
                              color: const Color(0xFFFAF6F2).withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 16,
                      bottom: 0,
                      top: 0,
                      child: Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuDhygyHEGxGfuWVaQot3txqIAYaeswaHHX6ltn9Zb7-75rwdeQ_QdVuHdjcKjcYLlkr_MGJ_IV40xrbildtR4XpTBfJ1EsiumjxUQ9TzNcdrvym3GX04vBr885KD3A5MH5ZECTlUUe1hX6fFrIgYUrgvpKgnCr77IuDIeTldN7XC3lVX3UA8TeUSoShRXbv96NOK1UyjmOUTxERbMEW0UEnrFi9j39LiIpckbaNz0Twb7JepJfLJ0fHmV3HwaW7Bhyp_81p3ecOlw',
                            width: 125,
                            height: 115,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 125,
                                height: 115,
                                color: const Color(0xFF4A342F),
                                child: const Icon(
                                  Icons.broken_image_rounded,
                                  color: Color(0xFFFAF6F2),
                                  size: 32,
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: 125,
                                height: 115,
                                color: const Color(0xFFFAF6F2).withOpacity(0.2),
                                child: const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4A342F)),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // chips pilihan kategori horizontal
              Text(
                'Kategori Discovery',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1B1A),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final bool isSel = _selectedCategory == cat['name'];
                    return Container(
                      margin: const EdgeInsets.only(right: 10),
                      child: FilterChip(
                        selected: isSel,
                        showCheckmark: false,
                        avatar: Icon(
                          cat['icon'],
                          size: 16,
                          color: isSel
                              ? Colors.white
                              : const Color(0xFF4A342F),
                        ),
                        label: Text(cat['name']),
                        labelStyle: GoogleFonts.beVietnamPro(
                          fontSize: 12.5,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.w600,
                          color: isSel ? Colors.white : const Color(0xFF4A342F),
                        ),
                        selectedColor: const Color(0xFF4A342F),
                        checkmarkColor: Colors.white,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: Color(0xFFE3D4CD),
                            width: 0.8,
                          ),
                        ),
                        onSelected: (bool selected) {
                          setState(() {
                            if (selected) {
                              _selectedCategory = cat['name'];
                            } else {
                              _selectedCategory = null;
                            }
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),

              // list toko terdekat hasil fetch backend
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Toko Terdekat Untukmu',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E1B1A),
                    ),
                  ),
                  if (_selectedCategory != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = null;
                        });
                      },
                      child: Text(
                        'Bersihkan Filter',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 12.5,
                          color: const Color(0xFFC68B59),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              context.watch<StoreProvider>().isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(
                          color: Color(0xFF4A342F),
                        ),
                      ),
                    )
                  : displayedStores.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 40,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE3D4CD)),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.storefront_rounded,
                            size: 48,
                            color: Color(0xFF9A8E8A),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada toko yang cocok',
                            style: GoogleFonts.beVietnamPro(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E1B1A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Silakan bersihkan filter atau periksa server database.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.beVietnamPro(
                              color: const Color(0xFF7A6F6D),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayedStores.length,
                      itemBuilder: (context, index) {
                        final item = displayedStores[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                            side: const BorderSide(
                              color: Color(0xFFE3D4CD),
                              width: 0.8,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      StoreDetailScreen(storeId: item['id']),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Row(
                                children: [
                                  // foto bulat di sebelah kiri
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: item['bgColor'],
                                      shape: BoxShape.circle,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(30),
                                      child: Image.network(
                                        "${ApiService.uploadsUrl}/${item['realStore'].foto}",
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Center(
                                                  child: Icon(
                                                    Icons.store_rounded,
                                                    color: Colors.white
                                                        .withOpacity(0.9),
                                                    size: 34,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Detail Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['nama_toko'],
                                          style: GoogleFonts.beVietnamPro(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF1E1B1A),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item['kategori'],
                                          style: GoogleFonts.beVietnamPro(
                                            fontSize: 12.5,
                                            color: const Color(0xFF7A6F6D),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.location_on_rounded,
                                                  color: Color(0xFF7A6F6D),
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  item['jarak'],
                                                  style:
                                                      GoogleFonts.beVietnamPro(
                                                        fontSize: 12,
                                                        color: const Color(
                                                          0xFF7A6F6D,
                                                        ),
                                                      ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: Color(0xFFFFA000),
                                                  size: 15,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${item['rating']} (${item['ulasan']})',
                                                  style:
                                                      GoogleFonts.beVietnamPro(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: const Color(
                                                          0xFF1E1B1A,
                                                        ),
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // tag grade toko di sebelah kanan
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item['grade'] == 'Grade A'
                                          ? const Color(0xFFFBE9E7)
                                          : const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      item['grade'],
                                      style: GoogleFonts.beVietnamPro(
                                        color: item['grade'] == 'Grade A'
                                            ? const Color(0xFFE64A19)
                                            : const Color(0xFF616161),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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

  // tampilan tab profil sesuai mockup
  Widget _buildProfileScreen(AuthProviders authProvider) {
    // ambil nama & email dari auth provider
    final String userFullName = authProvider.namaLengkap ?? 'Siti Rahmawati';
    final String userEmail = authProvider.email ?? 'siti.rahma@email.com';

    // set lokasi dummy biar keliatan realistis
    final String shortLocation = authProvider.role == 'merchant'
        ? 'Bogor, Jawa Barat'
        : 'Surabaya, Jawa Timur';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // header warna coklat kopi & icon settings
          Container(
            height: 180,
            width: double.infinity,
            color: const Color(0xFF4A342F),
            child: Stack(
              children: [
                Positioned(
                  top: 50,
                  right: 20,
                  child: IconButton(
                    icon: const Icon(
                      Icons.settings_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Menu Pengaturan sedang dalam pengembangan!',
                            style: GoogleFonts.beVietnamPro(),
                          ),
                          backgroundColor: const Color(0xFF4A342F),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // card profil melayang numpuk di atas header
          Transform.translate(
            offset: const Offset(0, -60),
            child: Column(
              children: [
                // foto profil pake border putih biar cakep
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 54,
                    backgroundColor: Color(0xFFE3D4CD),
                    child: Icon(
                      Icons.person_rounded,
                      size: 60,
                      color: Color(0xFF4A342F),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // nama user
                Text(
                  userFullName,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B1A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  userEmail,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13.5,
                    color: const Color(0xFF7A6F6D),
                  ),
                ),
                const SizedBox(height: 8),

                // lokasi user
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFF4A342F),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      shortLocation,
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 13.5,
                        color: const Color(0xFF7A6F6D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // KARTU SALDO TOLO PAY (GLASSMORPHISM PREMIUM)
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SaldoPaymentScreen(),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF4A342F), // Coklat Kopi Gelap
                          Color(0xFF6D4C41), // Coklat Kopi Susu
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4A342F).withOpacity(0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saldo TOLO Pay',
                                style: GoogleFonts.beVietnamPro(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Rp ${_formatRupiah(authProvider.saldo)}',
                                style: GoogleFonts.beVietnamPro(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add_circle_outline_rounded,
                                color: Color(0xFF4A342F),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Top Up',
                                style: GoogleFonts.beVietnamPro(
                                  color: const Color(0xFF4A342F),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // baris 3 card statistik profil
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      _buildStatCard('12', 'TOKO\nDIKUNJUNGI'),
                      const SizedBox(width: 12),
                      _buildStatCard('5', 'FAVORIT\n'),
                      const SizedBox(width: 12),
                      _buildStatCard('3', 'ULASAN\nDITULIS'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // daftar menu di profil
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      // menu riwayat & favorit
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE3D4CD),
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildProfileMenuItem(
                              icon: Icons.history_rounded,
                              title: 'Riwayat Kunjungan',
                            ),
                            const Divider(height: 1, color: Color(0xFFE3D4CD)),
                            _buildProfileMenuItem(
                              icon: Icons.storefront_rounded,
                              title: 'Toko Favorit',
                            ),
                            const Divider(height: 1, color: Color(0xFFE3D4CD)),
                            _buildProfileMenuItem(
                              icon: Icons.comment_rounded,
                              title: 'Ulasan Saya',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // menu pengaturan akun
                      _buildSectionHeader('PENGATURAN AKUN'),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE3D4CD),
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildProfileMenuItem(
                              icon: Icons.my_location_rounded,
                              title: 'Pengaturan Lokasi',
                            ),
                            const Divider(height: 1, color: Color(0xFFE3D4CD)),
                            _buildProfileMenuItem(
                              icon: Icons.language_rounded,
                              title: 'Bahasa & Aksesibilitas',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // menu bantuan & tentang app
                      _buildSectionHeader('DUKUNGAN'),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE3D4CD),
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildProfileMenuItem(
                              icon: Icons.help_outline_rounded,
                              title: 'Bantuan & FAQ',
                            ),
                            const Divider(height: 1, color: Color(0xFFE3D4CD)),
                            _buildProfileMenuItem(
                              icon: Icons.info_outline_rounded,
                              title: 'Tentang TOLO',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // tombol logout warna merah outlines
                      OutlinedButton.icon(
                        onPressed: () {
                          // logout dari provider auth
                          context.read<AuthProviders>().logout();
                          // balik lagi ke halaman login utama
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFFC62828),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          minimumSize: const Size(double.infinity, 52),
                          foregroundColor: const Color(0xFFC62828),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: Text(
                          'Keluar dari Akun',
                          style: GoogleFonts.beVietnamPro(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // screen placeholder buat fitur yang masih dikembangin
  Widget _buildPlaceholderScreen(String title) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFF3EBE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.construction_rounded,
                color: Color(0xFF4A342F),
                size: 38,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '$title Sedang Dikembangkan',
              style: GoogleFonts.beVietnamPro(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E1B1A),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Kami sedang menyiapkan fitur ini khusus untuk kamu. Nantikan pembaruan berikutnya ya!',
              textAlign: TextAlign.center,
              style: GoogleFonts.beVietnamPro(
                fontSize: 13.5,
                color: const Color(0xFF7A6F6D),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // widget bikin card statistik
  Widget _buildStatCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.beVietnamPro(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF4A342F),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.beVietnamPro(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF9A8E8A),
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // widget bikin item menu list tile
  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4A342F), size: 22),
      title: Text(
        title,
        style: GoogleFonts.beVietnamPro(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1E1B1A),
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: Color(0xFF9A8E8A),
      ),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Fitur $title sedang dalam pengembangan!',
              style: GoogleFonts.beVietnamPro(),
            ),
            backgroundColor: const Color(0xFF4A342F),
          ),
        );
      },
    );
  }

  // widget label judul bagian
  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 6.0),
        child: Text(
          title,
          style: GoogleFonts.beVietnamPro(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF9A8E8A),
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }

  // widget item nav bar bawah
  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isActive = _currentTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentTab = index;
        });
        if (index == 3) {
          context.read<AuthProviders>().fetchUserProfile();
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFF4A342F) : const Color(0xFF9A8E8A),
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.beVietnamPro(
              fontSize: 10.5,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive
                  ? const Color(0xFF4A342F)
                  : const Color(0xFF9A8E8A),
            ),
          ),
        ],
      ),
    );
  }
}

// custom painter gambar lingkaran aesthetic
class CircleGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3ECE4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    const double radius = 45.0;
    const double spacing = 135.0;

    for (double x = 15; x < size.width + radius; x += spacing) {
      for (double y = 15; y < size.height + radius; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
