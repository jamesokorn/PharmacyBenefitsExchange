import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/spend_band.dart';
import 'utils/format.dart' as fmt;
import 'models/plan.dart';

/// Plan Details Page (PDP)
/// Now supports reading a real `Plan` object and filters from route arguments.
/// If no args are provided, it falls back to the internal mocked values so the demo always works.
class PlanDetailsPage extends StatelessWidget {
  const PlanDetailsPage({super.key});

  // ---- Mocked plan inputs (used when no route args are provided) ----
  static const String _mockPbm = 'Optimize PBM';
  static const String _mockPlanName = 'PBMOptimize PPO 2025';

  // Finances (mock)
  static const double _mockSpreadRate = 0.1596; // 15.96%
  static const double _mockIndustryComparisonPct = -1.8; // Rate Spread Comparison vs competition
  static const double _mockLastYearDeltaPct = 1.8; // vs last year's calculated spend
  static const double _mockCalculatedSpend = 9_730_000; // avg

  // Variability driving the band (mock)
  static const double _mockCvRate = 0.0533; // coefficient of variation for network rate
  static const double _mockCvNet = 0.0580; // coefficient of variation for net price

  // Risk labels (from stdevs, mock)
  static const double _mockNetRateStdev = 50.1;
  static const double _mockNetPriceStdev = 55.0;

  String _riskLabel(double stdev) {
    if (stdev > 50) return 'High';
    if (stdev >= 45) return 'Medium';
    return 'Low';
  }

