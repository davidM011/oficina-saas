class LaborService {
  const LaborService({
    required this.id,
    required this.name,
    required this.price,
    this.estimatedTimeMinutes,
  });

  final String id;
  final String name;
  final double price;
  final int? estimatedTimeMinutes;

  factory LaborService.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    int? parseNullableInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString());
    }

    return LaborService(
      id: json['id'] as String,
      name: json['name'] as String,
      price: parseDouble(json['price']),
      estimatedTimeMinutes: parseNullableInt(json['estimated_time_minutes']),
    );
  }
}
