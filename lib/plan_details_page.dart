import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/site_header.dart';
import 'widgets/spend_band.dart';
import 'widgets/spend_pie_chart.dart';
import 'widgets/plan_search_form.dart';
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
    bool? showHybridArg;
    if (args is Map) {
      final p = args['plan'];
      if (p is Plan) planArg = p;
      final s = args['state'];
      if (s is String) stateArg = s;
      final e = args['employees'];
      if (e is int) employeesArg = e;
      final c = args['claimsLoaded'];
      if (c is bool) claimsLoadedArg = c;
      final h = args['showHybridPlans'];
      if (h is bool) showHybridArg = h;
    }

    // Resolve data from planArg OR fallback to mocks
    final String pbm = planArg?.pbm ?? _mockPbm;
    final String planName = planArg?.planName ?? _mockPlanName;

    final double spreadRate = planArg?.rateSpread ?? _mockSpreadRate; // 0..1
    final double industryComparisonPct = planArg?.industryComparisonPct ?? _mockIndustryComparisonPct; // %
    final double lastYearDeltaPct = planArg?.rateSpreadCompPct ?? _mockLastYearDeltaPct; // %
    final double calculatedSpend = planArg?.netEmployerSpend ?? _mockCalculatedSpend; // currency
    // Display override: PBX plans show 0% spread
    final double _displaySpread = pbm == 'Pharmacy Benefits Exchange' ? 0.0 : spreadRate;

    final double cvRate = planArg?.priceVariabilityCv ?? _mockCvRate; // 0..1
    final double cvNet = planArg?.netPriceVariabilityCv ?? _mockCvNet; // 0..1

    final double netRateStdev = planArg?.priceVariabilityStdev ?? _mockNetRateStdev;
    final double netPriceStdev = planArg?.netPriceVariabilityStdev ?? _mockNetPriceStdev;

    // Combine independent variability sources for band width
    final combinedVar = math.sqrt(cvRate * cvRate + cvNet * cvNet).clamp(0.0, 0.5);
    final avg = calculatedSpend.toDouble();
    final low = avg * (1 - combinedVar);
    final high = avg * (1 + combinedVar);

    // Assumed utilization for per-utilizer estimate (align with bullets)
    const double _assumedUtilPct = 0.68; // ~68%
    // If no employee count was provided, mock with 1,000 employees so the bullet always renders realistically.
    final int _empCount = (employeesArg != null && employeesArg! > 0) ? employeesArg! : 1000;
    final int _utilCount = (_empCount * _assumedUtilPct).round();
    final double _perUtilizer = _utilCount > 0 ? (avg / _utilCount) : 0.0;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: SiteHeader(
          showBack: true,
          logoAsset: 'assets/pbx_logo_header.png',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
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
                      backgroundColor: darkNavy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                    ),
                    onPressed: () {},
                    child: const Text('Request Contract'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // horizontal menu moved into AppBar.bottom
            // --- Plan ANALYSIS ---
            _CardShell(
              title: 'Plan Analysis',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: Plan Cost Calculation
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFE0E0E0)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Plan Cost Calculation', style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // LEFT: Spend Band only
                            Expanded(
                              flex: 48,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: SpendBand(
                                  low: low,
                                  avg: avg,
                                  high: high,
                                  variability: combinedVar,
                                  width: 360,
                                  barHeight: 22,
                                  showEndpointTicks: false,
                                  overlayAtAvg: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        fmt.fmtCurrency(avg),
                                        style: const TextStyle(fontSize: kFsL, fontWeight: FontWeight.w800, color: darkNavy),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Calculated Spend',
                                        style: TextStyle(fontSize: kFsS, fontWeight: FontWeight.w400, color: Color(0xFF5A7B81)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // RIGHT: Outcomes bullets (now 52%)
                            Expanded(
                              flex: 52,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _InsightItem(
                                    title: '• Year-over-year change: ' + (lastYearDeltaPct >= 0 ? '+' : '') + lastYearDeltaPct.toStringAsFixed(1) + '%',
                                    note: 'This reflects today’s plan design and current prices; it does not assume membership changes.',
                                  ),
                                  _InsightItem(
                                    title: '• Spread rate: ' + ((_displaySpread * 100).toStringAsFixed(2)) + '% (benchmark: ' + fmt.signedPct(industryComparisonPct) + ')',
                                    note: 'Comparable across plans. Lower spread usually comes from preferred pharmacy networks and clear, pass‑through fees.',
                                  ),
                                  const _InsightItem(
                                    title: '• Benefit utilization: ~68% of members',
                                    note: 'Costs are concentrated—about one in five members drive most pharmacy spend.',
                                  ),
                                  _InsightItem(
                                    title: '• Average expected spend per utilizing member: ' + fmt.fmtCurrency(_perUtilizer),
                                    note: 'Based on ~' + (_assumedUtilPct * 100).toStringAsFixed(0) + '% utilization (≈' +
                                          _utilCount.toString() + ' of ' + _empCount.toString() + ' employees).',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Section: Plan Cost Drivers
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFE0E0E0)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Plan Cost Drivers', style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // LEFT: Driver bullets
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  _InsightItem(
                                    title: '• GLP-1 utilization (non‑specialty): material and growing share',
                                    note: 'GLP‑1s are a fast‑growing, non‑specialty cost driver. Coverage rules strongly affect total cost.',
                                  ),
                                  _InsightItem(
                                    title: '• Price dynamics: generic uptake improving; brand trend moderating',
                                    note: 'Net prices after rebates have been steady compared with last year.',
                                  ),
                                  _InsightItem(
                                    title: '• Concentration of spend: top 10 drugs ≈46% of total',
                                    note: 'Managing the top drugs has more impact than broad changes.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // RIGHT: Pie chart
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SpendPie(
                                    genericPct: 0.17,
                                    brandPct: 0.28,
                                    specialtyPct: 0.55,
                                    size: 200,
                                    showLegend: true,
                                    legendPercentOnly: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Actions Accordion
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFE0E0E0)),
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 8),
                      leading: const Icon(Icons.keyboard_arrow_right, color: darkNavy),
                      trailing: const SizedBox.shrink(),
                      collapsedBackgroundColor: Colors.transparent,
                      backgroundColor: Colors.transparent,
                      iconColor: darkNavy,
                      collapsedIconColor: darkNavy,
                      textColor: darkNavy,
                      collapsedTextColor: darkNavy,
                      expandedAlignment: Alignment.centerLeft,
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: const Text('Recommended Actions', style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy)),
                      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      children: const [
                        _InsightItem(
                          title: '• GLP-1 utilization protocol optimization — ~12% savings (disruption: Medium)',
                          note: 'Use clear clinical rules (prior auth, dose titration) and preferred agents to lower cost while keeping care appropriate.',
                        ),
                        _InsightItem(
                          title: '• PCSK9 step therapy — ~7% savings (disruption: Low)',
                          note: 'Require step therapy and a preferred agent; this is usually simple to roll out and minimally disruptive.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Risks Accordion
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFE0E0E0)),
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 8),
                      leading: const Icon(Icons.keyboard_arrow_right, color: darkNavy),
                      trailing: const SizedBox.shrink(),
                      collapsedBackgroundColor: Colors.transparent,
                      backgroundColor: Colors.transparent,
                      iconColor: darkNavy,
                      collapsedIconColor: darkNavy,
                      textColor: darkNavy,
                      collapsedTextColor: darkNavy,
                      expandedAlignment: Alignment.centerLeft,
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: const Text('Plan Risks', style: TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy)),
                      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      children: [
                        _InsightItem(
                          title: '• Network risk: ' + _riskLabel(netRateStdev),
                          note: 'Prices vary across pharmacies—especially in rural areas. Preferred tiers can narrow the range.',
                        ),
                        _InsightItem(
                          title: '• Plan cost risk: ' + _riskLabel(netPriceStdev),
                          note: 'Specialty net prices can swing after rebates and fees; monitor contracts and price changes.',
                        ),
                        _InsightItem(
                          title: '• Stability: ' + ((math.max(cvRate, cvNet) < 0.05) ? 'Low' : (math.max(cvRate, cvNet) < 0.08 ? 'Medium' : 'High')),
                          note: 'Month‑to‑month price movement has been moderate with no clear upward trend.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // --- FORMULARY BUILDER ---
            _CardShell(
              title: 'Medication Formulary Builder',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Search medication prices on this plan and customize coverage',
                    style: TextStyle(fontSize: kFsM, color: darkNavy),
                  ),
                  const SizedBox(height: 8),
                  MedicationCostAnalysisCard(
                    onSeeFormulary: () => _showFormularyDialog(context),
                  ),
                ],
              ),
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
                          const Icon(Icons.check_circle_outline, color: skyBlue, size: 20),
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
                  const _WarnBullet('10% of employees and families impacted by major therapy disruptions - concierge transition services provided'),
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
                  color: skyBlue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 3,
                          height: 18,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: darkNavy,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(
                          title!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: darkNavy,
                          ),
                        ),
                      ],
                    ),
                    // Claims Analysis button removed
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
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: darkNavy,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.check, color: Colors.white, size: 14),
            ),
          ),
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
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: coral,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.priority_high, color: Colors.white, size: 14),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: kFsM, color: darkNavy))),
        ],
      ),
    );
  }
}
// ---------------- Medication Cost Analysis Card and Dialog ----------------

