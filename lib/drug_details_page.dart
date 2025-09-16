import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/site_header.dart';

/// DrugDetailsPage
///
/// Full-page Drug Details experience for Wegovy (semaglutide) using the
/// same design template, spacing, and typography as the rest of the app.
///
/// Sections:
///  • Header w/ Export + “Drug information” CTA (opens full-height sheet)
///  • Filters (State, ZIP, Days supply, Include cost-plus)
///  • Hero image (optional, hidden if not present)
///  • Drug Overview (compact)
///  • Plan Pricing (Avg Total Paid, Plan Pays %, Plan Keeps %)
///  • Employee Pays + Cost Breakdown (responsive split)
///  • Direct-to-Consumer Pricing + Lowest callouts
///  • Pharmacies (lowest / highest cost)
///  • (Keep existing helpers for table/card to stay on-brand)
class DrugDetailsPage extends StatefulWidget {
  const DrugDetailsPage({super.key});

  @override
  State<DrugDetailsPage> createState() => _DrugDetailsPageState();
}

class _DrugDetailsPageState extends State<DrugDetailsPage> {
  // Route / query args (kept dynamic to avoid coupling)
  dynamic _navArgs;

  void _onMenuSelect(dynamic value) {}

  // Displayed drug
  String get _drugName {
    try {
      final chosenName = (_navArgs as dynamic)?.chosen?.name as String?;
      if (chosenName != null && chosenName.isNotEmpty) return chosenName;
      final isNdc = (_navArgs as dynamic)?.isNdc == true;
      final text = (_navArgs as dynamic)?.queryText as String?;
      if (!isNdc && text != null && text.trim().isNotEmpty) return text.trim();
    } catch (_) {}
    return 'Wegovy';
  }

  String get _genericName => 'semaglutide';

  // Filters / state
  final TextEditingController _stateCtl = TextEditingController(text: 'MI');
  final TextEditingController _zipCtl = TextEditingController(text: '49684');
  String _daysSupply = '30';
  bool _includeCostPlus = false;

  // Whiteboard-style plan pricing fields (compact, display-only)
  final List<_PlanPrice> _planPrices = const [
    _PlanPrice(planId: 'PLN-OPT', planName: 'Optimize PBM Core', networkRate: 2062.12, netPrice: 2321.51, spreadPct: 12.1, avgTotalPaid: 4.00, planPaysPct: 60, planKeepsPct: 40, employeePays: 1.00),
    _PlanPrice(planId: 'PLN-CAR', planName: 'Care PBM Plus',      networkRate: 1682.60, netPrice: 1991.20, spreadPct: 15.4, avgTotalPaid: 6.00, planPaysPct: 52, planKeepsPct: 48, employeePays: 2.50),
    _PlanPrice(planId: 'PLN-EXP', planName: 'Express PBM Value',  networkRate: 1543.43, netPrice: 1757.30, spreadPct: 12.6, avgTotalPaid: 5.00, planPaysPct: 58, planKeepsPct: 42, employeePays: 1.50),
    _PlanPrice(planId: 'PLN-PRM', planName: 'Prime PBM Select',   networkRate: 1988.40, netPrice: 2260.00, spreadPct: 13.7, avgTotalPaid: 5.00, planPaysPct: 55, planKeepsPct: 45, employeePays: 2.00),
  ];

