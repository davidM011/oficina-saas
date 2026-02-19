import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/http_client.dart';
import 'quote_model.dart';

class QuotesRepository {
  QuotesRepository(this._dio);

  final Dio _dio;

  Future<QuoteShareLinkResponse> generateQuoteLink(String orderId) async {
    final response = await _dio.post<dynamic>('/quotes/generate/$orderId');
    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw Exception('Resposta invalida ao gerar link');
    }

    return QuoteShareLinkResponse.fromJson(data);
  }
}

final quotesRepositoryProvider = Provider<QuotesRepository>((ref) {
  final dio = ref.read(dioProvider);
  return QuotesRepository(dio);
});
