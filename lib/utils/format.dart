import 'package:intl/intl.dart';

final _numFmt = NumberFormat.decimalPattern();
final _curFmt = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

String formatNumber(num n) => _numFmt.format(n);
String fmtCurrency(num n) => _curFmt.format(n);
String signedPct(num v, {int digits = 1}) =>
    '${v >= 0 ? '+' : ''}${v.toStringAsFixed(digits)}%';

String fmtCurrencyWithDecimals(num n, {int decimals = 2}) =>
    NumberFormat.currency(symbol: '\$', decimalDigits: decimals).format(n);

String fmtPct(num v, {int digits = 1}) =>
    '${v.toStringAsFixed(digits)}%';