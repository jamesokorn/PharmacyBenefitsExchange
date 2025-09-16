import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// SpendBand
/// Renders a horizontal band showing Expected (avg) with low/high range.
/// - No "Low"/"High" text labels above the band.
/// - Dollar amounts for Low and High appear BELOW the band.
/// - The band width scales with [variability] (0.0..0.5):
///   lower variability => narrower band (more certainty).
class SpendBand extends StatelessWidget {
  final double low;
  final double avg;
  final double high;
  /// Expected range 0.0..0.5. Values outside are clamped.
  final double variability;
  /// Optional overlay widget centered over the avg marker (e.g., cost + labels)
  final Widget? overlayAtAvg;
  /// Whether to draw left/right endpoint ticks (avg tick still drawn when showTicks is true)
  final bool showEndpointTicks;
  /// Optional fixed width override for the band (in logical px)
  final double? width;
  /// Track height (default 18)
  final double barHeight;

  const SpendBand({
    super.key,
    required this.low,
    required this.avg,
    required this.high,
    required this.variability,
    this.overlayAtAvg,
    this.showEndpointTicks = false,
    this.width,
    this.barHeight = 18,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Width rules: shrink/expand the band based on variability.
        const double minWidth = 180.0;
        final double maxDesired = math.min(420.0, constraints.maxWidth);
        final double v = variability.clamp(0.0, 0.5);
        // Use explicit width when provided; otherwise map variability 0..0.5 -> min..maxDesired
        final double barWidth = width != null
            ? math.min(width!, constraints.maxWidth)
            : (minWidth + (maxDesired - minWidth) * v);

        final double denom = (high - low).abs() < 1 ? 1 : (high - low);
        final double t = ((avg - low) / denom).clamp(0.0, 1.0);
        final double pxAvg = (t) * barWidth;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Optional overlay centered over the avg marker
            if (overlayAtAvg != null) ...[
              SizedBox(
                width: barWidth,
                child: Align(
                  alignment: Alignment(-1.0 + 2.0 * t, 0.0),
                  child: overlayAtAvg!,
                ),
              ),
              const SizedBox(height: 4),
            ],

            // The band with tick marks (no textual "Low"/"High" labels above)
            SizedBox(
              width: barWidth,
              height: barHeight,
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
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            skyBlue.withOpacity(0.35),
                            coral.withOpacity(0.35),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (showEndpointTicks)
                    Positioned(left: -4, top: 3, child: _tick(color: skyBlue)),
                  Positioned(left: pxAvg - 1, top: 3, child: _tick(width: 4, color: darkNavy)),
                  if (showEndpointTicks)
                    Positioned(right: -4, top: 3, child: _tick(color: coral)),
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