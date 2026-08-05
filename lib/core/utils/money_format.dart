import 'package:intl/intl.dart';

/// Nigerian Naira formatting — symbol always precedes the amount.
abstract final class MoneyFormat {
  static const symbol = '₦';

  static final _compact = NumberFormat('#,##0.##');
  static final _fixed2 = NumberFormat('#,##0.00');

  static String amount(num value, {bool decimals = false}) =>
      decimals ? _fixed2.format(value) : _compact.format(value);

  /// e.g. `₦9,465,149`
  static String display(num value, {bool decimals = false}) =>
      '$symbol${amount(value, decimals: decimals)}';

  /// e.g. `+ ₦1,000` / `− ₦250`
  static String signed(num value, {bool decimals = false}) {
    final sign = value >= 0 ? '+' : '−';
    return '$sign $symbol${amount(value.abs(), decimals: decimals)}';
  }

  /// Masked wallet balance when visibility is off.
  static const String hiddenBalance = '${symbol}••••••';

  /// TextField prefix for amount inputs.
  static const String prefix = '$symbol ';

  /// Zero fee / placeholder amounts.
  static String zero({bool decimals = true}) => display(0, decimals: decimals);
}
