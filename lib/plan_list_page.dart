import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'models/plan.dart';
import 'utils/format.dart' as fmt;

class PlanListPage extends StatefulWidget {
  const PlanListPage({super.key});

  @override
  State<PlanListPage> createState() => _PlanListPageState();
}

class _PlanListPageState extends State<PlanListPage> {
  bool _isExpressPBM(Plan p) => p.pbm.trim().toLowerCase() == 'express pbm';
  bool _isPBXHybrid(Plan p) {
    final n = p.pbm.trim().toLowerCase();
    return n == 'pharmacy benefits exchange';
  }
  final TextEditingController _stateCtl = TextEditingController();
  final TextEditingController _empCtl = TextEditingController();
  bool _claimsLoaded = false;
  bool _argsApplied = false; // ensure we only read route args once

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsApplied) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final employees = args['employees'];
      final state = args['state'];
      final loaded = args['claimsLoaded'];
      if (employees is int) {
        _empCtl.text = fmt.formatNumber(employees);
      }
      if (state is String && state.trim().isNotEmpty) {
        _stateCtl.text = state.trim();
      }
      if (loaded is bool) {
        _claimsLoaded = loaded;
      }
    }
    _argsApplied = true;
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 200,
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (canPop)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: darkNavy,
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'Back',
                ),
              const SizedBox(width: 4),
              Image.asset('assets/pbx_logo.png', height: 28, fit: BoxFit.contain),
            ],
          ),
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
        iconTheme: const IconThemeData(color: darkNavy),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search band (navy), responsive with vertically centered controls
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Container(
              decoration: BoxDecoration(
                color: darkNavy,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 6))],
                border: Border.all(color: Colors.white12),
              ),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 900;
                  return Wrap(
                    alignment: WrapAlignment.start,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      // Employees (fixed min width on wide screens)
                      SizedBox(
                        width: isNarrow ? double.infinity : 320,
                        child: _labeledField(
                          label: 'Number of Employees',
                          child: SizedBox(
                            height: 40,
                            child: TextField(
                              controller: _empCtl,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration('Enter number of employees'),
                              style: const TextStyle(fontSize: kFsM, color: darkNavy),
                            ),
                          ),
                        ),
                      ),
                      // State
                      SizedBox(
                        width: isNarrow ? double.infinity : 320,
                        child: _labeledField(
                          label: 'Search State',
                          child: SizedBox(
                            height: 40,
                            child: TextField(
                              controller: _stateCtl,
                              decoration: _inputDecoration('Search state'),
                              style: const TextStyle(fontSize: kFsM, color: darkNavy),
                            ),
                          ),
                        ),
                      ),
                      // Search Plans button
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: darkTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () {
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Filters applied.')),
                            );
                          },
                          child: const Text('Search Plans', maxLines: 1, style: TextStyle(overflow: TextOverflow.ellipsis)),
                        ),
                      ),
                      // Claims CTA / Indicator – ALWAYS inside the search band next to Search Plans
                      SizedBox(
                        height: 40,
                        child: _claimsLoaded
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: const Color(0xFFE2E8EE)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle, color: darkTeal, size: 18),
                                    SizedBox(width: 6),
                                    Text('Claims loaded',
                                        style: TextStyle(
                                          color: darkNavy,
                                          fontSize: kFsS,
                                          fontWeight: FontWeight.w600,
                                        )),
                                  ],
                                ),
                              )
                            : OutlinedButton.icon(
                                icon: const Icon(Icons.upload_file, color: darkNavy),
                                label: const Text(
                                  'Load claims',
                                  maxLines: 1,
                                  style: TextStyle(overflow: TextOverflow.ellipsis, color: darkNavy),
                                ),
                                onPressed: () {
                                  setState(() => _claimsLoaded = true);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Mock claims loaded.')),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: darkNavy,
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(color: Color(0xFFE2E8EE)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Plan cards
          Expanded(
            child: Builder(
              builder: (context) {
                final plans = [...mockPlans]..sort(
                  (a, b) => a.netEmployerSpend.compareTo(b.netEmployerSpend),
                );
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  itemCount: plans.length,
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    final netRateVar = _varCategory(plan.priceVariabilityStdev);
                    final netPriceVar = _varCategory(plan.netPriceVariabilityStdev);
                    final bool showNetRateBadge = netRateVar == 'Medium' || netRateVar == 'High';
                    final bool showNetPriceBadge = netPriceVar == 'Medium' || netPriceVar == 'High';

                    return KeyedSubtree(
                      key: ValueKey('${plan.pbm}-${plan.planName}'),
                      child: Card(
                        color: Colors.grey.shade100,
                        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (plan.recommended)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 6.0),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: darkTeal.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text('Recommended',
                                      style: TextStyle(color: darkTeal, fontWeight: FontWeight.w700, fontSize: kFsS)),
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          plan.pbm,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: kFsL, color: darkNavy),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          plan.planName,
                                          style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Spread Rate: ${(plan.rateSpread * 100).toStringAsFixed(2)}%',
                                          style: const TextStyle(color: darkNavy, fontSize: kFsM),
                                        ),
                                        const SizedBox(height: 8),
                                        // Insert the specialty pharmacy badge here if _isExpressPBM(plan)
                                        if (_isExpressPBM(plan)) ...[
                                          _badge('Specialty: Waller Pharmacy'),
                                          const SizedBox(height: 2),
                                        ],
                                        // PBX Hybrid structure badges
                                        if (_isPBXHybrid(plan)) ...[
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            children: [
                                              _badge('Generic: Cost Plus'),
                                              _badge('Brand: Direct from manufacturer'),
                                              _badge('Specialty: Waller Pharmacy'),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                        ],
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            if (showNetRateBadge) _badge('Pharmacy Network Risk'),
                                            if (showNetPriceBadge) _badge('Plan Cost Risk'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'Calculated Spend',
                                        style: TextStyle(fontSize: kFsS, fontWeight: FontWeight.w700, color: darkNavy),
                                      ),
                                      Text(
                                        fmt.fmtCurrency(plan.netEmployerSpend),
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '${fmt.signedPct(plan.rateSpreadCompPct)} vs last year',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 14, color: darkNavy),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SizedBox(
                                  height: 34,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: darkNavy,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w600),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                    ),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/planDetails',
                                        arguments: {
                                          'plan': plan,
                                          'state': _stateCtl.text.trim(),
                                          'employees': int.tryParse(_empCtl.text.replaceAll(',', '').trim()),
                                          'claimsLoaded': _claimsLoaded,
                                        },
                                      );
                                    },
                                    child: const Text('View Plan Details'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _labeledField({required String label, required Widget child}) {
    return SizedBox(
      height: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: kFsM - 1),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFB0B8BF)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
      );

  String _varCategory(double stdev) {
    if (stdev > 50) return 'High';
    if (stdev >= 45) return 'Medium';
    return 'Low';
  }

  Widget _badge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          text == 'Rate Spread Comparison' ? 'Industry Comparison' : text,
          style: const TextStyle(fontSize: kFsS, color: darkNavy, fontWeight: FontWeight.w600),
        ),
      );
}