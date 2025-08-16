import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

// --- States data for autocomplete ---
const Map<String, String> kStateNameToCode = {
  'Alabama': 'AL','Alaska': 'AK','Arizona': 'AZ','Arkansas': 'AR','California': 'CA','Colorado': 'CO','Connecticut': 'CT','Delaware': 'DE','District of Columbia': 'DC','Florida': 'FL','Georgia': 'GA','Hawaii': 'HI','Idaho': 'ID','Illinois': 'IL','Indiana': 'IN','Iowa': 'IA','Kansas': 'KS','Kentucky': 'KY','Louisiana': 'LA','Maine': 'ME','Maryland': 'MD','Massachusetts': 'MA','Michigan': 'MI','Minnesota': 'MN','Mississippi': 'MS','Missouri': 'MO','Montana': 'MT','Nebraska': 'NE','Nevada': 'NV','New Hampshire': 'NH','New Jersey': 'NJ','New Mexico': 'NM','New York': 'NY','North Carolina': 'NC','North Dakota': 'ND','Ohio': 'OH','Oklahoma': 'OK','Oregon': 'OR','Pennsylvania': 'PA','Rhode Island': 'RI','South Carolina': 'SC','South Dakota': 'SD','Tennessee': 'TN','Texas': 'TX','Utah': 'UT','Vermont': 'VT','Virginia': 'VA','Washington': 'WA','West Virginia': 'WV','Wisconsin': 'WI','Wyoming': 'WY',
};
final List<String> kStateNames = kStateNameToCode.keys.toList(growable: false);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _employeesController = TextEditingController();
  bool claimsLoaded = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isShort = size.height < 820;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo (cropped image allowed to be smaller)
                Expanded(
                  flex: isShort ? 3 : 4,
                  child: Center(
                    child: FractionallySizedBox(
                      widthFactor: isShort ? 0.58 : 0.50,
                      child: Image.asset('assets/pbx_logo.png', fit: BoxFit.contain),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Navy search card
                Expanded(
                  flex: isShort ? 6 : 5,
                  child: Center(
                    child: Container(
                      width: 430,
                      decoration: BoxDecoration(
                        color: darkNavy,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                        border: Border.all(color: const Color(0xFFE2E8EE)),
                      ),
                      padding: EdgeInsets.fromLTRB(28, isShort ? 18 : 28, 28, isShort ? 36 : 40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.only(left: 4.0, bottom: 4),
                              child: Text(
                                'Number of Employees',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          TextField(
                            controller: _employeesController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Enter number of employees',
                              hintStyle: TextStyle(color: Color(0xFFB0B8BF)),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(16)),
                                borderSide: BorderSide(color: Color(0xFFE2E8EE)),
                              ),
                              filled: true,
                              fillColor: offWhite,
                              contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                            ),
                            style: const TextStyle(fontSize: 14, color: darkNavy),
                          ),
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.only(left: 4.0, bottom: 4),
                              child: Text(
                                'Search state',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Autocomplete<String>(
                            optionsBuilder: (TextEditingValue textEditingValue) {
                              final q = textEditingValue.text.trim().toLowerCase();
                              if (q.isEmpty) return const Iterable<String>.empty();
                              return kStateNames.where((s) => s.toLowerCase().contains(q));
                            },
                            fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                              controller.text = _stateController.text;
                              return TextField(
                                controller: controller,
                                focusNode: focusNode,
                                onChanged: (v) => _stateController.text = v,
                                decoration: const InputDecoration(
                                  hintText: 'Search state',
                                  hintStyle: TextStyle(color: Color(0xFFB0B8BF)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(16)),
                                    borderSide: BorderSide(color: Color(0xFFE2E8EE)),
                                  ),
                                  filled: true,
                                  fillColor: offWhite,
                                  contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                                ),
                                style: const TextStyle(fontSize: 14, color: darkNavy),
                              );
                            },
                            onSelected: (s) => _stateController.text = s,
                          ),
                          const SizedBox(height: 12),
                          if (!claimsLoaded)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.upload_file),
                                label: const Text('Load claims'),
                                onPressed: () {
                                  setState(() => claimsLoaded = true);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Mock claims loaded.')),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: darkNavy,
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(color: Color(0xFFE2E8EE)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            )
                          else
                            Align(
                              alignment: Alignment.center,
                              child: TextButton.icon(
                                onPressed: null,
                                icon: const Icon(Icons.check_box, color: darkTeal),
                                label: const Text(
                                  'Claims loaded',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 40,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: darkTeal,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              onPressed: () {
                                String stateCode = 'MI';
                                final typed = _stateController.text.trim();
                                if (kStateNameToCode.containsKey(typed)) {
                                  stateCode = kStateNameToCode[typed]!;
                                }

                                int? emp;
                                final rawEmp = _employeesController.text.replaceAll(',', '').trim();
                                emp = int.tryParse(rawEmp);

                                String sizeBucket = 'M';
                                if (emp != null) {
                                  if (emp <= 1000) sizeBucket = 'S';
                                  else if (emp <= 5000) sizeBucket = 'M';
                                  else if (emp <= 10000) sizeBucket = 'L';
                                  else sizeBucket = 'XL';
                                }

                                Navigator.pushNamed(
                                  context,
                                  '/planList',
                                  arguments: {
                                    'employees': emp,
                                    'state': stateCode,
                                    'claimsLoaded': claimsLoaded,
                                  },
                                );
                              },
                              child: const Text('See Plans'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Use your claims + transparency data to compare PBM plans on cost and risk.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF5A7B81)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}