class MedicationCostAnalysisCard extends StatefulWidget {
  final VoidCallback? onSeeFormulary;
  const MedicationCostAnalysisCard({Key? key, this.onSeeFormulary}) : super(key: key);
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
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Narrower, centered search bar + grouped CTAs
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search field (narrower)
                  SizedBox(
                    width: 520,
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: darkNavy, fontSize: kFsM, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: 'Search by medication name or NDC',
                        hintStyle: const TextStyle(color: Color(0xFF8EA1B3), fontWeight: FontWeight.w500),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: darkNavy, width: 2),
                        ),
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _analyzeDrug(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkNavy,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          minimumSize: const Size(120, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                          elevation: 0,
                        ),
                        onPressed: _analyzeDrug,
                        child: const Text('Search'),
                      ),
                      if (widget.onSeeFormulary != null) ...[
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: skyBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            minimumSize: const Size(160, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                            elevation: 0,
                          ),
                          onPressed: widget.onSeeFormulary,
                          child: const Text('Plan Formulary'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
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
      if (!mounted) return;
      setState(() {
        _result = res;
        _loading = false;
      });
    }).catchError((e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error fetching medication pricing.';
        _loading = false;
      });
    });
  }

  // --- Results Table Builder ---
  Widget _buildResultsTable(BuildContext context) {
    final DrugQuote sel = _result!;
    final List<DrugQuote> alts = sel.alternatives;

    DataRow _row(DrugQuote dq, {bool preferred = false}) {
      final name = dq.name;
      final ndc = dq.ndc;
      return DataRow(cells: [
        // Medication (name + NDC)
        DataCell(
          SizedBox(
            width: 270,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: kFsM, color: darkNavy), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('NDC: $ndc', style: const TextStyle(fontSize: 12, color: Color(0xFF5A7B81))),
              ],
            ),
          ),
        ),
        // Preferred column (badge or CTA) - right aligned
        DataCell(
          SizedBox(
            width: 150,
            child: preferred
                ? const Align(
                    alignment: Alignment.centerRight,
                    child: Text('Preferred', style: TextStyle(color: darkNavy, fontWeight: FontWeight.w500)),
                  )
                : Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: skyBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        textStyle: const TextStyle(fontSize: kFsS, fontWeight: FontWeight.w700),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Preferred medication set to ' + name + ' (mock).')),
                        );
                      },
                      child: const Text('Switch'),
                    ),
                  ),
          ),
        ),
        // Network Rate (right aligned)
        DataCell(SizedBox(
            width: 120,
            child: Text(fmt.fmtCurrency(dq.networkRate),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy)))),
        // Net Price (right aligned)
        DataCell(SizedBox(
            width: 120,
            child: Text(fmt.fmtCurrency(dq.netPrice),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy)))),
        // Spread (right aligned)
        DataCell(SizedBox(
            width: 100,
            child: Text(fmt.signedPct(dq.spread),
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy)))),
      ]);
    }

    final rows = <DataRow>[_row(sel, preferred: true), ...alts.map((a) => _row(a))];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 12,
        headingTextStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)),
        dataTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy),
        columns: const [
          DataColumn(label: SizedBox(width: 270, child: Text('Medication'))),
          DataColumn(label: SizedBox(width: 150, child: Align(alignment: Alignment.centerRight, child: Text('Preferred')))),
          DataColumn(label: SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: Text('Network Rate')))),
          DataColumn(label: SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: Text('Net Price')))),
          DataColumn(label: SizedBox(width: 100, child: Align(alignment: Alignment.centerRight, child: Text('Spread')))),
        ],
        rows: rows,
      ),
    );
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
                          'Medication Cost Search',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: darkNavy),
                        ),
                        const SizedBox(height: 20),
                        Text(_error!, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 24),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkNavy,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              elevation: 0,
                            ),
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
                          'Medication Cost Search',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: darkNavy),
                        ),
                        const SizedBox(height: 18),
                        const SizedBox(height: 6),
                        _buildResultsTable(context),
                        const SizedBox(height: 12),
                        Divider(color: skyBlue.withOpacity(0.4), height: 16),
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
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkNavy,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              elevation: 0,
                            ),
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
          SizedBox(width: 270, child: Text('Medication', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)))),
          SizedBox(width: 4),
          SizedBox(width: 150, child: Align(alignment: Alignment.centerRight, child: Text('Preferred', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
          SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: Text('Network Rate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
          SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: Text('Net Price', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
          SizedBox(width: 100, child: Align(alignment: Alignment.centerRight, child: Text('Spread', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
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
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy)),
      ],
    );
  }
}

class _DrugPricingRow extends StatelessWidget {
  final DrugQuote quote;
  final bool altRow;
  final Widget? selectWidget; // Preferred/Make Preferred column content
  const _DrugPricingRow(this.quote, {Key? key, this.altRow = false, this.selectWidget}) : super(key: key);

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
          SizedBox(
            width: 270,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quote.name,
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: kFsM, color: darkNavy),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text('NDC: ${quote.ndc}', style: const TextStyle(fontSize: 12, color: Color(0xFF5A7B81))),
              ],
            ),
          ),
          const SizedBox(width: 4),
          // Preferred / Select column
          SizedBox(
            width: 150,
            child: selectWidget ?? const SizedBox.shrink(),
          ),
          // Network Rate
          SizedBox(
            width: 120,
            child: _DrugFieldColumn(label: '', value: fmt.fmtCurrency(quote.networkRate), alignEnd: false),
          ),
          // Net Price
          SizedBox(
            width: 120,
            child: _DrugFieldColumn(label: '', value: fmt.fmtCurrency(quote.netPrice), alignEnd: false),
          ),
          // PBM Spread
          SizedBox(
            width: 100,
            child: _DrugFieldColumn(label: '', value: fmt.signedPct(quote.spread), alignEnd: false),
          ),
        ],
      ),
    );
  }
}

