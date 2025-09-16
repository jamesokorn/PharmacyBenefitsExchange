import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:flutter/services.dart';
import 'drug_details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    // Logo (same width as component)
                    SizedBox(
                      width: 520,
                      child: Image.asset('assets/pbx_logo.png', fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 48),

                    // Search component (fixed width to avoid layout jumps)
                    SizedBox(
                      width: 520,
                      child: NdcSearchForm(
                        fetchSuggestions: (normalized) async {
                          // Demo suggestions only — swap with your repository/API
                          final isDigits = RegExp(r'^[0-9]{10,11}$').hasMatch(normalized);
                          final demo = <DrugSuggestion>[
                            DrugSuggestion('Wegovy', '00012345678'),
                            DrugSuggestion('semaglutide', '00012345679'),
                            DrugSuggestion('atorvastatin 20 mg', '00098765432'),
                            DrugSuggestion('sertraline 50 mg', '00111222330'),
                          ];
                          if (normalized.isEmpty) return const <DrugSuggestion>[];
                          if (isDigits) {
                            return demo.where((d) => d.ndc.startsWith(normalized)).toList();
                          }
                          return demo
                              .where((d) => d.name.toLowerCase().contains(normalized.toLowerCase()))
                              .toList();
                        },
                        onSubmit: (q) {
                          if (q.isQuestion) {
                            // Handled inside NdcSearchForm (typing animation). Do nothing here.
                            return;
                          }
                          if (q.isPlanSearch) {
                            Navigator.of(context).pushNamed('/planList', arguments: q);
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const DrugDetailsPage(),
                                settings: RouteSettings(arguments: q),
                              ),
                            );
                          }
                        },
                        initialIncludeCostPlus: false,
                        hintText: 'Search by drug name or NDC',
                        compact: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NdcSearchQuery {
  final String queryText;
  final bool isNdc;
  final bool includeCostPlus;
  final bool isPlanSearch; // true => plan pricing, false => drug pricing
  final DrugSuggestion? chosen;
  final bool isQuestion;

  NdcSearchQuery({
    required this.queryText,
    required this.isNdc,
    required this.includeCostPlus,
    this.isPlanSearch = false,
    this.chosen,
    this.isQuestion = false,
  });
}

class DrugSuggestion {
  final String name;
  final String ndc;

  DrugSuggestion(this.name, this.ndc);
}

class NdcSearchForm extends StatefulWidget {
  final Future<List<DrugSuggestion>> Function(String normalized) fetchSuggestions;
  final void Function(NdcSearchQuery) onSubmit;
  final bool initialIncludeCostPlus;
  final String hintText;
  final bool compact;

  const NdcSearchForm({
    super.key,
    required this.fetchSuggestions,
    required this.onSubmit,
    this.initialIncludeCostPlus = false,
    this.hintText = 'Search by drug name or NDC',
    this.compact = false,
  });

  @override
  State<NdcSearchForm> createState() => _NdcSearchFormState();
}

class _NdcSearchFormState extends State<NdcSearchForm> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _empController = TextEditingController();
  final TextEditingController _askController = TextEditingController();
  TextEditingController? _drugFieldCtl;

  bool _includeCostPlus = false;
  bool _planMode = true; // default to Plan search
  bool _askMode = false;
  bool _includeHybrid = false;
  String _answerTextDisplayed = '';
  String _answerFull = '';
  bool _showAskSuggestions = true;

  @override
  void initState() {
    super.initState();
    _includeCostPlus = widget.initialIncludeCostPlus;
  }

  @override
  void dispose() {
    _controller.dispose();
    _empController.dispose();
    _askController.dispose();
    super.dispose();
  }

  bool _looksLikeNdc(String input) {
    final digits = _onlyDigits(input);
    return digits.length == 11 || digits.length == 10;
  }

  String _onlyDigits(String input) => input.replaceAll(RegExp(r'\D'), '');

  Future<void> _typeAnswer(String text) async {
    setState(() {
      _answerTextDisplayed = '';
      _answerFull = text;
    });
    // Typewriter effect
    final chars = text.characters;
    for (final ch in chars) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 30));
      setState(() => _answerTextDisplayed += ch);
    }
  }

  static const Map<String, String> _qa = {
    'what is a transparent pbm':
        'A transparent PBM is paid a clear administrative fee instead of making money from hidden spreads. It passes through the pharmacy reimbursement and manufacturer rebates to the plan as contracted, discloses all revenue streams (e.g., admin fees, data fees), and gives the plan audit rights and reporting. The goal is fee-for-service alignment—no spread pricing, no undisclosed retention—so the plan can see total drug cost and how savings are produced.',
    'what is net price':
        'Net price is the plan’s effective cost of a drug after all post‑point‑of‑sale adjustments—manufacturer rebates, price‑protection and inflation payments, admin fees, and any other concessions—are applied to the negotiated reimbursement. It differs from the member’s point‑of‑sale price and from list prices like WAC. Net price is what ultimately drives pharmacy spend and trend for the plan.',
  };

  void _submitFromText() {
    if (_planMode) {
      final empRaw = _empController.text.trim();
      final payload = [
        if (empRaw.isNotEmpty) 'employees=$empRaw',
        if (_includeHybrid) 'hybrid=1',
      ].join('&');

      if (payload.isEmpty) return;
      widget.onSubmit(
        NdcSearchQuery(
          queryText: payload, // e.g., "employees=500&hybrid=1"
          isNdc: false,
          includeCostPlus: false, // not applicable to plan search
          isPlanSearch: true,
        ),
      );
      return;
    }
    else if (_askMode) {
      final raw = _askController.text.trim();
      if (raw.isEmpty) return;
      final key = raw.toLowerCase();
      final answer = _qa[key] ??
          'Let me think about that… here\'s a short overview while I gather more detail.';
      setState(() => _showAskSuggestions = false); // hide CTAs on submit, too
      _typeAnswer(answer);
      return;
    }

    // Drug mode
    final raw = (_drugFieldCtl?.text ?? _controller.text).trim();
    if (raw.isEmpty) return;

    final isNdc = _looksLikeNdc(raw);
    widget.onSubmit(
      NdcSearchQuery(
        queryText: isNdc ? _onlyDigits(raw) : raw,
        isNdc: isNdc,
        includeCostPlus: _includeCostPlus,
        isPlanSearch: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brandFont = Theme.of(context).textTheme.titleLarge?.fontFamily;
    const double smallFontSize = 13;
    const darkNavyHex = Color(0xFF1B2B34);
    const lightGreyHex = Color(0xFFD3D3D3);
    const coralHex = Color(0xFFFF6B6B);
    const skyBlueHex = Color(0xFF4AA8FF);
    const double checkboxPlaceholderHeight = 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CTAs side-by-side (content width)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Plan CTA FIRST (selected by default)
            (_planMode)
                ? FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: skyBlueHex,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                      textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    onPressed: () => setState(() {
                      _planMode = true;
                      _askMode = false;
                      _showAskSuggestions = true;
                      _answerTextDisplayed = '';
                      _answerFull = '';
                    }),
                    child: const Text('Search benefit plans'),
                  )
                : OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkNavyHex,
                      side: const BorderSide(color: lightGreyHex),
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                      textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    onPressed: () => setState(() {
                      _planMode = true;
                      _askMode = false;
                      _showAskSuggestions = true;
                      _answerTextDisplayed = '';
                      _answerFull = '';
                    }),
                    child: const Text('Search benefit plans'),
                  ),
            const SizedBox(width: 12),
            // Drug CTA SECOND
            (!_planMode && !_askMode)
                ? FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: skyBlueHex,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                      textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    onPressed: () => setState(() {
                      _planMode = false;
                      _askMode = false;
                      _showAskSuggestions = true;
                      _answerTextDisplayed = '';
                      _answerFull = '';
                    }),
                    child: const Text('Search drug prices'),
                  )
                : OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkNavyHex,
                      side: const BorderSide(color: lightGreyHex),
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                      textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    onPressed: () => setState(() {
                      _planMode = false;
                      _askMode = false;
                      _showAskSuggestions = true;
                      _answerTextDisplayed = '';
                      _answerFull = '';
                    }),
                    child: const Text('Search drug prices'),
                  ),
            const SizedBox(width: 12),
            // Ask a question CTA THIRD
            (_askMode)
                ? FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: skyBlueHex,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                      textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    onPressed: () => setState(() {
                      _planMode = false;
                      _askMode = true;
                      _showAskSuggestions = true;
                      _answerTextDisplayed = '';
                      _answerFull = '';
                    }),
                    child: const Text('Ask a question'),
                  )
                : OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkNavyHex,
                      side: const BorderSide(color: lightGreyHex),
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                      textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    onPressed: () => setState(() {
                      _planMode = false;
                      _askMode = true;
                      _showAskSuggestions = true;
                      _answerTextDisplayed = '';
                      _answerFull = '';
                    }),
                    child: const Text('Ask a question'),
                  ),
          ],
        ),

        const SizedBox(height: 18),

        // Input area panel (fixed height to avoid layout jumps)
        SizedBox(
          height: 320,
          child: Builder(
            builder: (context) {
              if (_planMode) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plan: number of employees (same pill style)
                    TextField(
                      controller: _empController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: 'Enter number of employees',
                        hintStyle: TextStyle(color: Colors.grey[500], fontSize: smallFontSize, fontFamily: brandFont),
                        // prefixIcon removed
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: lightGreyHex, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: lightGreyHex, width: 1.2),
                        ),
                      ),
                      style: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                    ),
                    // Add gap to mirror ask-mode gap
                    const SizedBox(height: 6),
                    // Hybrid checkbox (navy outline when unchecked, coral when checked)
                    Theme(
                      data: Theme.of(context).copyWith(
                        checkboxTheme: CheckboxThemeData(
                          fillColor: MaterialStateProperty.resolveWith<Color?>(
                            (states) => states.contains(MaterialState.selected) ? coralHex : Colors.transparent,
                          ),
                          checkColor: const MaterialStatePropertyAll(Colors.white),
                          side: const BorderSide(color: darkNavyHex, width: 1),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
                        ),
                      ),
                      child: CheckboxListTile(
                        value: _includeHybrid,
                        onChanged: (v) => setState(() => _includeHybrid = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text('Include hybrid pharmacy benefit plans',
                            style: TextStyle(fontFamily: brandFont, fontSize: smallFontSize)),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        tileColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: darkNavyHex,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                        ),
                        onPressed: _submitFromText,
                        child: const Text('Search'),
                      ),
                    ),
                  ],
                );
              } else if (_askMode) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ask a question input, now with send button like ChatGPT
                    TextField(
                      controller: _askController,
                      decoration: InputDecoration(
                        hintText: 'Enter your question',
                        hintStyle: TextStyle(color: Colors.grey[500], fontSize: smallFontSize, fontFamily: brandFont),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: lightGreyHex, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(color: lightGreyHex, width: 1.2),
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: IconButton(
                            onPressed: _submitFromText,
                            icon: CircleAvatar(
                              backgroundColor: coralHex,
                              radius: 14,
                              child: const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                        suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                      style: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitFromText(),
                      minLines: 1,
                      maxLines: 1,
                    ),
                    // Small gap before prompt CTAs
                    const SizedBox(height: 6),
                    // Common question buttons (now FilledButton, styled) shown only if _showAskSuggestions
                    if (_showAskSuggestions)
                      Row(
                        children: [
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: darkNavyHex,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize, fontWeight: FontWeight.w600),
                            ),
                            onPressed: () {
                              setState(() {
                                _planMode = false;
                                _askMode = true;
                                _askController.text = 'What is a transparent PBM';
                                _showAskSuggestions = false;
                              });
                              _typeAnswer(_qa['what is a transparent pbm']!);
                            },
                            child: const Text('What is a transparent PBM'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: darkNavyHex,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize, fontWeight: FontWeight.w600),
                            ),
                            onPressed: () {
                              setState(() {
                                _planMode = false;
                                _askMode = true;
                                _askController.text = 'What is net price';
                                _showAskSuggestions = false;
                              });
                              _typeAnswer(_qa['what is net price']!);
                            },
                            child: const Text('What is net price'),
                          ),
                        ],
                      ),
                    if (_answerTextDisplayed.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.zero,
                          child: Text(
                            _answerTextDisplayed,
                            style: const TextStyle(
                              color: darkNavyHex,
                              fontSize: 14,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const SizedBox(height: 48),
                  ],
                );
              } else {
                // Drug/NDC search mode
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TypeAheadField<DrugSuggestion>(
                      hideOnEmpty: true,
                      hideWithKeyboard: false,
                      suggestionsCallback: (pattern) async {
                        final normalized =
                            _looksLikeNdc(pattern) ? _onlyDigits(pattern) : pattern.toLowerCase().trim();
                        return widget.fetchSuggestions(normalized);
                      },
                      builder: (context, controller, focusNode) {
                        _drugFieldCtl = controller;
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          decoration: InputDecoration(
                            hintText: 'Enter drug name or NDC',
                            hintStyle: TextStyle(color: Colors.grey[500], fontSize: smallFontSize, fontFamily: brandFont),
                            // prefixIcon removed
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(28),
                              borderSide: const BorderSide(color: lightGreyHex, width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(28),
                              borderSide: const BorderSide(color: lightGreyHex, width: 1.2),
                            ),
                          ),
                          style: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _submitFromText(),
                        );
                      },
                      itemBuilder: (context, suggestion) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.medication_outlined),
                          title: Text(
                            suggestion.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                          ),
                        );
                      },
                      onSelected: (suggestion) {
                        _controller.text = suggestion.name;
                        if (_drugFieldCtl != null) _drugFieldCtl!.text = suggestion.name;
                        widget.onSubmit(
                          NdcSearchQuery(
                            queryText: suggestion.ndc,
                            isNdc: true,
                            includeCostPlus: _includeCostPlus,
                            isPlanSearch: false,
                            chosen: suggestion,
                          ),
                        );
                      },
                    ),
                    // Add gap before checkbox to match plan/ask modes
                    const SizedBox(height: 6),
                    // Cost Plus checkbox (same styling)
                    Theme(
                      data: Theme.of(context).copyWith(
                        checkboxTheme: CheckboxThemeData(
                          fillColor: MaterialStateProperty.resolveWith<Color?>(
                            (states) => states.contains(MaterialState.selected) ? coralHex : Colors.transparent,
                          ),
                          checkColor: const MaterialStatePropertyAll(Colors.white),
                          side: const BorderSide(color: darkNavyHex, width: 1),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
                        ),
                      ),
                      child: CheckboxListTile(
                        value: _includeCostPlus,
                        onChanged: (v) => setState(() => _includeCostPlus = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text('Include cost plus pharmacies',
                            style: TextStyle(fontFamily: brandFont, fontSize: smallFontSize)),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        tileColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: darkNavyHex,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          textStyle: TextStyle(fontFamily: brandFont, fontSize: smallFontSize),
                        ),
                        onPressed: _submitFromText,
                        child: const Text('Search'),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ),

        // (Removed global Search CTA block after the panel.)
      ],
    );
  }
}