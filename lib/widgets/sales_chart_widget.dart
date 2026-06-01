import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SalesChartWidget extends StatelessWidget {
  final List<dynamic> chartData;

  const SalesChartWidget({
    super.key,
    required this.chartData,
  });

  @override
  Widget build(BuildContext context) {
    // Cari omzet tertinggi untuk penskalaan sumbu Y
    double maxOmzet = 0;
    for (var day in chartData) {
      final double omzet = (day['omzet'] as num).toDouble();
      if (omzet > maxOmzet) {
        maxOmzet = omzet;
      }
    }
    // Jika semua 0, set default maxOmzet ke 100,000 agar gridline tidak error membagi 0
    if (maxOmzet == 0) {
      maxOmzet = 100000;
    }

    return Container(
      height: 240,
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE3D4CD), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A342F).withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tren Omzet (7 Hari Terakhir)',
                style: GoogleFonts.beVietnamPro(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.5,
                  color: const Color(0xFF4A342F),
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFC68B59),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: SalesLineChartPainter(
                        chartData: chartData,
                        maxOmzet: maxOmzet,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SalesLineChartPainter extends CustomPainter {
  final List<dynamic> chartData;
  final double maxOmzet;

  SalesLineChartPainter({
    required this.chartData,
    required this.maxOmzet,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPadding = 55.0;
    const double bottomPadding = 24.0;
    const double topPadding = 10.0;
    const double rightPadding = 10.0;

    final double chartWidth = size.width - leftPadding - rightPadding;
    final double chartHeight = size.height - bottomPadding - topPadding;

    final gridPaint = Paint()
      ..color = const Color(0xFFEAE3E0)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final textStyleX = GoogleFonts.beVietnamPro(
      color: const Color(0xFF9A8E8A),
      fontSize: 9,
      fontWeight: FontWeight.w500,
    );

    final textStyleY = GoogleFonts.beVietnamPro(
      color: const Color(0xFF7A6F6D),
      fontSize: 8.5,
      fontWeight: FontWeight.w600,
    );

    // 1. Gambar Gridline Horisontal (Sumbu Y) & Label Y
    const int gridLinesCount = 3;
    for (int i = 0; i <= gridLinesCount; i++) {
      final double ratio = i / gridLinesCount;
      final double y = topPadding + chartHeight * (1 - ratio);
      
      // Garis grid horizontal
      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(leftPadding + chartWidth, y),
        gridPaint,
      );

      // Label nominal omzet di sebelah kiri sumbu Y
      final double val = maxOmzet * ratio;
      String labelVal;
      if (val >= 1000000) {
        labelVal = '${(val / 1000000).toStringAsFixed(1)}M';
      } else if (val >= 1000) {
        labelVal = '${(val / 1000).toStringAsFixed(0)}K';
      } else {
        labelVal = val.toStringAsFixed(0);
      }

      final textSpan = TextSpan(
        text: 'Rp $labelVal',
        style: textStyleY,
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(leftPadding - textPainter.width - 8, y - textPainter.height / 2),
      );
    }

    if (chartData.isEmpty) return;

    // 2. Hitung Titik Koordinat Penjualan
    final List<Offset> points = [];
    final double xInterval = chartWidth / (chartData.length - 1);

    for (int i = 0; i < chartData.length; i++) {
      final double x = leftPadding + (i * xInterval);
      final double omzet = (chartData[i]['omzet'] as num).toDouble();
      
      // Normalisasi nilai Y
      final double yRatio = omzet / maxOmzet;
      final double y = topPadding + chartHeight * (1 - yRatio);
      points.add(Offset(x, y));

      // 3. Gambar Label X (Tanggal) di bawah
      final textSpan = TextSpan(
        text: chartData[i]['label'] ?? '',
        style: textStyleX,
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - textPainter.height),
      );
    }

    // 4. Gambar Gradien Isi di Bawah Garis Kurva (Fill Path)
    final Path fillPath = Path();
    fillPath.moveTo(points.first.dx, topPadding + chartHeight);
    
    // Gunakan Bezier Curve untuk visual kurva yang sangat halus dan premium
    for (int i = 0; i < points.length; i++) {
      if (i == 0) {
        fillPath.lineTo(points[i].dx, points[i].dy);
      } else {
        final double prevX = points[i - 1].dx;
        final double prevY = points[i - 1].dy;
        final double currX = points[i].dx;
        final double currY = points[i].dy;
        
        final double controlX1 = prevX + (currX - prevX) / 2;
        final double controlY1 = prevY;
        final double controlX2 = prevX + (currX - prevX) / 2;
        final double controlY2 = currY;

        fillPath.cubicTo(controlX1, controlY1, controlX2, controlY2, currX, currY);
      }
    }
    fillPath.lineTo(points.last.dx, topPadding + chartHeight);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFC68B59).withOpacity(0.35),
          const Color(0xFFC68B59).withOpacity(0.01),
        ],
      ).createShader(Rect.fromLTRB(leftPadding, topPadding, leftPadding + chartWidth, topPadding + chartHeight))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 5. Gambar Garis Tren Penjualan (Stroke Path)
    final Path linePath = Path();
    for (int i = 0; i < points.length; i++) {
      if (i == 0) {
        linePath.moveTo(points[i].dx, points[i].dy);
      } else {
        final double prevX = points[i - 1].dx;
        final double prevY = points[i - 1].dy;
        final double currX = points[i].dx;
        final double currY = points[i].dy;
        
        final double controlX1 = prevX + (currX - prevX) / 2;
        final double controlY1 = prevY;
        final double controlX2 = prevX + (currX - prevX) / 2;
        final double controlY2 = currY;

        linePath.cubicTo(controlX1, controlY1, controlX2, controlY2, currX, currY);
      }
    }

    final Paint linePaint = Paint()
      ..color = const Color(0xFFC68B59)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawPath(linePath, linePaint);

    // 6. Gambar Titik Bulat (Indicator Dots) di Setiap Koordinat Data
    final activeDotPaint = Paint()
      ..color = const Color(0xFF4E342E)
      ..style = PaintingStyle.fill;

    final activeDotBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (var point in points) {
      canvas.drawCircle(point, 4.5, activeDotPaint);
      canvas.drawCircle(point, 4.5, activeDotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SalesLineChartPainter oldDelegate) {
    return oldDelegate.chartData != chartData || oldDelegate.maxOmzet != maxOmzet;
  }
}
