import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/formatters/app_date_formatter.dart';

void main() {
  group('daysBetween', () {
    test('reports minutes for a recent post', () {
      final result = AppDateFormatter.daysBetween(
          DateTime.now().subtract(const Duration(minutes: 5)));
      expect(result, contains('5'));
    });

    test('reports hours for a post from earlier today', () {
      final result = AppDateFormatter.daysBetween(
          DateTime.now().subtract(const Duration(hours: 3)));
      expect(result, contains('3'));
    });

    test('reports days for an older post', () {
      final result = AppDateFormatter.daysBetween(
          DateTime.now().subtract(const Duration(days: 2)));
      expect(result, contains('2'));
    });
  });
}
