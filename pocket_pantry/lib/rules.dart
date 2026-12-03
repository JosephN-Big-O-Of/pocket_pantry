import 'pantry_item.dart';

// ---- Personal rules for student ID 202400721 ----
// Rule A: last digit 1            -> Soon threshold = 3 days
// Rule B: second-to-last digit 2  -> even -> sort by expiry date
// Rule C: digit sum 18, 18 % 3 = 0 -> extra field = Price
const int soonThreshold = 3;
const String currency = 'USD';

enum ExpiryStatus { expired, soon, ok }

/// Calendar days between today and the expiry date (time of day ignored).
/// UTC dates are used so daylight-saving changes cannot add/remove an hour.
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

/// Status rule: < 0 Expired, 0..threshold Soon, above threshold OK.
ExpiryStatus statusForDays(int days, {int threshold = soonThreshold}) {
  if (days < 0) return ExpiryStatus.expired;
  if (days <= threshold) return ExpiryStatus.soon;
  return ExpiryStatus.ok;
}

String statusLabel(ExpiryStatus s) {
  switch (s) {
    case ExpiryStatus.expired:
      return 'Expired';
    case ExpiryStatus.soon:
      return 'Soon';
    case ExpiryStatus.ok:
      return 'OK';
  }
}

/// "in 3 days", "today", "2 days ago"
String daysText(int days) {
  if (days == 0) return 'today';
  if (days > 0) return days == 1 ? 'in 1 day' : 'in $days days';
  final n = -days;
  return n == 1 ? '1 day ago' : '$n days ago';
}

/// Price shown with two decimals and the currency, e.g. "3.50 USD".
String formatPrice(double price) => '${price.toStringAsFixed(2)} $currency';

String formatDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Sort rule (B, even digit): fewest days left first;
/// same days left -> name A-Z (case-insensitive).
List<PantryItem> sortedByExpiry(List<PantryItem> items, DateTime today) {
  final copy = [...items];
  copy.sort((a, b) {
    final c = daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
    if (c != 0) return c;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return copy;
}

// ---- Form validation (kept here so it can be unit tested) ----

String? validateName(String? v) {
  final n = (v ?? '').trim();
  if (n.isEmpty) return 'Name is required';
  if (n.length > 40) return 'Name must be at most 40 characters';
  return null;
}

/// Price: a number >= 0 (digits with an optional decimal part).
String? validatePrice(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'Price is required';
  if (!RegExp(r'^\d+([.,]\d+)?$').hasMatch(t)) {
    return 'Enter a number that is 0 or more, e.g. 3.50';
  }
  return null;
}

double parsePrice(String t) => double.parse(t.trim().replaceAll(',', '.'));

String? validateBarcode(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return null; // optional
  if (!RegExp(r'^\d+$').hasMatch(t)) return 'Barcode must contain digits only';
  return null;
}