  @override
  Widget build(BuildContext context) {
    // Read optional route arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    Plan? planArg;
    String? stateArg;
    int? employeesArg;
    bool? claimsLoadedArg;
    if (args is Map) {
      final p = args['plan'];
      if (p is Plan) planArg = p;
      final s = args['state'];
      if (s is String) stateArg = s;
      final e = args['employees'];
      if (e is int) employeesArg = e;
      final c = args['claimsLoaded'];
      if (c is bool) claimsLoadedArg = c;
    }

    // Resolve data from planArg OR fallback to mocks
    final String pbm = planArg?.pbm ?? _mockPbm;
    final String planName = planArg?.planName ?? _mockPlanName;

    final double spreadRate = planArg?.rateSpread ?? _mockSpreadRate; // 0..1
    final double industryComparisonPct = planArg?.industryComparisonPct ?? _mockIndustryComparisonPct; // %
    final double lastYearDeltaPct = planArg?.rateSpreadCompPct ?? _mockLastYearDeltaPct; // %
    final double calculatedSpend = planArg?.netEmployerSpend ?? _mockCalculatedSpend; // currency

    final double cvRate = planArg?.priceVariabilityCv ?? _mockCvRate; // 0..1
    final double cvNet = planArg?.netPriceVariabilityCv ?? _mockCvNet; // 0..1

    final double netRateStdev = planArg?.priceVariabilityStdev ?? _mockNetRateStdev;
    final double netPriceStdev = planArg?.netPriceVariabilityStdev ?? _mockNetPriceStdev;

    // Combine independent variability sources for band width
    final combinedVar = math.sqrt(cvRate * cvRate + cvNet * cvNet).clamp(0.0, 0.5);
    final avg = calculatedSpend.toDouble();
    final low = avg * (1 - combinedVar);
    final high = avg * (1 + combinedVar);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: offWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkNavy),
        centerTitle: false,
        titleSpacing: 0,
        toolbarHeight: 64,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: darkNavy,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Row(
          children: [
            const SizedBox(width: 8),
            Image.asset('assets/pbx_logo.png', height: 28, fit: BoxFit.contain),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: darkNavy,
              child: Text('JO', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page heading: PBM & plan name + CTA (moved out of AppBar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pbm,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: darkNavy),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          planName,
                          style: const TextStyle(fontSize: kFsM, color: Color(0xFF5A7B81), fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                    ),
                    onPressed: () {},
                    child: const Text('Send RFP'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // --- SPEND ANALYSIS ---
            _CardShell(
              title: 'Spend Analysis',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // LEFT: Calculated Spend value + delta + band
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Calculated Spend:',
                              style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w600, color: darkNavy),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  fmt.fmtCurrency(avg),
                                  style: const TextStyle(fontSize: kFsL, fontWeight: FontWeight.w800, color: darkNavy),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '(${fmt.signedPct(lastYearDeltaPct)} vs last year)',
                                  style: const TextStyle(fontSize: kFsM, color: Color(0xFF5A7B81)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              '55% of spend on Specialty medications',
                              style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
                            ),
                            const Text(
                              '70% of plan members expected to utilize plan',
                              style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
                            ),
                            const SizedBox(height: 12),
                            SpendBand(low: low, avg: avg, high: high, variability: combinedVar),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // RIGHT: Service Rate, Industry Comparison, Highlights
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('Spread Rate: ',
                                    style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w600, color: darkNavy)),
                                Text('${(spreadRate * 100).toStringAsFixed(2)}%',
                                    style: const TextStyle(fontSize: kFsM, color: darkNavy)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Text('Industry Comparison: ',
                                    style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w600, color: darkNavy)),
                                Text(fmt.signedPct(industryComparisonPct),
                                    style: const TextStyle(fontSize: kFsM, color: darkNavy)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text('Highlights', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: darkNavy)),
                            const SizedBox(height: 6),
                            const _Bullet('Price stability expected given recent provider mix'),
                            const _Bullet('Potential ~10% savings among highest-cost claimants with guided steering'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Claims Analysis CTA button removed from here, now in _CardShell header
                ],
              ),
            ),

            const SizedBox(height: 24),
            // --- RISK ANALYSIS ---
            _CardShell(
              title: 'Risk Analysis',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Text('Pharmacy Network Risk: ',
                        style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w600, color: darkNavy)),
                    // Override for Pharmacy Benefits Exchange: Network Rate Risk is Low
                    Text(
                      pbm == 'Pharmacy Benefits Exchange'
                          ? 'Low'
                          : _riskLabel(netRateStdev),
                      style: const TextStyle(fontSize: kFsM, color: darkNavy),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  const Text(
                    'High pharmacy network risk means contracted prices vary widely across providers.\nMembers may fill at higher-cost locations, increasing spend volatility and reducing budget predictability.',
                    style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Text('Plan Cost Risk: ',
                        style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w600, color: darkNavy)),
                    Text(_riskLabel(netPriceStdev),
                        style: const TextStyle(fontSize: kFsM, color: darkNavy)),
                  ]),
                  const SizedBox(height: 6),
                  const Text(
                    'High plan cost risk indicates variability after rebates/fees.\nEven with stable network rates, net costs can swing due to manufacturer rebates and plan adjustments.',
                    style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            // --- DRUG COST SEARCH ---
            _CardShell(
              title: 'Drug Cost Search',
              child: const MedicationCostAnalysisCard(),
            ),

            const SizedBox(height: 24),
            // --- EMPLOYEE EXPERIENCE ---
            _CardShell(
              title: 'Employee Experience',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _WarnBullet('40% of prescriptions will need to be transferred or moved to lower-cost alternative.'),
                  if (pbm == 'Pharmacy Benefits Exchange')
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline, color: darkTeal, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: kFsM, color: darkNavy),
                                children: [
                                  const TextSpan(text: 'Leverages '),
                                  WidgetSpan(
                                    child: GestureDetector(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Navigate to PBX Experience page (mock).')),
                                        );
                                      },
                                      child: const Text(
                                        'PBX Experience',
                                        style: TextStyle(
                                          fontSize: kFsM,
                                          color: darkNavy,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const TextSpan(text: ' for fulfillment and adherence support.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (pbm == 'Pharmacy Benefits Exchange')
                    const _Bullet('Concierge support to coordinate prescription transfers during transition'),
                  const _Bullet('Integration with EHR systems to provide cost information to prescribers at point of prescribing.'),
                ],
              ),
            ),

            const SizedBox(height: 24),
            // --- PLAN CUSTOMIZATIONS ---
            _CardShell(
              title: 'Plan Customizations',
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'This plan leverages a combination of multiple pharmacy providers optimized through PBX claims and pricing analysis.',
                  style: TextStyle(fontSize: kFsM, color: darkNavy),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  final Widget child;
  final String? title;
  const _CardShell({required this.child, this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
          border: Border.all(color: const Color(0xFFE2E8EE)),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: darkTeal.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: darkNavy,
                      ),
                    ),
                    if (title == 'Spend Analysis')
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkNavy,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          textStyle: const TextStyle(fontSize: kFsS, fontWeight: FontWeight.w600),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Claims Analysis (mock): prior year claims analysis coming soon.')),
                          );
                        },
                        child: const Text('Claims Analysis'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _SubCardTitle extends StatelessWidget {
  final String text;
  const _SubCardTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy));
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, color: darkTeal, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: kFsM, color: darkNavy))),
        ],
      ),
    );
  }
}

