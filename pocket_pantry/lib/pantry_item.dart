/// One food item stored in the pantry.
class PantryItem {
  final String id;
  final String name;
  final DateTime expiry; // only year/month/day matter
  final double price; // Rule C: extra field = Price (>= 0)
  final String barcode; // optional, may be empty

  const PantryItem({
    required this.id,
    required this.name,
    required this.expiry,
    required this.price,
    this.barcode = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': '${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-'
            '${expiry.day.toString().padLeft(2, '0')}',
        'price': price,
        'barcode': barcode,
      };

  factory PantryItem.fromJson(Map<String, dynamic> j) => PantryItem(
        id: j['id'] as String,
        name: j['name'] as String,
        expiry: DateTime.parse(j['expiry'] as String),
        price: (j['price'] as num).toDouble(),
        barcode: (j['barcode'] as String?) ?? '',
      );
}