// --- BADGES ---

class RecommendedBadge extends StatelessWidget {
  const RecommendedBadge({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: skyBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: const Text(
        'Recommended',
        style: TextStyle(
          color: darkNavy,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}

class RiskBadge extends StatelessWidget {
  final String label;
  const RiskBadge(this.label, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        border: Border.all(color: darkNavy, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        label,
        style: const TextStyle(
          color: darkNavy,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}


// --- Plan Analysis helpers ---
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy));
  }
}

class _SpendBreakdownBar extends StatelessWidget {
  final double genericPct;
  final double brandPct;
  final double specialtyPct;
  final double total;
  const _SpendBreakdownBar({Key? key, required this.genericPct, required this.brandPct, required this.specialtyPct, required this.total}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final clamp = (double v) => v.clamp(0.0, 1.0);
    final g = clamp(genericPct); final b = clamp(brandPct); final s = clamp(specialtyPct);
    final sum = (g + b + s);
    final gg = sum == 0 ? 0 : g / sum;
    final bb = sum == 0 ? 0 : b / sum;
    final ss = sum == 0 ? 0 : s / sum;
    return Container(
      height: 12,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(flex: (gg * 1000).round(), child: Container(decoration: BoxDecoration(color: darkNavy.withOpacity(0.25), borderRadius: const BorderRadius.horizontal(left: Radius.circular(6))))),
          Expanded(flex: (bb * 1000).round(), child: Container(color: skyBlue.withOpacity(0.25))),
          Expanded(flex: (ss * 1000).round(), child: Container(decoration: BoxDecoration(color: coral.withOpacity(0.25), borderRadius: const BorderRadius.horizontal(right: Radius.circular(6))))),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({Key? key, required this.color, required this.label}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String text;
  const _InfoChip(this.text, {Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, style: const TextStyle(fontSize: kFsS, color: darkNavy)),
    );
  }
}

class _SavingsRow extends StatelessWidget {
  final String label;
  final double deltaPct; // negative for savings
  final String disruption;
  const _SavingsRow({Key? key, required this.label, required this.deltaPct, required this.disruption}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final pct = (deltaPct * 100).toStringAsFixed(0);
    final isSavings = deltaPct < 0;
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: kFsM, color: darkNavy))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSavings ? skyBlue.withOpacity(0.15) : coral.withOpacity(0.15),
            border: Border.all(color: isSavings ? skyBlue : coral),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(isSavings ? '$pct% savings' : '$pct% increase', style: const TextStyle(fontSize: kFsS, color: darkNavy)),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE0E0E0)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('Disruption: $disruption', style: const TextStyle(fontSize: kFsS, color: darkNavy)),
        ),
      ],
    );
  }
}

