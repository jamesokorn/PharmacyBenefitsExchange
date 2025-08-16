// lib/models/plan.dart

const double kLastYearSpend = 8_600_000; // baseline for % vs last year

double pctVsLastYear(double current) => ((current - kLastYearSpend) / kLastYearSpend) * 100;

class Plan {
  final String pbm;
  final String planName;

  /// Service Rate (fraction), e.g. 0.14 = 14%
  final double rateSpread;

  /// % change vs last year's calculated spend (e.g., -4.0 = 4% lower)
  final double rateSpreadCompPct;

  /// Used on PDP as "Industry Comparison" (% vs industry)
  final double industryComparisonPct;

  /// Variability used for labeling/band (network rate)
  final double priceVariabilityStdev;
  final double priceVariabilityCv;

  /// Variability used for labeling/band (net price)
  final double netPriceVariabilityStdev;
  final double netPriceVariabilityCv;

  /// Calculated Spend (mock dollars)
  final double netEmployerSpend;

  /// Recommended flag
  final bool recommended;

  /// Optional PDP extras
  final int? passThroughRating; // 0–100
  final bool? specialtyCarveOutAvailable;
  final bool? glp1DtcProgram;
  final String? clinicalOutcomesNote;
  final String? priceTrend; // Stable / Rising / Falling

  const Plan({
    required this.pbm,
    required this.planName,
    required this.rateSpread,
    required this.rateSpreadCompPct,
    required this.industryComparisonPct,
    required this.priceVariabilityStdev,
    required this.priceVariabilityCv,
    required this.netPriceVariabilityStdev,
    required this.netPriceVariabilityCv,
    required this.netEmployerSpend,
    required this.recommended,
    this.passThroughRating,
    this.specialtyCarveOutAvailable,
    this.glp1DtcProgram,
    this.clinicalOutcomesNote,
    this.priceTrend,
  });

  Plan copyWith({
    String? pbm,
    String? planName,
    double? rateSpread,
    double? rateSpreadCompPct,
    double? industryComparisonPct,
    double? priceVariabilityStdev,
    double? priceVariabilityCv,
    double? netPriceVariabilityStdev,
    double? netPriceVariabilityCv,
    double? netEmployerSpend,
    bool? recommended,
    int? passThroughRating,
    bool? specialtyCarveOutAvailable,
    bool? glp1DtcProgram,
    String? clinicalOutcomesNote,
    String? priceTrend,
  }) {
    return Plan(
      pbm: pbm ?? this.pbm,
      planName: planName ?? this.planName,
      rateSpread: rateSpread ?? this.rateSpread,
      rateSpreadCompPct: rateSpreadCompPct ?? this.rateSpreadCompPct,
      industryComparisonPct: industryComparisonPct ?? this.industryComparisonPct,
      priceVariabilityStdev: priceVariabilityStdev ?? this.priceVariabilityStdev,
      priceVariabilityCv: priceVariabilityCv ?? this.priceVariabilityCv,
      netPriceVariabilityStdev: netPriceVariabilityStdev ?? this.netPriceVariabilityStdev,
      netPriceVariabilityCv: netPriceVariabilityCv ?? this.netPriceVariabilityCv,
      netEmployerSpend: netEmployerSpend ?? this.netEmployerSpend,
      recommended: recommended ?? this.recommended,
      passThroughRating: passThroughRating ?? this.passThroughRating,
      specialtyCarveOutAvailable: specialtyCarveOutAvailable ?? this.specialtyCarveOutAvailable,
      glp1DtcProgram: glp1DtcProgram ?? this.glp1DtcProgram,
      clinicalOutcomesNote: clinicalOutcomesNote ?? this.clinicalOutcomesNote,
      priceTrend: priceTrend ?? this.priceTrend,
    );
  }
}

final mockPlans = <Plan>[
  // Optimize PBM (1st)
  Plan(
    pbm: 'Optimize PBM',
    planName: 'PBMOptimize PPO 2025',
    rateSpread: 0.16,                 // 16.00%
    rateSpreadCompPct: pctVsLastYear(8_000_000),
    priceVariabilityStdev: 48.0,      // Medium
    priceVariabilityCv: 0.051,
    netPriceVariabilityStdev: 46.0,   // Medium
    netPriceVariabilityCv: 0.049,
    netEmployerSpend: 8_000_000,      // $8,000,000
    recommended: true,
    industryComparisonPct: 0.5,
    passThroughRating: 85,
    specialtyCarveOutAvailable: true,
    glp1DtcProgram: true,
    clinicalOutcomesNote: 'Above average',
    priceTrend: 'Stable',
  ),

  // Pharmacy Benefits Exchange – PBX Hybrid (2nd, lowest spend, low variability)
  Plan(
    pbm: 'Pharmacy Benefits Exchange',
    planName: 'PBX Hybrid',
    rateSpread: 0.14,                 // “Service Rate” 14.00%
    rateSpreadCompPct: pctVsLastYear(8_300_000),
    priceVariabilityStdev: 42.0,      // Low
    priceVariabilityCv: 0.045,
    netPriceVariabilityStdev: 40.0,   // Low
    netPriceVariabilityCv: 0.042,
    netEmployerSpend: 8_300_000,      // $8,300,000
    recommended: true,
    industryComparisonPct: -6.0,      // Industry comparison (PDP)
    passThroughRating: 90,
    specialtyCarveOutAvailable: true,
    glp1DtcProgram: true,
    clinicalOutcomesNote: 'Hybrid model with direct contracts',
    priceTrend: 'Stable',
  ),

  // Care PBM (3rd)
  Plan(
    pbm: 'Care PBM',
    planName: 'PBMCare PPO 2025',
    rateSpread: 0.15,                 // 15.00%
    rateSpreadCompPct: pctVsLastYear(8_450_000),
    priceVariabilityStdev: 46.0,      // Medium
    priceVariabilityCv: 0.048,
    netPriceVariabilityStdev: 45.0,   // Medium
    netPriceVariabilityCv: 0.047,
    netEmployerSpend: 8_450_000,      // $8,450,000
    recommended: false,
    industryComparisonPct: 1.0,
    passThroughRating: 78,
    specialtyCarveOutAvailable: true,
    glp1DtcProgram: false,
    clinicalOutcomesNote: 'Strong in diabetes mgmt',
    priceTrend: 'Rising',
  ),

  // Express PBM (4th, highest)
  Plan(
    pbm: 'Express PBM',
    planName: 'PBMExpress PPO 2025',
    rateSpread: 0.165,                // 16.50%
    rateSpreadCompPct: pctVsLastYear(8_600_000),
    priceVariabilityStdev: 51.0,      // High
    priceVariabilityCv: 0.056,
    netPriceVariabilityStdev: 52.0,   // High
    netPriceVariabilityCv: 0.057,
    netEmployerSpend: 8_600_000,      // $8,600,000
    recommended: false,
    industryComparisonPct: 1.8,
    passThroughRating: 81,
    specialtyCarveOutAvailable: false,
    glp1DtcProgram: false,
    clinicalOutcomesNote: 'Standard clinical support',
    priceTrend: 'Stable',
  ),
];