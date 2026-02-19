class InventoryPart {
  const InventoryPart({
    required this.id,
    required this.name,
    required this.costPrice,
    required this.sellingPrice,
    required this.quantity,
    required this.minQuantity,
  });

  final String id;
  final String name;
  final double costPrice;
  final double sellingPrice;
  final int quantity;
  final int minQuantity;

  factory InventoryPart.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return InventoryPart(
      id: json['id'] as String,
      name: json['name'] as String,
      costPrice: parseDouble(json['cost_price']),
      sellingPrice: parseDouble(json['selling_price']),
      quantity: parseInt(json['quantity']),
      minQuantity: parseInt(json['min_quantity']),
    );
  }
}