class _WarnBullet extends StatelessWidget {
  final String text;
  const _WarnBullet(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.priority_high, color: darkTeal, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: kFsM, color: darkNavy))),
        ],
      ),
    );
  }
}
// ---------------- Medication Cost Analysis Card and Dialog ----------------

class MedicationCostAnalysisCard extends StatefulWidget {
  const MedicationCostAnalysisCard({Key? key}) : super(key: key);
  @override
  State<MedicationCostAnalysisCard> createState() => _MedicationCostAnalysisCardState();
}

class _MedicationCostAnalysisCardState extends State<MedicationCostAnalysisCard> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _analyzeDrug() {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(16),
        child: DrugResultsDialog(query: query),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Remove the internal navy container, set background transparent to inherit card's background.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Expanded TextField (white pill)
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: darkNavy, fontSize: kFsM, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Search by drug name or NDC',
                hintStyle: const TextStyle(color: Color(0xFFB8C4D7), fontWeight: FontWeight.w500),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: Color(0xFFD0D8E2), width: 1.2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: Color(0xFFD0D8E2), width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: darkTeal, width: 2),
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _analyzeDrug(),
            ),
          ),
          const SizedBox(width: 24),
          // Navy pill Search button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: darkNavy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 18),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 0.3),
              elevation: 0,
            ),
            onPressed: _analyzeDrug,
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}

class DrugResultsDialog extends StatefulWidget {
  final String query;
  const DrugResultsDialog({Key? key, required this.query}) : super(key: key);
  @override
  State<DrugResultsDialog> createState() => _DrugResultsDialogState();
}

class _DrugResultsDialogState extends State<DrugResultsDialog> {
  late Future<DrugQuote> _future;
  DrugQuote? _result;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _future = _queryDrugPricing(widget.query);
    _future.then((res) {
      if (mounted) {
        setState(() {
          _result = res;
          _loading = false;
        });
      }
    }).catchError((e) {
      if (mounted) {
        setState(() {
          _error = 'Error fetching drug pricing.';
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.of(context).size.height * 0.8;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight, minWidth: 300),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _loading
              ? SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                )
              : (_error != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),
                        const Text(
                          'Drug Cost Search',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: darkNavy),
                        ),
                        const SizedBox(height: 20),
                        Text(_error!, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Drug Cost Search',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: darkNavy),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Selected drug',
                          style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy),
                        ),
                        const SizedBox(height: 6),
                        const _DrugPricingHeader(),
                        const SizedBox(height: 6),
                        _DrugPricingRow(_result!, altRow: false),
                        const SizedBox(height: 18),
                        if (_result!.alternatives.isNotEmpty) ...[
                          const Text(
                            'Alternatives',
                            style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy),
                          ),
                          const SizedBox(height: 6),
                          ...List.generate(_result!.alternatives.length, (i) {
                            final alt = _result!.alternatives[i];
                            return _DrugPricingRow(alt, altRow: i.isOdd);
                          }),
                        ],
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 4),
                        const Text(
                          '*Spread Rate = (Plan Cost − Pharmacy Reimbursement) ÷ Plan Cost.\n'
                          'Plan Cost = effective cost to employer after rebates/discounts.\n'
                          'Pharmacy Reimbursement = amount paid out to the pharmacy.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF5A7B81)),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                        ),
                      ],
                    )),
        ),
      ),
    );
  }
}


