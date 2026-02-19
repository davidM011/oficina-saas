import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http_client.dart';
import 'service_order_model.dart';

final serviceOrdersListProvider = FutureProvider<List<ServiceOrder>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get<dynamic>('/service-orders');

  final data = response.data;
  if (data is! List) {
    return const [];
  }

  return data
      .whereType<Map<String, dynamic>>()
      .map(ServiceOrder.fromJson)
      .toList();
});
