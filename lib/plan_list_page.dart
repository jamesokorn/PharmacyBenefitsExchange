import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'models/plan.dart';
import 'utils/format.dart' as fmt;
import 'widgets/plan_search_form.dart';
import 'widgets/site_header.dart';


class PlanListPage extends StatefulWidget {
  const PlanListPage({super.key});

  @override
  State<PlanListPage> createState() => _PlanListPageState();
}

class _PlanListPageState extends State<PlanListPage> {
  void _goToCompare() {
    // Build the selected plan list using current filters
    final List<Plan> all = [
      ...mockPlans.where((p) => _includeHybrid ? true : !_isPBXHybrid(p))
    ];
    final selected = all.where((p) => _compareSelections.contains('${p.pbm}-${p.planName}')).toList();
    Navigator.pushNamed(
      context,
      '/compare',
      arguments: {
        'plans': selected,
        'employees': int.tryParse(_empCtl.text.replaceAll(',', '').trim()),
        'state': _stateCtl.text.trim(),
        'claimsLoaded': _claimsLoaded,
      },
    );
  }
  // Typography & layout standards
  static const double _fsPageHeader = 22;
  static const double _fsTable = 14;
  static const double _fsSmall = 12;
  static const double _tableMinWidth = 1300; // require horizontal scroll only on smaller widths
  Widget _gridHeader() {
    return Container(
      decoration: BoxDecoration(
        color: darkNavy,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          // Plan
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Plan',
                  style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: _fsTable)),
            ),
          ),
          // Total cost (sortable)
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: () => _toggleSort('cost'),
              child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                Tooltip(
                  message: 'Total cost: total annual cost to the employer. Formula: Sum of modeled net employer spend across all claims in the plan year.',
                  child: Text('Total cost',
                      style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: _fsTable)),
                ),
                const SizedBox(width: 4),
                _sortIcon('cost', color: Colors.white),
              ]),
            ),
          ),
          // PMPM (sortable)
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: () => _toggleSort('pmpm'),
              child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                Tooltip(
                  message: 'PMPM: per member per month cost. Formula: Total annual employer cost ÷ members ÷ 12.',
                  child: Text('PMPM',
                      style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: _fsTable)),
                ),
                const SizedBox(width: 4),
                _sortIcon('pmpm', color: Colors.white),
              ]),
            ),
          ),
          // Spread (sortable)
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: () => _toggleSort('spread'),
              child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                Tooltip(
                  message: 'Benefit spread: indicates administrator margin. Formula: (Network rate − Net price) ÷ Net price.',
                  child: Text('Spread',
                      style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: _fsTable)),
                ),
                const SizedBox(width: 4),
                _sortIcon('spread', color: Colors.white),
              ]),
            ),
          ),
          // Compare (moved near CTA)
          SizedBox(
            width: 90,
            child: Align(
              alignment: Alignment.center,
              child: Text('Compare',
                  style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: _fsTable)),
            ),
          ),
          // Learn More CTA column: blank header retained
          const Expanded(flex: 2, child: SizedBox()),
        ],
      ),
    );
  }

  String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';
  String _pctOrDash(double? v) => v == null ? '—' : '${(v * 100).toStringAsFixed(1)}%';

  Widget _gridRow({
    required Plan plan,
    required String planId,
    required double netPmpmCalc,
    required int index,
  }) {
    final bool selected = _compareSelections.contains(planId);
    final bool isHybrid = _isPBXHybrid(plan);
    final double spread = isHybrid ? 0.0 : plan.rateSpread;
    final bool isHover = _hoverIndex == index;
    final Color base = index % 2 == 0 ? Colors.white : Colors.grey.shade50;
    return MouseRegion(
      onEnter: (_) => setState(() => _hoverIndex = index),
      onExit: (_) => setState(() => _hoverIndex = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isHover ? base.withOpacity(0.98) : base,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: isHover
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Plan
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plan.pbm, style: const TextStyle(fontSize: _fsTable, color: darkNavy, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(plan.planName, style: const TextStyle(color: darkNavy, fontSize: _fsSmall)),
                ],
              ),
            ),
            // Total cost (+ YoY)
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '\$${fmt.formatNumber(plan.netEmployerSpend.toInt())}',
                      style: const TextStyle(color: darkNavy, fontSize: _fsTable),
                    ),
                    const SizedBox(width: 6),
                    Builder(builder: (_) {
                      final double yoy = plan.rateSpreadCompPct ?? 0.0; // YoY % change in cost
                      final bool down = yoy < 0;
                      final Color c = down ? Colors.green : coral;
                      final String sign = down ? '' : '+';
                      return Text(
                        '(${sign}${(yoy * 100).toStringAsFixed(1)}%)',
                        style: TextStyle(fontSize: _fsSmall, color: c),
                      );
                    }),
                  ],
                ),
              ),
            ),
            // PMPM
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  netPmpmCalc > 0 ? '\$${netPmpmCalc.toStringAsFixed(2)}' : '—',
                  style: const TextStyle(color: darkNavy, fontSize: _fsTable),
                ),
              ),
            ),
            // Benefit spread
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(_pct(spread), style: const TextStyle(color: darkNavy, fontSize: _fsTable)),
              ),
            ),
            // Compare (moved near CTA)
            SizedBox(
              width: 90,
              child: Center(
                child: Checkbox(
                  value: selected,
                  activeColor: coral,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        if (_compareSelections.length >= 3) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('You can compare up to 3 plans.')),
                          );
                        } else {
                          _compareSelections.add(planId);
                        }
                      } else {
                        _compareSelections.remove(planId);
                      }
                    });
                  },
                ),
              ),
            ),
            // Learn More CTA (right aligned)
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: skyBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  child: const Text('Learn More'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // Multi-select filters
  final List<String> _states = [];
  final List<String> _zips = [];
  // Selection set for compare
  final Set<String> _compareSelections = <String>{};

  // Employer/company name from route args
  String _companyName = '';

  // Helpers to add tokens from a TextField on submit
  void _addStateToken(String raw, void Function(void Function()) setDialogState) {
    final v = raw.trim().toUpperCase();
    if (v.isEmpty) return;
    if (!_states.contains(v)) {
      setDialogState(() => _states.add(v));
    }
  }
  void _addZipToken(String raw, void Function(void Function()) setDialogState) {
    final v = raw.trim();
    if (v.isEmpty) return;
    if (!_zips.contains(v)) {
      setDialogState(() => _zips.add(v));
    }
  }
  void _removeState(String s) => setState(() => _states.remove(s));
  void _removeZip(String s) => setState(() => _zips.remove(s));
  bool _isExpressPBM(Plan p) => p.pbm.trim().toLowerCase() == 'express pbm';
  bool _isPBXHybrid(Plan p) {
    final n = p.pbm.trim().toLowerCase();
    return n == 'pharmacy benefits exchange';
  }
  bool _isOptimizePBM(Plan p) => p.pbm.trim().toLowerCase() == 'optimize pbm';
  final TextEditingController _stateCtl = TextEditingController();
  final TextEditingController _empCtl = TextEditingController();
  // New filter state and controllers
  final TextEditingController _zipCtl = TextEditingController();
  bool _includeHybrid = true; // include hybrid plans by default
  String _glp1Strategy = 'None';
  final List<String> _glp1Options = ['None', 'Exclude GLP-1s', 'Manufacturer Direct', 'Limit to diabetes only'];
  bool _claimsLoaded = false;
  bool _argsApplied = false; // ensure we only read route args once
  // Sorting + hover state
  String _sortKey = 'cost'; // 'cost' | 'spread' | 'pmpm'
  bool _sortAsc = true;
  int _hoverIndex = -1;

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
      final employer = args['employer'];
      if (employer is String && employer.trim().isNotEmpty) {
        _companyName = employer.trim();
      }
    }
    _argsApplied = true;
  }

  @override
  void dispose() {
    _stateCtl.dispose();
    _empCtl.dispose();
    _zipCtl.dispose();
    super.dispose();
  }

  List<Plan> _sortedPlans(List<Plan> plans, int? empCount) {
    int cmp(num a, num b) => a.compareTo(b);
    int dir = _sortAsc ? 1 : -1;

    return [...plans]..sort((a, b) {
      switch (_sortKey) {
        case 'spread':
          final sa = _isPBXHybrid(a) ? 0.0 : a.rateSpread;
          final sb = _isPBXHybrid(b) ? 0.0 : b.rateSpread;
          return dir * cmp(sa, sb);
        case 'pmpm':
          final da = (empCount != null && empCount > 0) ? (a.netEmployerSpend / empCount / 12.0) : 0.0;
          final db = (empCount != null && empCount > 0) ? (b.netEmployerSpend / empCount / 12.0) : 0.0;
          return dir * cmp(da, db);
        case 'cost':
        default:
          return dir * cmp(a.netEmployerSpend, b.netEmployerSpend);
      }
    });
  }

  void _toggleSort(String key) {
    setState(() {
      if (_sortKey == key) {
        _sortAsc = !_sortAsc;
      } else {
        _sortKey = key;
        _sortAsc = true;
      }
    });
  }

  Widget _sortIcon(String key, {Color color = darkNavy}) {
    if (_sortKey != key) return const SizedBox.shrink();
    return Icon(_sortAsc ? Icons.arrow_drop_up : Icons.arrow_drop_down,
        size: 18, color: color);
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final titleText = _companyName.isNotEmpty
        ? 'Plan results for $_companyName'
        : 'Plan results';
    return Scaffold(
      backgroundColor: Colors.grey.shade50, // very faint light grey
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SiteHeader(
          showBack: canPop,
          logoAsset: 'assets/pbx_logo_header.png',
          menuIcon: Icons.dehaze,
          menuItems: const [
            PopupMenuItem(value: 'Search Prices', child: Text('Search Prices')),
            PopupMenuItem(value: 'Manage Benefit', child: Text('Manage Benefit')),
            PopupMenuItem(value: 'Account', child: Text('Account')),
          ],
          onBack: () => Navigator.of(context).maybePop(),
          onMenuSelect: (value) {
            if (value == 'Search Prices') {
              Navigator.of(context).pushNamed('/');
            } else if (value == 'Manage Benefit') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Manage Benefit (coming soon).')),
              );
            } else if (value == 'Account') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account (coming soon).')),
              );
            }
          },
        ),
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title row with right-justified CTAs
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        titleText,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: _fsPageHeader,
                          color: darkNavy,
                        ),
                      ),
                    ),
                    // Right-justified CTAs
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: darkNavy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                        elevation: 0,
                        minimumSize: const Size(120, 36),
                      ),
                      onPressed: _showSearchDialog,
                      child: const Text('Filters'),
                    ),
                    const SizedBox(width: 10),
                    if (_claimsLoaded)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.check_circle, color: coral, size: 20),
                            SizedBox(width: 8),
                            Text('Claims loaded', style: TextStyle(color: darkNavy, fontSize: kFsM, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      )
                    else
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: skyBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
                          elevation: 0,
                          minimumSize: const Size(140, 36),
                        ),
                        onPressed: () {
                          setState(() => _claimsLoaded = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mock claims loaded.')),
                          );
                        },
                        child: const Text('Load claims'),
                      ),
                  ],
                ),
              ),
              // Directions under the title
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: Text(
                  'Click "Compare" to analyze additional details for up to three plans or click "Learn more" to get an indepth view of a plan',
                  style: TextStyle(fontSize: _fsTable, color: Colors.black54),
                ),
              ),
              // Chips row (if any filter is applied)
              if (_hasAnyFilter())
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _appliedFilterChips()
                          .map((w) => Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: w,
                              ))
                          .toList(),
                    ),
                  ),
                ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final rawPlans = [
                      ...mockPlans.where((p) => _includeHybrid ? true : !_isPBXHybrid(p))
                    ];
                    // Compute the employee count and PMPM outside loop
                    final int? empCount = int.tryParse(_empCtl.text.replaceAll(',', '').trim());
                    final plans = _sortedPlans(rawPlans, empCount);

                    return Scrollbar(
                      child: CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                            sliver: SliverPersistentHeader(
                              pinned: true,
                              delegate: _PinnedHeaderDelegate(
                                child: _gridHeader(),
                                height: 48,
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                            sliver: SliverList.separated(
                              itemBuilder: (context, index) {
                                final plan = plans[index];
                                final String planId = '${plan.pbm}-${plan.planName}';
                                final double netPmpmCalc = (empCount != null && empCount > 0)
                                    ? (plan.netEmployerSpend / empCount / 12.0)
                                    : 0.0;
                                return _gridRow(plan: plan, planId: planId, netPmpmCalc: netPmpmCalc, index: index);
                              },
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemCount: plans.length,
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(height: _compareSelections.isNotEmpty ? 72 : 0),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_compareSelections.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Material(
                elevation: 10,
                color: darkNavy,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      Text(
                        'Compare (${_compareSelections.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() => _compareSelections.clear()),
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        child: const Text('Clear'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _compareSelections.length >= 2 ? _goToCompare : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: coral,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: const Text('Compare'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _labeledField({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: darkNavy, fontSize: kFsM - 1),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
          const SizedBox(height: 6),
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

  Widget _badge(String text) {
    final bool isRisk = text.contains('Risk');
    if (text == 'Recommended') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: skyBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: skyBlue, width: 1),
        ),
        child: const Text('Recommended',
            style: TextStyle(color: darkNavy, fontWeight: FontWeight.w700, fontSize: kFsS)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isRisk
            ? coral.withOpacity(0.1)
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isRisk ? coral : darkNavy),
      ),
      child: Text(
        text == 'Rate Spread Comparison' ? 'Industry Comparison' : text,
        style: TextStyle(
          fontSize: kFsS,
          color: darkNavy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return SingleChildScrollView(
                  child: Form(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Filter Plans',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: darkNavy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _labeledField(
                          label: 'Number of employees',
                          child: TextField(
                            controller: _empCtl,
                            keyboardType: TextInputType.number,
                            decoration: _pillDecoration('Enter number of employees'),
                          ),
                        ),
                        _labeledField(
                          label: 'States',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _stateCtl,
                                textInputAction: TextInputAction.done,
                                decoration: _pillDecoration('Add state (e.g., MI)'),
                                onSubmitted: (v) => _addStateToken(v, setDialogState),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: _states
                                    .map((s) => InputChip(
                                          label: Text(s),
                                          onDeleted: () => setDialogState(() => _states.remove(s)),
                                          backgroundColor: Colors.grey.shade200,
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        _labeledField(
                          label: 'Zipcodes',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: _zipCtl,
                                textInputAction: TextInputAction.done,
                                keyboardType: TextInputType.number,
                                decoration: _pillDecoration('Add zipcode'),
                                onSubmitted: (v) => _addZipToken(v, setDialogState),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: _zips
                                    .map((z) => InputChip(
                                          label: Text(z),
                                          onDeleted: () => setDialogState(() => _zips.remove(z)),
                                          backgroundColor: Colors.grey.shade200,
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        CheckboxListTile(
                          value: _includeHybrid,
                          onChanged: (val) {
                            setDialogState(() {
                              _includeHybrid = val ?? false;
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                            'Include hybrid pharmacy benefit plans',
                            style: TextStyle(color: darkNavy, fontSize: kFsM),
                          ),
                          activeColor: coral,
                          checkColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                        ),
                        _labeledField(
                          label: 'GLP‑1 carve out strategy',
                          child: DropdownButtonFormField<String>(
                            value: _glp1Strategy,
                            items: _glp1Options
                                .map((opt) => DropdownMenuItem<String>(
                                      value: opt,
                                      child: Text(opt),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              setDialogState(() {
                                if (val != null) _glp1Strategy = val;
                              });
                            },
                            decoration: _inputDecoration('Select strategy'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                              },
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: darkNavy,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                setState(() {
                                  // Update filters from dialog fields (already bound)
                                });
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Filters applied.')),
                                );
                              },
                              child: const Text('Apply Filters'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  InputDecoration _pillDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFB0B8BF), fontSize: kFsS),
        prefixIcon: const Icon(Icons.search, color: darkNavy),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Color(0xFFD3D3D3), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: const BorderSide(color: Color(0xFFD3D3D3), width: 1.2),
        ),
      );

  bool _hasAnyFilter() =>
      (_empCtl.text.trim().isNotEmpty) ||
      _states.isNotEmpty ||
      _zips.isNotEmpty ||
      !_includeHybrid ||
      _glp1Strategy != 'None';

  List<Widget> _appliedFilterChips() {
    final List<Widget> chips = [];
    // Removed "Number of employees" chip per instructions
    // if (_empCtl.text.trim().isNotEmpty) {
    //   chips.add(_chip('Employees: ${_empCtl.text.trim()}', onClear: () => setState(() => _empCtl.clear())));
    // }
    for (final s in _states) {
      chips.add(_chip('State: $s', onClear: () => _removeState(s)));
    }
    for (final z in _zips) {
      chips.add(_chip('Zip: $z', onClear: () => _removeZip(z)));
    }
    if (!_includeHybrid) {
      chips.add(_chip('Exclude Hybrid', onClear: () => setState(() => _includeHybrid = true)));
    }
    if (_glp1Strategy != 'None') {
      chips.add(_chip('GLP-1: $_glp1Strategy', onClear: () => setState(() => _glp1Strategy = 'None')));
    }
    return chips;
  }

  Widget _chip(String label, {required VoidCallback onClear}) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: kFsS, color: darkNavy, fontWeight: FontWeight.w600)),
      backgroundColor: Colors.grey.shade200,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: darkNavy),
        borderRadius: BorderRadius.circular(10),
      ),
      deleteIconColor: darkNavy,
      onDeleted: onClear,
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;
  _PinnedHeaderDelegate({required this.child, this.height = 48});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      elevation: overlapsContent ? 2 : 0,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}