class _DrugPricingHeader extends StatelessWidget {
  const _DrugPricingHeader({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: const [
          Expanded(flex: 5, child: Text('Medication', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)))),
          SizedBox(width: 8),
          Expanded(flex: 3, child: Text('Network Rate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)))),
          Expanded(flex: 3, child: Text('Net Price', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)))),
          Expanded(flex: 3, child: Text('PBM Spread', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)))),
        ],
      ),
    );
  }
}

class _DrugFieldColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;
  const _DrugFieldColumn({Key? key, required this.label, required this.value, this.alignEnd = true}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        // Remove the column label here for value-only display under shared header
        // Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF5A7B81))),
        // const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: darkNavy)),
      ],
    );
  }
}

class _DrugPricingRow extends StatelessWidget {
  final DrugQuote quote;
  final bool altRow;
  const _DrugPricingRow(this.quote, {Key? key, this.altRow = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: altRow ? Color(0xFFF6F8FB) : Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE7EDF3), width: 1),
          bottom: BorderSide(color: Color(0xFFE7EDF3), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Name + NDC
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quote.name,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: kFsM, color: darkNavy),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text('NDC: ${quote.ndc}', style: const TextStyle(fontSize: 12, color: Color(0xFF5A7B81))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Network Rate
          Expanded(
            flex: 3,
            child: _DrugFieldColumn(
              label: '', // Remove label for value-only under shared header
              value: fmt.fmtCurrency(quote.networkRate),
              alignEnd: false,
            ),
          ),
          // Net Price
          Expanded(
            flex: 3,
            child: _DrugFieldColumn(
              label: '',
              value: fmt.fmtCurrency(quote.netPrice),
              alignEnd: false,
            ),
          ),
          // PBM Spread
          Expanded(
            flex: 3,
            child: _DrugFieldColumn(
              label: '',
              value: fmt.signedPct(quote.spread),
              alignEnd: false,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Data Model & Helpers ---

class DrugQuote {
  final String name;
  final String ndc;
  final double netPrice;
  final double networkRate;
  final List<DrugQuote> alternatives;
  DrugQuote({
    required this.name,
    required this.ndc,
    required this.netPrice,
    required this.networkRate,
    this.alternatives = const [],
  });
  double get spread => networkRate == 0 ? 0 : (networkRate - netPrice) / networkRate;
}

Future<DrugQuote> _queryDrugPricing(String query) => _mockQueryDrugPricing(query);

Future<DrugQuote> _mockQueryDrugPricing(String query) async {
  await Future.delayed(const Duration(milliseconds: 650));
  final q = query.trim().toLowerCase();
  if (q.contains('wegovy')) {
    return DrugQuote(
      name: 'Wegovy',
      ndc: '00069-4207-03',
      netPrice: 875.00,
      networkRate: 1200.00,
      alternatives: [
        DrugQuote(
          name: 'Ozempic',
          ndc: '0169-4132-13',
          netPrice: 790.00,
          networkRate: 1100.00,
        ),
        DrugQuote(
          name: 'Saxenda',
          ndc: '0169-4060-13',
          netPrice: 720.00,
          networkRate: 950.00,
        ),
      ],
    );
  }
  if (q.contains('humira')) {
    return DrugQuote(
      name: 'Humira',
      ndc: '0074-4339-02',
      netPrice: 5200.00,
      networkRate: 6500.00,
      alternatives: [
        DrugQuote(
          name: 'Amjevita',
          ndc: '55513-0043-01',
          netPrice: 4800.00,
          networkRate: 6000.00,
        ),
        DrugQuote(
          name: 'Cyltezo',
          ndc: '61314-0202-01',
          netPrice: 4700.00,
          networkRate: 5950.00,
        ),
      ],
    );
  }
  // fallback generic sample
  return DrugQuote(
    name: 'Atorvastatin',
    ndc: '68180-519-09',
    netPrice: 15.00,
    networkRate: 35.00,
    alternatives: [
      DrugQuote(
        name: 'Simvastatin',
        ndc: '00093-7424-56',
        netPrice: 9.00,
        networkRate: 22.00,
      ),
      DrugQuote(
        name: 'Rosuvastatin',
        ndc: '00378-6150-77',
        netPrice: 18.00,
        networkRate: 38.00,
      ),
    ],
  );
}
