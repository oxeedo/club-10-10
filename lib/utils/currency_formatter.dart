import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(dynamic amount, {String symbol = '\$'}) {
    final number = amount is String ? double.tryParse(amount) ?? 0.0 : (amount as num).toDouble();
    final formatter = NumberFormat.currency(symbol: symbol);
    return formatter.format(number);
  }
}
