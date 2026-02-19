import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http_client.dart';
import 'labor_model.dart';

final laborListProvider = FutureProvider<List<LaborService>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get<dynamic>('/labor');

  final data = response.data;
  if (data is! List) {
    return const [];
  }

  return data
      .whereType<Map<String, dynamic>>()
      .map(LaborService.fromJson)
      .toList();
});
