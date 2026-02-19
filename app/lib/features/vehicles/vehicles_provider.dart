import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http_client.dart';
import 'vehicle_model.dart';

final vehiclesListProvider = FutureProvider<List<Vehicle>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get<dynamic>('/vehicles');

  final data = response.data;
  if (data is! List) {
    return const [];
  }

  return data
      .whereType<Map<String, dynamic>>()
      .map(Vehicle.fromJson)
      .toList();
});
