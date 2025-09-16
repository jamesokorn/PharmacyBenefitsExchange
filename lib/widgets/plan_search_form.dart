import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

typedef PlanSearchSubmit = void Function({
  int? employees,
  String? state,
  required bool claimsLoaded,
  required bool showHybrid,
});

/// Reusable plan search form used on Home, PLP filter dialog, and PDP modal.
/// Matches your navy/white styling, hybrid checkbox (white fill, navy outline, coral check),
/// and stacked buttons layout.
class PlanSearchForm extends StatefulWidget {
  final int? initialEmployees;
  final String? initialState;
  final bool initialClaimsLoaded;
  final bool initialShowHybrid;
  final PlanSearchSubmit onSeePlans;
  final Future<void> Function()? onLoadClaims; // optional
  final bool stackedButtons; // default true for dialogs; set false for inline layouts
  final double? maxWidth; // e.g., 600 for dialogs
  final List<String>? stateOptions; // optional for Autocomplete
  final String employeesHint;
  final String stateHint;
  final String hybridLabel;

  const PlanSearchForm({
    super.key,
    this.initialEmployees,
    this.initialState,
    this.initialClaimsLoaded = false,
    this.initialShowHybrid = false,
    required this.onSeePlans,
    this.onLoadClaims,
    this.stackedButtons = true,
    this.maxWidth,
    this.stateOptions,
    this.employeesHint = 'Enter number of employees',
    this.stateHint = 'Search state',
    this.hybridLabel = 'Search hybrid pharmacy benefit plans',
  });

  @override
  State<PlanSearchForm> createState() => _PlanSearchFormState();
}

class _PlanSearchFormState extends State<PlanSearchForm> {
  late final TextEditingController _empCtl;
  late final TextEditingController _stateCtl;
  late bool _claimsLoaded;
  late bool _showHybrid;

  @override
  void initState() {
    super.initState();
    _empCtl = TextEditingController(
      text: widget.initialEmployees != null ? widget.initialEmployees.toString() : '',
    );
    _stateCtl = TextEditingController(text: widget.initialState ?? '');
    _claimsLoaded = widget.initialClaimsLoaded;
    _showHybrid = widget.initialShowHybrid;
  }

  @override
  void dispose() {
    _empCtl.dispose();
    _stateCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _employeesField(),
        const SizedBox(height: 10),
        _stateField(),
        const SizedBox(height: 12),
        _hybridToggle(),
        const SizedBox(height: 12),
        if (widget.stackedButtons) ...[
          _loadClaimsButton(fullWidth: true),
          const SizedBox(height: 10),
          _seePlansButton(fullWidth: true),
        ] else ...[
          Row(
            children: [
              _loadClaimsButton(fullWidth: false),
              const SizedBox(width: 10),
              _seePlansButton(fullWidth: false),
            ],
          ),
        ],
      ],
    );

    if (widget.maxWidth != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth!),
        child: content,
      );
    }
    return content;
  }

  Widget _employeesField() {
    return TextField(
      controller: _empCtl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: widget.employeesHint,
        hintStyle: const TextStyle(color: Color(0xFF5A7B81)),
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
      style: const TextStyle(color: Color(0xFF5A7B81), fontSize: kFsM, fontWeight: FontWeight.w500),
    );
  }

  Widget _stateField() {
    final opts = widget.stateOptions;
    if (opts != null && opts.isNotEmpty) {
      // Autocomplete like Home
      return Autocomplete<String>(
        optionsBuilder: (TextEditingValue tev) {
          final q = tev.text.trim().toLowerCase();
          if (q.isEmpty) return const Iterable<String>.empty();
          return opts.where((s) => s.toLowerCase().contains(q));
        },
        fieldViewBuilder: (context, controller, focusNode, onSubmit) {
          controller.text = _stateCtl.text;
          return TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: (v) => _stateCtl.text = v,
            decoration: _stateDecoration(),
            style: const TextStyle(color: Color(0xFF5A7B81), fontSize: kFsM, fontWeight: FontWeight.w500),
          );
        },
        onSelected: (s) => _stateCtl.text = s,
      );
    }
    // Plain TextField fallback
    return TextField(
      controller: _stateCtl,
      decoration: _stateDecoration(),
      style: const TextStyle(color: Color(0xFF5A7B81), fontSize: kFsM, fontWeight: FontWeight.w500),
    );
  }

  InputDecoration _stateDecoration() {
    return InputDecoration(
      hintText: widget.stateHint,
      hintStyle: const TextStyle(color: Color(0xFF5A7B81)),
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
    );
  }

  Widget _hybridToggle() {
    return Row(
      children: [
        Checkbox(
          value: _showHybrid,
          onChanged: (v) => setState(() => _showHybrid = v ?? false),
          fillColor: MaterialStateProperty.resolveWith<Color?>((states) => Colors.white),
          checkColor: coral,
          side: const BorderSide(color: darkNavy, width: 2),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(widget.hybridLabel,
              style: const TextStyle(color: darkNavy, fontSize: kFsM, fontWeight: FontWeight.w400)),
        ),
      ],
    );
  }

  Widget _loadClaimsButton({required bool fullWidth}) {
    if (_claimsLoaded) {
      final chip = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.check_circle, color: coral, size: 20),
            SizedBox(width: 8),
            Text('Claims Loaded',
                style: TextStyle(color: darkNavy, fontSize: kFsM, fontWeight: FontWeight.w700)),
          ],
        ),
      );
      if (fullWidth) {
        return Align(alignment: Alignment.center, child: chip);
      }
      return chip;
    }

    final btn = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      onPressed: () async {
        if (widget.onLoadClaims != null) {
          await widget.onLoadClaims!();
        }
        setState(() => _claimsLoaded = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mock claims loaded.')),
          );
        }
      },
      child: const Text('Load Claims'),
    );

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: btn);
    } else {
      return btn;
    }
  }

  Widget _seePlansButton({required bool fullWidth}) {
    final btn = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: darkNavy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: const TextStyle(fontSize: kFsM, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      onPressed: () {
        int? emp;
        final raw = _empCtl.text.replaceAll(',', '').trim();
        if (raw.isNotEmpty) emp = int.tryParse(raw);
        widget.onSeePlans(
          employees: emp,
          state: _stateCtl.text.trim().isEmpty ? null : _stateCtl.text.trim(),
          claimsLoaded: _claimsLoaded,
          showHybrid: _showHybrid,
        );
      },
      child: const Text('See Plans'),
    );

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: btn);
    } else {
      return btn;
    }
  }
}
