import 'package:crypto_buddy/utils/format_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Tests for formatNumber():', () {
    test('Numbers >=1 have two decimal places', () {
      expect(Formatter.formatNumber(40000.10), equals('40,000.10'));
    });

    test('Numbers <1 keep up to 3 significant digits', () {
      expect(Formatter.formatNumber(0.56), equals('0.56'));
      expect(Formatter.formatNumber(0.125), equals('0.125'));
    });

    test('Numbers <1 are rounded, not cut off', () {
      expect(Formatter.formatNumber(0.12345), equals('0.123'));
      expect(Formatter.formatNumber(0.12399), equals('0.124'));
    });

    test('Rounding up to 1 uses the >=1 format', () {
      expect(Formatter.formatNumber(0.99999), equals('1.00'));
    });

    test('Very small numbers are formatted correctly', () {
      expect(Formatter.formatNumber(3.08e-8), equals('0.0000000308'));
    });

    test('Leading zeros are skipped before counting digits', () {
      expect(Formatter.formatNumber(0.000039999), equals('0.00004'));
    });

    test('handles string input that can be parsed as a number', () {
      expect(Formatter.formatNumber('0.56'), equals('0.56'));
    });

    test('handles negative numbers', () {
      expect(Formatter.formatNumber(-1234.56), equals('-1,234.56'));
      expect(Formatter.formatNumber(-0.56), equals('-0.56'));
    });

    test('Zero is formatted as 0.0', () {
      expect(Formatter.formatNumber(0), equals('0.0'));
    });

    test('Return "0.0" for strings that cant be parsed', () {
      expect(Formatter.formatNumber('abc'), equals('0.0'));
    });
  });

  group('Tests for formatCurrency():', () {
    test('Amounts use two decimal places', () {
      expect(Formatter.formatCurrency(40000.1), equals('40,000.10'));
      expect(Formatter.formatCurrency(0.56), equals('0.56'));
      expect(Formatter.formatCurrency(0), equals('0.00'));
    });

    test('Floating point residue is shown as 0.00', () {
      expect(Formatter.formatCurrency(3.6e-12), equals('0.00'));
      expect(Formatter.formatCurrency(-3.6e-12), equals('0.00'));
    });

    test('Negative amounts keep their sign', () {
      expect(Formatter.formatCurrency(-1234.56), equals('-1,234.56'));
      expect(Formatter.formatCurrency(-0.01), equals('-0.01'));
    });
  });
}
