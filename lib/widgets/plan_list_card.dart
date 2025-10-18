import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
 
// Local, private color constants to avoid conflicts with app theme
const _darkNavy = Color(0xFF1B2B34);
const _coral = Color(0xFFFF6B6B);
const _greyBorder = Color(0xFFE6E6E6);
const _mutedGrey = Color(0xFF5A7B81);
const _skyBlue = Color(0xFF4AA8FF);
 
String _formatCurrency(num value) {
  final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
  return formatter.format(value);
}
 
String _formatPercentage(double value) {
  return '${(value * 100).toStringAsFixed(1)}%';
}
 
class PlanListCard extends StatelessWidget {
  final String pbmName;
  final String planName;
  final num totalAnnualCost;
  final double changeVsLastYearPct;
  final double spreadPct;
  final double specialtyPct; // currently unused, reserved
  final double netPmpm;
  final VoidCallback onViewDetails;
  final bool compareSelected;
  final ValueChanged<bool> onCompareChanged;
 
  const PlanListCard({
    Key? key,
    required this.pbmName,
    required this.planName,
    required this.totalAnnualCost,
    required this.changeVsLastYearPct,
    required this.spreadPct,
    required this.specialtyPct,
    required this.netPmpm,
    required this.onViewDetails,
    required this.compareSelected,
    required this.onCompareChanged,
  }) : super(key: key);
 
  Color get _changeColor => changeVsLastYearPct < 0 ? Colors.green : _coral;
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _greyBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isHorizontal = constraints.maxWidth > 520; // fallback to stacked on very narrow screens
          final changeText = '${changeVsLastYearPct < 0 ? '' : '+'}${_formatPercentage(changeVsLastYearPct)}';

          if (!isHorizontal) {
            // Narrow viewport fallback: keep a compact vertical stack
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Column 1 (Plan & PBM)
                Text(
                  planName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _darkNavy),
                ),
                const SizedBox(height: 4),
                Text(
                  pbmName,
                  style: const TextStyle(fontSize: 14, color: _mutedGrey, fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: 12),

                // Column 2 (Spread & % Change YoY)
                Text(
                  'PBM Spread: ${_formatPercentage(spreadPct)}',
                  style: const TextStyle(fontSize: 13, color: _mutedGrey),
                ),
                const SizedBox(height: 2),
                Text(
                  '% Change YoY: $changeText',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _changeColor),
                ),
                const SizedBox(height: 12),

                // Column 3 (Spend, PMPM, CTA/Compare)
                Text(
                  _formatCurrency(totalAnnualCost),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _darkNavy),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Calculated Spend',
                  style: TextStyle(fontSize: 12, color: _mutedGrey, fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: 2),
                Text(
                  'PMPM: \$${netPmpm.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 13, color: _mutedGrey),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: onViewDetails,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _darkNavy,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      child: const Text(
                        'View plan details',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onCompareChanged(!compareSelected),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _CompareIcon(selected: compareSelected),
                          const SizedBox(width: 6),
                          const Text('Compare', style: TextStyle(fontSize: 14, color: _darkNavy)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          }

          // Horizontal three-column layout
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Column 1: Plan Name and PBM
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _darkNavy),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pbmName,
                      style: const TextStyle(fontSize: 14, color: _mutedGrey, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Column 2: PBM Spread & % Change YoY
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PBM Spread: ${_formatPercentage(spreadPct)}',
                      style: const TextStyle(fontSize: 13, color: _mutedGrey),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '% Change YoY: $changeText',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _changeColor),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Column 3: Calculated Spend, PMPM, CTA & Compare
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatCurrency(totalAnnualCost),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _darkNavy),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Calculated Spend',
                      style: TextStyle(fontSize: 12, color: _mutedGrey, fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'PMPM: \$${netPmpm.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 13, color: _mutedGrey),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: onViewDetails,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _darkNavy,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          ),
                          child: const Text(
                            'View plan details',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => onCompareChanged(!compareSelected),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _CompareIcon(selected: compareSelected),
                              const SizedBox(width: 6),
                              const Text('Compare', style: TextStyle(fontSize: 14, color: _darkNavy)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CompareIcon extends StatelessWidget {
  final bool selected;
  const _CompareIcon({Key? key, required this.selected}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        width: 20, height: 20,
        decoration: const BoxDecoration(
          color: _coral,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }
    return Container(
      width: 20, height: 20,
      decoration: BoxDecoration(
        border: Border.all(color: _darkNavy, width: 2),
        borderRadius: BorderRadius.circular(4), // square with slight radius
      ),
    );
  }
}
