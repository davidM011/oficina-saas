class PublicQuoteItem {
  const PublicQuoteItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final String description;
  final double quantity;
  final double unitPrice;
  final double lineTotal;

  factory PublicQuoteItem.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    return PublicQuoteItem(
      description: json['description']?.toString() ?? '',
      quantity: parseDouble(json['quantity']),
      unitPrice: parseDouble(json['unit_price']),
      lineTotal: parseDouble(json['line_total']),
    );
  }
}

class PublicQuoteResponse {
  const PublicQuoteResponse({
    required this.status,
    required this.totalAmount,
    required this.items,
  });

  final String status;
  final double totalAmount;
  final List<PublicQuoteItem> items;

  factory PublicQuoteResponse.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(PublicQuoteItem.fromJson)
            .toList()
        : <PublicQuoteItem>[];

    return PublicQuoteResponse(
      status: json['status']?.toString() ?? '',
      totalAmount: parseDouble(json['total_amount']),
      items: items,
    );
  }
}
