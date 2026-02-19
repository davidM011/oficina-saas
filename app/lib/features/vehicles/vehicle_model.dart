class Vehicle {
  const Vehicle({
    required this.id,
    required this.customerId,
    required this.plate,
    required this.model,
    this.year,
  });

  final String id;
  final String customerId;
  final String plate;
  final String model;
  final int? year;

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      plate: json['plate'] as String,
      model: json['model'] as String,
      year: json['year'] as int?,
    );
  }
}
