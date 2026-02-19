import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../quotes/quotes_provider.dart';
import 'service_orders_provider.dart';

class ServiceOrderDetailsScreen extends ConsumerWidget {
  const ServiceOrderDetailsScreen({required this.orderId, super.key});

  final String orderId;

  Future<void> _generateAndShowLink(BuildContext context, WidgetRef ref) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final link = await ref.read(quotesRepositoryProvider).generateQuoteLink(orderId);

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      final url = 'https://seusistema.com.br/quote/${link.token}';

      if (context.mounted) {
        showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Link Gerado!'),
              content: SelectableText(url),
              actions: [
                TextButton(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: url));
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Link copiado!')),
                      );
                    }
                  },
                  child: const Text('Copiar'),
                ),
              ],
            );
          },
        );
      }
    } on DioException catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
        final message = e.response?.data is Map
            ? (e.response?.data['detail']?.toString() ?? 'Erro ao gerar link')
            : 'Erro ao gerar link';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao gerar link')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(serviceOrdersListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da OS'),
        actions: [
          IconButton(
            onPressed: () => _generateAndShowLink(context, ref),
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Erro ao carregar OS: $error'),
        ),
        data: (orders) {
          try {
            final order = orders.firstWhere((o) => o.id == orderId);

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status: ${order.status}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'R\$ ${order.totalAmount.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Itens da OS'),
                  const SizedBox(height: 8),
                  const Expanded(
                    child: Center(
                      child: Text('Lista de itens sera exibida aqui'),
                    ),
                  ),
                ],
              ),
            );
          } catch (_) {
            return const Center(child: Text('OS nao encontrada'));
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/service-orders/$orderId/add-item'),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Item'),
      ),
    );
  }
}
