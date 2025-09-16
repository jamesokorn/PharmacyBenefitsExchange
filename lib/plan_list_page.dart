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
  // Multi-select filters
  final List<String> _states = [];
  final List<String> _zips = [];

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
  void dispose() {
    _stateCtl.dispose();
    _empCtl.dispose();
    _zipCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Filters CTA (left)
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
                // Applied filter chips inline (to the right of Filters)
                if (_hasAnyFilter())
                  Expanded(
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
                  )
                else
                  const Spacer(),
                const SizedBox(width: 12),
                // Load Claims CTA (right)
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
                        Text('Claims Loaded', style: TextStyle(color: darkNavy, fontSize: kFsM, fontWeight: FontWeight.w700)),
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
                    child: const Text('Load Claims'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                final plans = [
                  ...mockPlans.where((p) => _includeHybrid ? true : !_isPBXHybrid(p))
                ]..sort(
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
                    final double _displaySpread = _isPBXHybrid(plan) ? 0.0 : plan.rateSpread;

                    return KeyedSubtree(
                      key: ValueKey('${plan.pbm}-${plan.planName}'),
                      child: Card(
                        color: Colors.white,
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
                                    color: skyBlue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: skyBlue, width: 1),
                                  ),
                                  child: const Text('Recommended',
                                      style: TextStyle(color: darkNavy, fontWeight: FontWeight.w700, fontSize: kFsS)),
                                ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Left details column
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // PBM name (left)
                                        Text(
                                          plan.pbm,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: kFsL, color: darkNavy),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        // Plan name under PBM name
                                        Text(
                                          plan.planName,
                                          style: const TextStyle(fontSize: kFsS, color: Color(0xFF5A7B81)),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Spread Rate: ${(_displaySpread * 100).toStringAsFixed(2)}%',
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
                                        if (!_isPBXHybrid(plan) && !_isOptimizePBM(plan))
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
                                  // Pricing stack on the right (consistent width & alignment)
                                  SizedBox(
                                    width: 180, // standardize width so numbers align across cards
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // $Cost (same size as PBM name)
                                        Text(
                                          fmt.fmtCurrency(plan.netEmployerSpend),
                                          style: const TextStyle(fontSize: kFsL, fontWeight: FontWeight.w800, color: darkNavy),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.right,
                                        ),
                                        const SizedBox(height: 2),
                                        // Calculated Spend (muted subtext color)
                                        const Text(
                                          'Calculated Spend',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(fontSize: kFsS, fontWeight: FontWeight.w400, color: Color(0xFF5A7B81)),
                                        ),
                                        const SizedBox(height: 2),
                                        // % change vs last year
                                        Text(
                                          '${fmt.signedPct(plan.rateSpreadCompPct)} vs last year',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(fontSize: 14, color: darkNavy),
                                        ),
                                      ],
                                    ),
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
                                      side: const BorderSide(color: darkNavy, width: 1),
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

    if (_empCtl.text.trim().isNotEmpty) {
      chips.add(_chip('Employees: ${_empCtl.text.trim()}', onClear: () => setState(() => _empCtl.clear())));
    }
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