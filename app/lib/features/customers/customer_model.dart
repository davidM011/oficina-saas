class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.document,
  });

  final String id;
  final String name;
  final String? phone;
  final String? document;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      document: json['document'] as String?,
    );
  }
}
