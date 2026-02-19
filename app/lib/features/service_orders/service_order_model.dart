class ServiceOrder {
  const ServiceOrder({
    required this.id,
    required this.vehicleId,
    required this.status,
    required this.totalAmount,
    required this.createdAt,
  });

  final String id;
  final String vehicleId;
  final String status;
  final double totalAmount;
  final String createdAt;

  factory ServiceOrder.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    return ServiceOrder(
      id: json['id'] as String,
      vehicleId: json['vehicle_id'] as String,
      status: json['status'] as String,
      totalAmount: parseDouble(json['total_amount']),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}
