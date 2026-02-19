import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http_client.dart';
import 'inventory_model.dart';

final inventoryListProvider = FutureProvider<List<InventoryPart>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get<dynamic>('/inventory');

  final data = response.data;
  if (data is! List) {
    return const [];
  }

  return data
      .whereType<Map<String, dynamic>>()
      .map(InventoryPart.fromJson)
      .toList();
});