class _RiskTile extends StatelessWidget {
  final String title;
  final String level; // Low / Medium / High
  final String subtitle;
  const _RiskTile({Key? key, required this.title, required this.level, required this.subtitle}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    Color iconColor; IconData icon;
    if (level == 'High') { iconColor = coral; icon = Icons.priority_high; }
    else if (level == 'Medium') { iconColor = skyBlue; icon = Icons.info_outline; }
    else { iconColor = darkNavy; icon = Icons.check_circle; }
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700, color: darkNavy)),
                const SizedBox(height: 2),
                Text('$level • $subtitle', style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
              ],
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
        DrugQuote(name: 'Zepbound', ndc: '00002-1502-80', netPrice: 820.00, networkRate: 1150.00),
        DrugQuote(name: 'Ozempic', ndc: '0169-4132-13', netPrice: 790.00, networkRate: 1100.00),
        DrugQuote(name: 'Saxenda', ndc: '0169-4060-13', netPrice: 720.00, networkRate: 950.00),
      ],
    );
  }
  if (q.contains('zepbound')) {
    return DrugQuote(
      name: 'Zepbound',
      ndc: '00002-1502-80',
      netPrice: 820.00,
      networkRate: 1150.00,
      alternatives: [
        DrugQuote(name: 'Wegovy', ndc: '00069-4207-03', netPrice: 875.00, networkRate: 1200.00),
        DrugQuote(name: 'Ozempic', ndc: '0169-4132-13', netPrice: 790.00, networkRate: 1100.00),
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

// --- InsightItem helper ---
class _InsightItem extends StatelessWidget {
  final String title;
  final String note;
  const _InsightItem({Key? key, required this.title, required this.note}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: kFsM, color: darkNavy),
            textAlign: TextAlign.left,
          ),
          const SizedBox(height: 2),
          Text(
            note,
            style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
            textAlign: TextAlign.left,
          ),
        ],
      ),
    );
  }
}

