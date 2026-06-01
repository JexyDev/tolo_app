import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;
  bool _isTransitioning = false;

  // URL gambar ilustrasi onboarding
  static const String _imageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuD4EctUy5vhkcTG_RUYlNx9meXIQ7irq_i3AEIwOwbTidOm9KBLHHVP5zbZew1oDfmTgIPxmlQYPmZkXcbhnbnZnxoDceRWGzG3aqlNGboS3LGZhOGuoDSNUgY5-Qc3oJlXBCGwcJYR1EXtdw4w7WkEnhiHIG_TR2yS1l1yhNfV74UFi5bdHLF_cWCkOIovsQOz3B8s8I0i3SGOfrpXMlOkc6LDdJvI-1uPHaOn8riQWYIxSXOPNyK6B-C90wIaaIpLrnwn8iFYKQ';

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Toko Dekat, Mudah\nDitemukan',
      'subtitle': 'Temukan keaslian toko lokal di sekitarmu\ndengan mudah.',
      'image': _imageUrl,
    },
    {
      'title': 'Produk Lokal Berkualitas',
      'subtitle': 'Dukung perekonomian daerah dengan membeli\nproduk lokal terbaik.',
      'image': _imageUrl,
    },
    {
      'title': 'Transaksi Aman & Cepat',
      'subtitle': 'Nikmati kemudahan pembayaran instan langsung\ndari genggaman Anda.',
      'image': _imageUrl,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    _pageController.addListener(() {
      if (_pageController.position.pixels > _pageController.position.maxScrollExtent + 45) {
        _navigateToLogin();
      }
    });
  }

  void _navigateToLogin() {
    if (_isTransitioning) return;
    _isTransitioning = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F2), // background krem aesthetic
      body: Stack(
        children: [
          // background lingkaran aesthetic biar mirip onboarding
          Positioned.fill(
            child: CustomPaint(
              painter: CircleGridPainter(),
            ),
          ),

          // layout konten utama
          SafeArea(
            child: Column(
              children: [
                // tombol lewati atau mulai di kanan atas
                // padding & margin dibikin estetik
                Padding(
                  padding: const EdgeInsets.only(right: 24.0, top: 16.0),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: TextButton(
                      onPressed: _navigateToLogin,
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: Colors.transparent, // transparan clean
                        foregroundColor: const Color(0xFF4A342F),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentPage == _onboardingData.length - 1 ? 'Mulai' : 'Lewati',
                        style: GoogleFonts.beVietnamPro(
                          textStyle: const TextStyle(
                            color: Color(0xFF4A342F), // teks tebal coklat kopi
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // slider pageview gambar dan teks
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _onboardingData.length,
                    itemBuilder: (context, index) {
                      final item = _onboardingData[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Spacer(flex: 2),
                            
                            // kartu putih pembungkus ilustrasi
                            Container(
                              width: 290,
                              height: 290,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(36),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF4A342F).withOpacity(0.04),
                                    blurRadius: 30,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(36),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Image.network(
                                    item['image'],
                                    fit: BoxFit.contain,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF4A342F),
                                          strokeWidth: 2.5,
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(
                                          Icons.storefront_rounded,
                                          size: 80,
                                          color: Color(0xFF4A342F),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            
                            const Spacer(flex: 2),

                            // judul slide
                            Text(
                              item['title'],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.beVietnamPro(
                                textStyle: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E1B1A),
                                  height: 1.3,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // subjudul slide
                            Text(
                              item['subtitle'],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.beVietnamPro(
                                textStyle: const TextStyle(
                                  fontSize: 14.5,
                                  color: Color(0xFF7A6F6D),
                                  height: 1.5,
                                ),
                              ),
                            ),
                            
                            const Spacer(flex: 3),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // indikator bulet-bulet slider di bawah
                Padding(
                  padding: const EdgeInsets.only(bottom: 60.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_onboardingData.length, (index) {
                      bool isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        width: isActive ? 24.0 : 8.0,
                        height: 8.0,
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF4A342F) : const Color(0xFFE3D4CD),
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// painter buat gambar grid lingkaran biar background ga kosong
class CircleGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF3ECE4) // garis lingkaran tipis
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    const double radius = 45.0; // ukuran radius
    const double spacing = 135.0; // spacing berjarak biar rapi

    for (double x = 15; x < size.width + radius; x += spacing) {
      for (double y = 15; y < size.height + radius; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
