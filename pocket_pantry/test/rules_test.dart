import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/pantry_item.dart';
import 'package:pocket_pantry/rules.dart';

PantryItem item(String name, DateTime expiry) =>
    PantryItem(id: name, name: name, expiry: expiry, price: 1);

void main() {
  // Fixed "today" so the tests never depend on the real date.
  final today = DateTime(2026, 12, 2);

  group('status rule (threshold 3)', () {
    test('threshold is 3 for ID 202400721', () {
      expect(soonThreshold, 3);
    });

    test('daysLeft ignores the time of day', () {
      expect(daysLeft(DateTime(2026, 12, 5), DateTime(2026, 12, 2, 23, 59)), 3);
      expect(daysLeft(DateTime(2026, 12, 1), today), -1);
    });

    test('-1 -> Expired, 0 -> Soon', () {
      expect(statusForDays(-1), ExpiryStatus.expired);
      expect(statusForDays(0), ExpiryStatus.soon);
    });

    test('threshold (3) -> Soon, threshold + 1 (4) -> OK', () {
      expect(statusForDays(3), ExpiryStatus.soon);
      expect(statusForDays(4), ExpiryStatus.ok);
    });

    test('days text', () {
      expect(daysText(3), 'in 3 days');
      expect(daysText(0), 'today');
      expect(daysText(-2), '2 days ago');
    });
  });

  group('sort rule (by expiry date)', () {
    test('fewest days left first', () {
      final sorted = sortedByExpiry([
        item('Rice', DateTime(2026, 12, 20)),
        item('Milk', DateTime(2026, 12, 1)),
        item('Eggs', DateTime(2026, 12, 4)),
      ], today);
      expect(sorted.map((i) => i.name), ['Milk', 'Eggs', 'Rice']);
    });

    test('tie-break: same days left -> A-Z by name', () {
      final sorted = sortedByExpiry([
        item('Yogurt', DateTime(2026, 12, 5)),
        item('apple', DateTime(2026, 12, 5)),
        item('Butter', DateTime(2026, 12, 5)),
        item('Bread', DateTime(2026, 12, 3)),
      ], today);
      expect(sorted.map((i) => i.name), ['Bread', 'apple', 'Butter', 'Yogurt']);
    });
  });

  group('extra field: price', () {
    test('format with two decimals and currency', () {
      expect(formatPrice(3.5), '3.50 USD');
      expect(formatPrice(0), '0.00 USD');
    });

    test('validation', () {
      expect(validatePrice('0'), isNull);
      expect(validatePrice('3.50'), isNull);
      expect(validatePrice(''), isNotNull);
      expect(validatePrice('-1'), isNotNull);
      expect(validatePrice('abc'), isNotNull);
    });
  });

  group('name validation', () {
    test('required and max 40 characters', () {
      expect(validateName(''), isNotNull);
      expect(validateName('a' * 40), isNull);
      expect(validateName('a' * 41), isNotNull);
    });
  });
}