// Removed _KVRow and _DriverItem classes
  // --- Search Plans popup modal using shared PlanSearchForm ---
  void _showSearchPlansDialog(
    BuildContext context, {
    bool? showHybrid,
    bool? claimsLoadedInit,
    int? employeesInit,
    String? stateInit,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: PlanSearchForm(
            maxWidth: 600,
            stackedButtons: true,
            initialEmployees: employeesInit,
            initialState: stateInit,
            initialClaimsLoaded: claimsLoadedInit ?? false,
            initialShowHybrid: showHybrid ?? false,
            // pass stateOptions if you want Autocomplete; omit to use plain TextField
            onLoadClaims: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mock claims loaded.')),
              );
            },
            onSeePlans: ({int? employees, String? state, required bool claimsLoaded, required bool showHybrid}) {
              Navigator.pushNamed(
                context,
                '/planList',
                arguments: {
                  'employees': employees,
                  'state': state,
                  'claimsLoaded': claimsLoaded,
                  'showHybridPlans': showHybrid,
                },
              );
              Navigator.of(ctx).pop();
            },
          ),
        ),
      ),
    );
  }
// --- Formulary Dialog Helper ---
void _showFormularyDialog(BuildContext context) {
  final List<DrugQuote> top10 = [
    DrugQuote(name: 'Wegovy', ndc: '00069-4207-03', netPrice: 875.00, networkRate: 1200.00),
    DrugQuote(name: 'Zepbound', ndc: '00002-1502-80', netPrice: 820.00, networkRate: 1150.00),
    DrugQuote(name: 'Ozempic', ndc: '0169-4132-13', netPrice: 790.00, networkRate: 1100.00),
    DrugQuote(name: 'Humira', ndc: '0074-4339-02', netPrice: 5200.00, networkRate: 6500.00),
    DrugQuote(name: 'Amjevita', ndc: '55513-0043-01', netPrice: 4800.00, networkRate: 6000.00),
    DrugQuote(name: 'Cyltezo', ndc: '61314-0202-01', netPrice: 4700.00, networkRate: 5950.00),
    DrugQuote(name: 'Atorvastatin', ndc: '68180-519-09', netPrice: 15.00, networkRate: 35.00),
    DrugQuote(name: 'Rosuvastatin', ndc: '00378-6150-77', netPrice: 18.00, networkRate: 38.00),
    DrugQuote(name: 'Trulicity', ndc: '00002-8770-59', netPrice: 790.00, networkRate: 1080.00),
    DrugQuote(name: 'Jardiance', ndc: '00597-0193-97', netPrice: 560.00, networkRate: 740.00),
  ];

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 520,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Plan Formulary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: darkNavy)),
              const SizedBox(height: 4),
              const Text('Review top medications on this plan and manage preferred coverage', style: TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
              const SizedBox(height: 10),
              // Header row
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Row(
                  children: const [
                    Expanded(flex: 5, child: Text('Medication', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81)))) ,
                    SizedBox(width: 160, child: Align(alignment: Alignment.centerRight, child: Text('Alternatives', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
                    SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: Text('Network Rate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
                    SizedBox(width: 120, child: Align(alignment: Alignment.centerRight, child: Text('Net Price', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
                    SizedBox(width: 100, child: Align(alignment: Alignment.centerRight, child: Text('Plan Spread', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5A7B81))))),
                  ],
                ),
              ),
              Divider(color: const Color(0xFFE0E0E0)),
              const SizedBox(height: 4),
              // Scrollable rows
              Expanded(
                child: ListView(
                  children: [
                    ...top10.map((dq) => _FormularyRow(
                          dq: dq,
                          isPreferred: top10.indexOf(dq) == 0,
                          onSearchAlternatives: () {
                            Navigator.of(ctx).pop();
                            showDialog(
                              context: context,
                              builder: (_) => Dialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: DrugResultsDialog(query: dq.name),
                              ),
                            );
                          },
                        )),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('See More (next 10) coming soon.')),
                          );
                        },
                        child: const Text('See More'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// --- Formulary Row Widget ---
class _FormularyRow extends StatelessWidget {
  final DrugQuote dq;
  final bool isPreferred;
  final VoidCallback onSearchAlternatives;
  const _FormularyRow({Key? key, required this.dq, required this.isPreferred, required this.onSearchAlternatives}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        hoverColor: skyBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        onTap: null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              // Medication (name + NDC)
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dq.name, style: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w500, color: darkNavy)),
                    Text('NDC: ' + dq.ndc, style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Search Alternatives CTA (skyBlue with white text), right-aligned
              SizedBox(
                width: 160,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: skyBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize: const Size(140, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: kFsS, fontWeight: FontWeight.w700),
                      elevation: 0,
                    ),
                    onPressed: onSearchAlternatives,
                    child: const Text('Search Alternatives'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Pricing columns
              SizedBox(
                  width: 120,
                  child: Text(
                    fmt.fmtCurrency(dq.networkRate),
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy),
                  )),
              SizedBox(
                  width: 120,
                  child: Text(
                    fmt.fmtCurrency(dq.netPrice),
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy),
                  )),
              SizedBox(
                  width: 100,
                  child: Text(
                    fmt.signedPct(dq.spread),
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: darkNavy),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}