  // Pharmacy extremes (D2C-style naming per whiteboard)
  final List<_PharmacyExtreme> _pharmacyExtremes = const [
    _PharmacyExtreme(
      label: 'Lowest network rate',
      pharmacy: 'LillyDirect (D2C)',
      npi: '0000000001',
      networkRate: 730.53,
      planId: 'PLN-AET',
    ),
    _PharmacyExtreme(
      label: 'Highest network rate',
      pharmacy: 'NovoCare (D2C)',
      npi: '0000000002',
      networkRate: 2398.13,
      planId: 'PLN-UNH',
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navArgs = ModalRoute.of(context)?.settings.arguments;
  }

  @override
  void dispose() {
    _stateCtl.dispose();
    _zipCtl.dispose();
    super.dispose();
  }

  // ------------------------- DIALOG: Drug information -------------------------

  void _openDrugInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          contentPadding: const EdgeInsets.all(0),
          content: DefaultTabController(
            length: 4,
            child: SizedBox(
              width: 900,
              height: 560,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_drugName} (${_genericName}) — Drug Information',
                            style: const TextStyle(
                              color: darkNavy,
                              fontSize: kFsL,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: darkNavy),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  ),
                  const TabBar(
                    labelColor: darkNavy,
                    indicatorColor: darkNavy,
                    tabs: [
                      Tab(text: 'Overview'),
                      Tab(text: 'NDCs'),
                      Tab(text: 'Clinical'),
                      Tab(text: 'References'),
                    ],
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Overview
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: const [
                            Text('Brand: Wegovy (semaglutide)'),
                            SizedBox(height: 6),
                            Text('Route: Subcutaneous • Form: Prefilled pen'),
                            SizedBox(height: 6),
                            Text('Dose titration: 0.25 → 0.5 → 1.0 → 1.7 → 2.4 mg weekly'),
                            SizedBox(height: 6),
                            Text('Storage: Refrigerated until first use; do not freeze.'),
                          ],
                        ),
                        // NDCs (mock table; wire to real source later)
                        SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('NDC')),
                              DataColumn(label: Text('Strength')),
                              DataColumn(label: Text('Form')),
                              DataColumn(label: Text('Package')),
                              DataColumn(label: Text('Labeler')),
                              DataColumn(label: Text('Brand/Generic')),
                            ],
                            rows: const [
                              DataRow(cells: [
                                DataCell(Text('0169-4130-12')),
                                DataCell(Text('0.25 mg/0.5 mL')),
                                DataCell(Text('Pen')),
                                DataCell(Text('2 pens')),
                                DataCell(Text('Novo Nordisk')),
                                DataCell(Text('Brand')),
                              ]),
                              DataRow(cells: [
                                DataCell(Text('0169-4132-12')),
                                DataCell(Text('0.5 mg/0.5 mL')),
                                DataCell(Text('Pen')),
                                DataCell(Text('2 pens')),
                                DataCell(Text('Novo Nordisk')),
                                DataCell(Text('Brand')),
                              ]),
                              DataRow(cells: [
                                DataCell(Text('0169-4134-12')),
                                DataCell(Text('1.0 mg/0.5 mL')),
                                DataCell(Text('Pen')),
                                DataCell(Text('2 pens')),
                                DataCell(Text('Novo Nordisk')),
                                DataCell(Text('Brand')),
                              ]),
                              DataRow(cells: [
                                DataCell(Text('0169-4136-12')),
                                DataCell(Text('1.7 mg/0.75 mL')),
                                DataCell(Text('Pen')),
                                DataCell(Text('2 pens')),
                                DataCell(Text('Novo Nordisk')),
                                DataCell(Text('Brand')),
                              ]),
                              DataRow(cells: [
                                DataCell(Text('0169-4138-12')),
                                DataCell(Text('2.4 mg/0.75 mL')),
                                DataCell(Text('Pen')),
                                DataCell(Text('2 pens')),
                                DataCell(Text('Novo Nordisk')),
                                DataCell(Text('Brand')),
                              ]),
                            ],
                          ),
                        ),
                        // Clinical
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: const [
                            Text('MOA: GLP-1 receptor agonist'),
                            SizedBox(height: 6),
                            Text('Common AEs: Nausea, vomiting, diarrhea'),
                            SizedBox(height: 6),
                            Text('Boxed warning: Thyroid C-cell tumors'),
                          ],
                        ),
                        // References
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: const [
                            Text('FDA SPL • DailyMed • FDA approval letters (add live links later)'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------ BUILD --------------------------------

  @override
  Widget build(BuildContext context) {
    final brandFont = Theme.of(context).textTheme.titleLarge?.fontFamily;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SiteHeader(
          showBack: true,
          logoAsset: 'assets/pbx_logo_header.png',
          onMenuSelect: _onMenuSelect,
        ),
      ),
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _filtersBar(),
                        const SizedBox(height: 12),
                        _header(brandFont),
                        const SizedBox(height: 12),

                        // Optional hero image for Wegovy (hidden if asset missing)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/wegovy_hero.png',
                            fit: BoxFit.cover,
                            height: 160,
                            width: double.infinity,
                            errorBuilder: (c, e, s) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Plan Pricing table (per whiteboard)
                        _planPricingCard(),
                        const SizedBox(height: 12),
                        _directToConsumerPricingCard(),
                        const SizedBox(height: 12),
                        _alternativesCard(),
                        const SizedBox(height: 12),
                        _pharmaciesExtremesCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------- SECTIONS --------------------------------

  /// PLP-style filters bar under the site header

  /// PLP-style filters bar under the site header
  Widget _filtersBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F8FA),
        border: Border(bottom: BorderSide(color: Color(0xFFE6E9ED), width: 1)),
      ),
      child: Row(
        children: [
          // Left: Filters pill only
          FilledButton.icon(
            onPressed: _openFiltersDialog,
            style: FilledButton.styleFrom(
              backgroundColor: darkNavy,
              foregroundColor: Colors.white,
              overlayColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: kFsM),
            ),
            icon: const Icon(Icons.tune, size: 20),
            label: const Text('Filters'),
          ),
        ],
      ),
    );
  }

  Widget _header(String? brandFont) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _openDrugInfoDialog,
                child: Text(
                  _drugName,
                  style: TextStyle(
                    color: darkNavy,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    fontFamily: brandFont,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$_genericName • GLP-1 • SC injection',
                style: TextStyle(color: Colors.black87, fontSize: kFsM, fontFamily: brandFont),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: skyBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    textStyle: const TextStyle(fontSize: kFsS, fontWeight: FontWeight.w700),
                  ),
                  onPressed: _openDrugInfoDialog,
                  child: const Text('Drug information'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox.shrink(),
      ],
    );
  }

  Widget _filtersRow(String? brandFont) {
    InputDecoration deco(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFFD3D3D3), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFFD3D3D3), width: 1.2),
          ),
        );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 60,
          child: TextField(
            controller: _stateCtl,
            textCapitalization: TextCapitalization.characters,
            maxLength: 2,
            decoration: deco('State').copyWith(counterText: ''),
            style: TextStyle(fontFamily: brandFont, fontSize: kFsM),
          ),
        ),
        SizedBox(
          width: 120,
          child: TextField(
            controller: _zipCtl,
            keyboardType: TextInputType.number,
            maxLength: 5,
            decoration: deco('ZIP').copyWith(counterText: ''),
            style: TextStyle(fontFamily: brandFont, fontSize: kFsM),
          ),
        ),
        DropdownButtonFormField<String>(
          value: _daysSupply,
          items: const [
            DropdownMenuItem(value: '30', child: Text('30 days')),
            DropdownMenuItem(value: '60', child: Text('60 days')),
            DropdownMenuItem(value: '90', child: Text('90 days')),
          ],
          onChanged: (v) => setState(() => _daysSupply = v ?? '30'),
          decoration: deco('Days supply'),
          style: TextStyle(fontFamily: brandFont, fontSize: kFsM, color: darkNavy),
        ),
        Theme(
          data: Theme.of(context).copyWith(
            checkboxTheme: CheckboxThemeData(
              fillColor: MaterialStateProperty.resolveWith<Color?>(
                (states) => states.contains(MaterialState.selected) ? coral : Colors.transparent,
              ),
              checkColor: const MaterialStatePropertyAll(Colors.white),
              side: const BorderSide(color: darkNavy, width: 1),
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
            ),
          ),
          child: CheckboxListTile(
            value: _includeCostPlus,
            onChanged: (v) => setState(() => _includeCostPlus = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text('Include cost plus pharmacies', style: TextStyle(fontFamily: brandFont, fontSize: kFsM)),
            contentPadding: EdgeInsets.zero,
            dense: true,
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  void _openFiltersDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        final brandFont = Theme.of(context).textTheme.titleLarge?.fontFamily;
        return AlertDialog(
          backgroundColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          content: SizedBox(
            width: 520,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filters', style: TextStyle(color: darkNavy, fontSize: kFsL, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _filtersRow(brandFont),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: darkNavy,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _drugOverviewCard() {
    return _card(
      title: 'Drug Overview',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('Brand', _drugName),
          _infoRow('Generic', _genericName),
          const SizedBox(height: 6),
          const Text('Tap “Drug information” for full details and all NDCs.', style: TextStyle(color: darkNavy, fontSize: kFsS)),
        ],
      ),
    );
  }

  Widget _planPricingCard() {
    final cols = const [
      'Plan',
      'Total Paid Avg. (Employer + Employee)',
      'Plan Pays Pharmacy Avg',
      'Plan Retains (%)',
    ];
    return _card(
      title: 'Plan Pricing',
      trailing: IconButton(
        icon: const Icon(Icons.info_outline, color: darkNavy),
        onPressed: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Column definitions'),
            content: const Text(
              '• Total Paid Avg (employer and employee) is Net Price.\n'
              '• Plan Pays Pharmacy Avg is Network Rate.\n'
              '• Plan Retains is what is kept by the pharmacy benefit plan — typically referred to as a "Spread".',
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
          ),
        ),
      ),
      child: Table(
        border: TableBorder.all(color: lightGrey, width: 1),
        columnWidths: const {
          0: FlexColumnWidth(1.5),
          1: FlexColumnWidth(1.2),
          2: FlexColumnWidth(1.2),
          3: FlexColumnWidth(0.8),
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Color(0xFFF3F6FA)),
            children: cols.map((c) => Padding(
              padding: const EdgeInsets.all(10),
              child: Text(c, style: const TextStyle(color: Colors.black54, fontSize: kFsS, fontWeight: FontWeight.w700)),
            )).toList(),
          ),
          ..._planPrices.asMap().entries.map((e) {
            final p = e.value;
            final zebra = e.key.isOdd ? const Color(0xFFFAFCFF) : Colors.white;
            return TableRow(children: [
              _cell(p.planName, zebra, alignLeft: true),
              _cell('\$${p.netPrice.toStringAsFixed(2)}', zebra),
              _cell('\$${p.networkRate.toStringAsFixed(2)}', zebra),
              _cell('${p.spreadPct.toStringAsFixed(1)}%', zebra),
            ]);
          }).toList(),
        ],
      ),
    );
  }

  Widget _directToConsumerPricingCard() {
    final cols = const ['Pharmacy', 'Total Paid (Employee)', 'Drug Cost', 'Pharmacy Retains (%)'];
    final rows = [
      {'name': 'NovoCare Direct (Manufacturer)', 'total': 3.00, 'drug': 3.00},
      {'name': 'CostPlusRx (Cost Plus)', 'total': 12.00, 'drug': 10.00},
    ];
    List<TableRow> dataRows = [];
    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      final zebra = i.isOdd ? const Color(0xFFFAFCFF) : Colors.white;
      final total = (r['total'] as double);
      final drug = (r['drug'] as double);
      final retainsPct = ((total - drug) / total * 100);
      dataRows.add(TableRow(children: [
        _cell(r['name'] as String, zebra, alignLeft: true),
        _cell('\$${total.toStringAsFixed(2)}', zebra),
        _cell('\$${drug.toStringAsFixed(2)}', zebra),
        _cell('${retainsPct.toStringAsFixed(1)}%', zebra),
      ]));
    }
    return _card(
      title: 'Direct to Consumer Pharmacy Pricing',
      child: Table(
        border: TableBorder.all(color: lightGrey, width: 1),
        columnWidths: const {0: FlexColumnWidth(1.6), 1: FlexColumnWidth(1.1), 2: FlexColumnWidth(1.1), 3: FlexColumnWidth(1.0)},
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Color(0xFFF3F6FA)),
            children: cols.map((c) => Padding(
              padding: const EdgeInsets.all(10),
              child: Text(c, style: const TextStyle(color: Colors.black54, fontSize: kFsS, fontWeight: FontWeight.w700)),
            )).toList(),
          ),
          ...dataRows,
        ],
      ),
    );
  }

  Widget _alternativesCard() {
    final cols = const ['Alternative', 'Total Paid Avg (Lowest Plan)', 'Total Paid (Lowest D2C)'];
    final rows = const [
      {'alt': 'Zepbound', 'plan': 4.20, 'd2c': 3.00},
      {'alt': 'Ozempic',  'plan': 4.80, 'd2c': 3.00},
    ];
    return _card(
      title: 'Alternatives Pricing',
      child: Table(
        border: TableBorder.all(color: lightGrey, width: 1),
        columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(1.2), 2: FlexColumnWidth(1.0)},
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Color(0xFFF3F6FA)),
            children: cols.map((c) => Padding(
              padding: const EdgeInsets.all(10),
              child: Text(c, style: const TextStyle(color: Colors.black54, fontSize: kFsS, fontWeight: FontWeight.w700)),
            )).toList(),
          ),
          ...rows.asMap().entries.map((e) {
            final zebra = e.key.isOdd ? const Color(0xFFFAFCFF) : Colors.white;
            return TableRow(children: [
              _cell(e.value['alt'] as String, zebra, alignLeft: true),
              _cell('\$${(e.value['plan'] as double).toStringAsFixed(2)}', zebra),
              _cell('\$${(e.value['d2c'] as double).toStringAsFixed(2)}', zebra),
            ]);
          }).toList(),
        ],
      ),
    );
  }

  Widget _cell(String text, Color bg, {bool alignLeft = false}) {
    return Container(
      color: bg,
      padding: const EdgeInsets.all(10),
      alignment: alignLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: Text(text, style: const TextStyle(color: darkNavy, fontSize: kFsM)),
    );
  }

  Widget _employeePaysCard() {
    return _card(
      title: 'Employee Pays',
      child: Column(
        children: _planPrices
            .map(
              (p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(p.planName, style: const TextStyle(color: darkNavy))),
                    SizedBox(
                      width: 140,
                      child: Text('\$${p.employeePays.toStringAsFixed(2)}', textAlign: TextAlign.right),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _costBreakdownCard() {
    Widget row(String label, double pct) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(label, style: const TextStyle(color: darkNavy))),
              Text('${pct.toStringAsFixed(0)}%'),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pct / 100.0,
                minHeight: 8,
                backgroundColor: const Color(0xFFEAEFF3),
                valueColor: const AlwaysStoppedAnimation<Color>(darkNavy),
              ),
            ),
          ],
        ),
      );
    }

    const drugPct = 75.0;
    const feesPct = 25.0;

    return _card(
      title: 'Cost Breakdown (%)',
      child: Column(
        children: [
          row('Drug Costs', drugPct),
          row('Pharmacy Fees', feesPct),
        ],
      ),
    );
  }

  Widget _directToConsumerCard() {
    return _card(
      title: 'Direct to Consumer Pricing',
      child: Column(
        children: const [
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text('LillyDirect (D2C)', style: TextStyle(color: darkNavy)),
            trailing: Text('\$3.00'),
          ),
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text('NovoCare (D2C)', style: TextStyle(color: darkNavy)),
            trailing: Text('\$3.00'),
          ),
        ],
      ),
    );
  }

  Widget _lowestCalloutsStrip() {
    final _PlanPrice lowest = _planPrices.reduce((a, b) => a.avgTotalPaid <= b.avgTotalPaid ? a : b);

    Widget badge(String title, String value) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: darkNavy, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(color: darkNavy)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        children: [
          Expanded(child: badge('Lowest Avg Total Paid', '\$${lowest.avgTotalPaid.toStringAsFixed(2)} — ${lowest.planName}')),
          const SizedBox(width: 12),
          Expanded(child: badge('Lowest D2C Employee Pays', '\$3.00 — LillyDirect / NovoCare')),
        ],
      ),
    );
  }

  Widget _pharmaciesExtremesCard() {
    return _card(
      title: 'Pharmacies (lowest / highest cost)',
      child: Column(
        children: _pharmacyExtremes
            .map(
              (x) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(x.label, style: const TextStyle(color: darkNavy, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(x.pharmacy, style: const TextStyle(color: darkNavy)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${x.networkRate.toStringAsFixed(2)}'),
                        Text(x.planId, style: const TextStyle(color: Colors.black54, fontSize: kFsS)),
                      ],
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ----------------------------- SHARED HELPERS ------------------------------

  Widget _card({required String title, required Widget child, Widget? trailing}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4))],
        border: Border.all(color: const Color(0x11000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(title, style: const TextStyle(color: darkNavy, fontSize: kFsL, fontWeight: FontWeight.w800))),
            if (trailing != null) trailing!,
          ]),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _tableHeader(List<String> cols) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          for (int i = 0; i < cols.length; i++)
            Expanded(
              child: Align(
                alignment: i == 0 ? Alignment.centerLeft : Alignment.centerRight,
                child: Text(
                  cols[i],
                  style: const TextStyle(color: Colors.black54, fontSize: kFsS, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tableRow(List<Widget> cells) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          for (int i = 0; i < cells.length; i++)
            Expanded(
              child: Align(
                alignment: i == 0 ? Alignment.centerLeft : Alignment.centerRight,
                child: cells[i],
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: darkNavy, fontSize: kFsM))),
          Expanded(child: Text(value, style: const TextStyle(color: darkNavy, fontSize: kFsM))),
        ],
      ),
    );
  }
}

// --------------------------------- MODELS ------------------------------------

class _PlanPrice {
  final String planId;
  final String planName;
  final double networkRate;
  final double netPrice;
  final double spreadPct;

  // Whiteboard display fields
  final double avgTotalPaid; // compact $
  final double planPaysPct;  // %
  final double planKeepsPct; // %
  final double employeePays; // $

  const _PlanPrice({
    required this.planId,
    required this.planName,
    required this.networkRate,
    required this.netPrice,
    required this.spreadPct,
    required this.avgTotalPaid,
    required this.planPaysPct,
    required this.planKeepsPct,
    required this.employeePays,
  });
}

class _PharmacyExtreme {
  final String label;
  final String pharmacy;
  final String npi;
  final double networkRate;
  final String planId;

  const _PharmacyExtreme({
    required this.label,
    required this.pharmacy,
    required this.npi,
    required this.networkRate,
    required this.planId,
  });
}