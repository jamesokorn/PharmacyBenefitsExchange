import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// SpendBand
/// Renders a horizontal band showing Low / Expected (avg) / High with tick marks.
/// - Labels "Low" and "High" appear ABOVE the band.
/// - Dollar amounts for Low and High appear BELOW the band.
/// - The band width scales with [variability] (0.0..0.5):
///   lower variability => narrower band (more certainty).
class SpendBand extends StatelessWidget {
  final double low;
  final double avg;
  final double high;
  /// Expected range 0.0..0.5. Values outside are clamped.
  final double variability;

  const SpendBand({
    super.key,
    required this.low,
    required this.avg,
    required this.high,
    required this.variability,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Width rules: shrink/expand the band based on variability.
        const double minWidth = 180.0;
        final double maxDesired = math.min(420.0, constraints.maxWidth);
        final double v = variability.clamp(0.0, 0.5);
        // Map 0..0.5 -> min..maxDesired (linear)
        final double barWidth = minWidth + (maxDesired - minWidth) * v;

        final double denom = (high - low).abs() < 1 ? 1 : (high - low);
        final double pxAvg = (((avg - low) / denom).clamp(0.0, 1.0)) * barWidth;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Labels ABOVE the band
            SizedBox(
              width: barWidth,
              height: 20,
              child: const Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Text('Low',
                        style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Text('High',
                        style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // The band with tick marks
            SizedBox(
              width: barWidth,
              height: 18,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Track
                  Positioned(
                    top: 5,
                    left: 0,
                    child: Container(
                      width: barWidth,
                      height: 8,
                      decoration: BoxDecoration(
                        color: lightBlue.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  // Low tick (left)
                  Positioned(left: -4, top: 3, child: _tick(color: darkTeal)),
                  // Expected/Avg tick (dynamic position)
                  Positioned(left: pxAvg - 1, top: 3, child: _tick(width: 4, color: darkNavy)),
                  // High tick (right)
                  Positioned(right: -4, top: 3, child: _tick(color: darkNavy)),
                ],
              ),
            ),
            const SizedBox(height: 2),

            // Dollar amounts BELOW the band (Low & High)
            SizedBox(
              width: barWidth,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('\$${_fmtCurrency(low)}',
                      style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
                  Text('\$${_fmtCurrency(high)}',
                      style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget _tick({double width = 8, Color color = darkNavy}) {
    return Container(
      width: width,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

String _fmtCurrency(num value) {
  final s = value.toStringAsFixed(0);
  return s.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
}