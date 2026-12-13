import 'dart:math';

import 'package:intl/intl.dart';

class Formatter {
  // Numbers >= 1 get two decimal places, e.g. 40,000.10,
  // Numbers < 1 skip leading zeros and are rounded to
  // significant digits (0.000039999 to 0.00004), so
  // cheap coins never show up as 0.00.
  static String formatNumber(dynamic number, {int significantDigits = 3}) {
    if (number is String) {
      number = double.tryParse(number) ?? 0.0;
    }
    double value = (number as num).toDouble();
    bool isNegative = value < 0;
    value = value.abs();

    String formattedNumber;

    if (value == 0) {
      formattedNumber = '0.0';
    } else if (value >= 1) {
      formattedNumber = NumberFormat("#,##0.00", "en_US").format(value);
    } else {
      // Pos of the first non-zero digit after the decimal point
      int leadingZeros = (-log(value) / ln10).floor();
      int decimals = min(leadingZeros + significantDigits, 16);
      formattedNumber =
          NumberFormat("0.0${'#' * (decimals - 1)}", "en_US").format(value);

      // Rounding up can reach 1 (e.g. 0.9996), so use the >= 1 format then
      if (double.parse(formattedNumber) >= 1) {
        formattedNumber = NumberFormat("#,##0.00", "en_US").format(value);
      }
    }

    return isNegative ? "-$formattedNumber" : formattedNumber;
  }

  // Money amounts (balance, profit/loss) always use two decimal places
  // Values that round to zero never get a minus sign
  static String formatCurrency(dynamic number) {
    if (number is String) {
      number = double.tryParse(number) ?? 0.0;
    }
    double value = (number as num).toDouble();
    String formatted = NumberFormat("#,##0.00", "en_US").format(value.abs());
    bool isNegative = value < 0 && formatted != '0.00';
    return isNegative ? "-$formatted" : formatted;
  }
}
