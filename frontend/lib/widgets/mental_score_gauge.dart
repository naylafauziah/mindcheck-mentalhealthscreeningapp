import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/display_status_helper.dart';

/// Widget gauge setengah lingkaran untuk menampilkan skor kesehatan mental.
///
/// Skor ditampilkan dalam skala 0–20 (sesuai total pertanyaan SRQ-20).
/// Warna arc berubah otomatis berdasarkan nilai skor (3 level UI):
///   - 0–5   : Hijau  (baik-baik saja)
///   - 6–12  : Kuning (perlu perhatian)
///   - 13–20 : Merah  (disarankan mencari bantuan profesional)
///
/// Klasifikasi utama SRQ-20 tetap mengikuti nilai pisah 5/6.
/// Parameter [classification] diterima dari layar pemanggil, tetapi label
/// status ditampilkan di badge luar gauge agar tidak dobel.
class MentalScoreGauge extends StatefulWidget {
  const MentalScoreGauge({
    super.key,
    required this.score,
    required this.maxScore,
    required this.classification,
  });

  final int score;
  final int maxScore;
  final String classification;

  @override
  State<MentalScoreGauge> createState() => _MentalScoreGaugeState();
}

class _MentalScoreGaugeState extends State<MentalScoreGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _arcColor {
    return getDisplayColor(widget.score);
  }

  Color get _arcBgColor => _arcColor.withOpacity(0.12);

  String get _statusEmoji {
    if (widget.score <= 5) return '😊';
    if (widget.score <= 12) return '😟';
    return '😥';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return SizedBox(
          width: 200,
          height: 120,
          child: CustomPaint(
            painter: _GaugePainter(
              progress: _animation.value * (widget.score / widget.maxScore),
              arcColor: _arcColor,
              bgColor: _arcBgColor,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _statusEmoji,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(height: 4),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${widget.score}',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: _arcColor,
                        ),
                      ),
                      TextSpan(
                        text: ' / ${widget.maxScore}',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Painter kustom untuk menggambar arc gauge setengah lingkaran.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.progress,
    required this.arcColor,
    required this.bgColor,
  });

  final double progress;
  final Color arcColor;
  final Color bgColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = size.width / 2 - 10;
    const sweepFullAngle = math.pi;
    const startAngle = math.pi;

    final bgPaint = Paint()
      ..color = bgColor
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..shader = LinearGradient(
        colors: [arcColor.withOpacity(0.7), arcColor],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepFullAngle,
      false,
      bgPaint,
    );

    // Foreground arc (nilai aktual)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepFullAngle * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.progress != progress || old.arcColor != arcColor;
}
