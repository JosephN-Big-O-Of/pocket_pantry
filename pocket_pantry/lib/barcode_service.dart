import 'dart:convert';
import 'package:http/http.dart' as http;

enum LookupStatus { found, notFound, failed }

class LookupResult {
  final LookupStatus status;
  final String? name;
  const LookupResult(this.status, [this.name]);
}

/// Calls Open Food Facts and returns the product name.
/// found    -> status 1 and a non-empty product_name
/// notFound -> status 0 or no name
/// failed   -> no internet, timeout, or an answer that is not JSON
Future<LookupResult> lookupBarcode(String barcode, {http.Client? client}) async {
  final c = client ?? http.Client();
  try {
    final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name');
    final res = await c
        .get(uri, headers: {'User-Agent': 'PocketPantry/1.0 (student project)'})
        .timeout(const Duration(seconds: 10));
    final data = jsonDecode(res.body); // throws if not JSON -> failed
    if (data is! Map) return const LookupResult(LookupStatus.failed);
    if (data['status'] != 1) return const LookupResult(LookupStatus.notFound);
    final product = data['product'];
    final name = product is Map ? product['product_name'] : null;
    if (name is String && name.trim().isNotEmpty) {
      return LookupResult(LookupStatus.found, name.trim());
    }
    return const LookupResult(LookupStatus.notFound);
  } catch (_) {
    return const LookupResult(LookupStatus.failed);
  } finally {
    if (client == null) c.close();
  }
}
