import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

/// Represents one suggestion row in the autocomplete list.
class DrugSuggestion {
  final String ndc;                  // 10–11 digits (normalized digits only)
  final String proprietaryName;      // Brand (e.g., Wegovy)
  final String nonproprietaryName;   // Generic (e.g., semaglutide)
  final String strength;             // e.g., 0.25 mg/0.5 mL pen

  const DrugSuggestion({
    required this.ndc,
    required this.proprietaryName,
    required this.nonproprietaryName,
    required this.strength,
  });

  /// Primary display line for the suggestion.
  String get title =>
      proprietaryName.isNotEmpty ? proprietaryName : nonproprietaryName;

  /// Secondary display information line.
  String get subtitle => [
        if (nonproprietaryName.isNotEmpty) nonproprietaryName,
        if (strength.isNotEmpty) strength,
        if (ndc.isNotEmpty) 'NDC $ndc',
      ].join(' • ');
}

/// Search payload that bubbles up when the user submits.
class NdcSearchQuery {
  final String queryText;        // what user typed or selected
  final bool isNdc;              // whether queryText is an NDC (normalized digits)
  final bool includeCostPlus;    // checkbox value
  final DrugSuggestion? chosen;  // selected suggestion (if any)

  const NdcSearchQuery({
    required this.queryText,
    required this.isNdc,
    required this.includeCostPlus,
    this.chosen,
  });
}

/// A search widget for the home screen:
///  - Label: "Search benefit drug prices"
///  - One autocomplete box that accepts drug name OR NDC
///  - Checkbox: "Include cost plus pharmacies"
///  - Optional Search button (Enter/Return also submits)
///
/// Styling is kept minimal and responsive so it can inherit your app theme.
class NdcSearchForm extends StatefulWidget {
  const NdcSearchForm({
    super.key,
    required this.fetchSuggestions,
    required this.onSubmit,
    this.initialIncludeCostPlus = false,
    this.hintText = 'Search by drug name or NDC',
    this.debounce = const Duration(milliseconds: 220),
    this.compact = false, // if true, slightly tighter vertical spacing
  });

  /// Fetch suggestions (name or NDC) for the typeahead.
  /// The input will be normalized already:
  ///  - NDC → digits only (10–11 digits)
  ///  - Name → lowercase, single-spaced
  final Future<List<DrugSuggestion>> Function(String normalizedQuery)
      fetchSuggestions;

  /// Callback when the user submits the search.
  final void Function(NdcSearchQuery query) onSubmit;

  final bool initialIncludeCostPlus;
  final String hintText;
  final Duration debounce;
  final bool compact;

  @override
  State<NdcSearchForm> createState() => _NdcSearchFormState();
}

class _NdcSearchFormState extends State<NdcSearchForm> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _includeCostPlus = false;

  @override
  void initState() {
    super.initState();
    _includeCostPlus = widget.initialIncludeCostPlus;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ---------------------------
  // Normalization helpers
  // ---------------------------
  String _onlyDigits(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

  bool _looksLikeNdc(String input) {
    final digits = _onlyDigits(input);
    // Commonly 10–11 at search time; your store can canonicalize to 11 as needed.
    return digits.length >= 10 && digits.length <= 11;
  }

  /// Normalize the query string for your repository:
  ///  - NDC → digits only
  ///  - Name → lowercase / collapsed whitespace
  String _normalizeQuery(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    if (_looksLikeNdc(trimmed)) return _onlyDigits(trimmed);
    return trimmed.replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  void _submitFromText() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return;
    final isNdc = _looksLikeNdc(raw);
    widget.onSubmit(
      NdcSearchQuery(
        queryText: isNdc ? _onlyDigits(raw) : raw,
        isNdc: isNdc,
        includeCostPlus: _includeCostPlus,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spacingV = widget.compact ? 8.0 : 12.0;
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        );

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(widget.compact ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Component label
            Text('Search benefit drug prices', style: labelStyle),
            SizedBox(height: spacingV),

            // Autocomplete field (drug name OR NDC)
            TypeAheadField<DrugSuggestion>(
              hideOnEmpty: true,
              hideWithKeyboard: false,
              debounceDuration: widget.debounce,
              suggestionsCallback: (pattern) async {
                final norm = _normalizeQuery(pattern);
                if (norm.isEmpty) return const <DrugSuggestion>[];
                return widget.fetchSuggestions(norm);
              },
              builder: (context, controller, focusNode) {
                // keep local controller synced so we can access its value
                _controller.value = controller.value;
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submitFromText(),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: (_controller.text.isNotEmpty)
                        ? IconButton(
                            tooltip: 'Clear',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              controller.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                );
              },
              itemBuilder: (context, s) => ListTile(
                dense: true,
                leading: const Icon(Icons.medication_outlined),
                title: Text(
                  s.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  s.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              onSelected: (s) {
                // display a nice label in the box, and submit as NDC (most precise join key)
                _controller.text = s.title;
                widget.onSubmit(
                  NdcSearchQuery(
                    queryText: s.ndc,
                    isNdc: true,
                    includeCostPlus: _includeCostPlus,
                    chosen: s,
                  ),
                );
              },
              emptyBuilder: (context) => const Padding(
                padding: EdgeInsets.all(12.0),
                child: Text('No matches found'),
              ),
            ),

            SizedBox(height: spacingV),

            // Include Cost Plus Pharmacies
            CheckboxListTile(
              value: _includeCostPlus,
              onChanged: (v) => setState(() => _includeCostPlus = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Include cost plus pharmacies'),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),

            SizedBox(height: spacingV),

            // Submit button (Enter key also works)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                icon: const Icon(Icons.tune),
                label: const Text('Search'),
                onPressed: _submitFromText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
