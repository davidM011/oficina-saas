import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http_client.dart';
import 'customer_model.dart';

final customersListProvider = FutureProvider<List<Customer>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get<dynamic>('/customers');

  final data = response.data;
  if (data is! List) {
    return const [];
  }

  return data
      .whereType<Map<String, dynamic>>()
      .map(Customer.fromJson)
      .toList();
});
