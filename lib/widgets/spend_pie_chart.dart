import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// SpendPie
/// A reusable donut-style pie chart for showing Generic / Brand / Specialty mix.
/// Defaults are aligned to the app palette and PDP/PLP styling.
class SpendPie extends StatelessWidget {
  /// Fractions 0..1; values are normalized internally if they don't sum to 1.
  final double genericPct;
  final double brandPct;
  final double specialtyPct;

  /// Diameter of the chart in logical pixels (default 180).
  final double size;

  /// Ring thickness as a fraction of [size] (default 0.24).
  final double strokeFraction;

  /// Optional overlay widget centered in the donut (e.g., a number/chip).
  final Widget? center;

  /// Whether to show a simple legend under the chart (default true).
  final bool showLegend;

  /// Legend labels (default: Generic/Brand/Specialty).
  final String genericLabel;
  final String brandLabel;
  final String specialtyLabel;

  /// If true, legend shows only percentages (no $); keep PDP minimal.
  final bool legendPercentOnly;

  const SpendPie({
    super.key,
    required this.genericPct,
    required this.brandPct,
    required this.specialtyPct,
    this.size = 180,
    this.strokeFraction = 0.24,
    this.center,
    this.showLegend = true,
    this.genericLabel = 'Generic',
    this.brandLabel = 'Brand',
    this.specialtyLabel = 'Specialty',
    this.legendPercentOnly = true,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = _normalize(genericPct, brandPct, specialtyPct);
    final g = normalized[0];
    final b = normalized[1];
    final s = normalized[2];

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _SpendPiePainter(g, b, s, strokeFraction),
              ),
              if (center != null) center!,
            ],
          ),
        ),
        if (showLegend) ...[
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LegendDot(color: darkNavy, label: '$genericLabel ${(g * 100).toStringAsFixed(0)}%'),
              const SizedBox(height: 6),
              _LegendDot(color: skyBlue, label: '$brandLabel ${(b * 100).toStringAsFixed(0)}%'),
              const SizedBox(height: 6),
              _LegendDot(color: coral, label: '$specialtyLabel ${(s * 100).toStringAsFixed(0)}%'),
            ],
          ),
        ],
      ],
    );
  }

  List<double> _normalize(double g, double b, double s) {
    // Clamp to >= 0, then normalize to sum=1 to avoid painter edge cases.
    g = g.isFinite ? g.clamp(0.0, 1.0) : 0.0;
    b = b.isFinite ? b.clamp(0.0, 1.0) : 0.0;
    s = s.isFinite ? s.clamp(0.0, 1.0) : 0.0;
    final sum = g + b + s;
    if (sum <= 0.000001) return const [0.34, 0.33, 0.33];
    return [g / sum, b / sum, s / sum];
  }
}

class _SpendPiePainter extends CustomPainter {
  final double g; // generic
  final double b; // brand
  final double s; // specialty
  final double strokeFraction;
  _SpendPiePainter(this.g, this.b, this.s, this.strokeFraction);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final thickness = size.width * strokeFraction; // ring thickness
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.butt;

    double start = -math.pi / 2; // start at top
    final total = (g + b + s).clamp(0.0001, 10.0);

    void drawSlice(double pct, Color color) {
      final sweep = 2 * math.pi * (pct / total);
      paint.color = color;
      canvas.drawArc(rect.deflate(thickness / 2), start, sweep, false, paint);
      start += sweep;
    }

    // Draw in order for consistent legend mapping
    drawSlice(g, darkNavy);
    drawSlice(b, skyBlue);
    drawSlice(s, coral);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }
}