import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'service_orders_provider.dart';

class ServiceOrdersScreen extends ConsumerWidget {
  const ServiceOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceOrdersAsync = ref.watch(serviceOrdersListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ordens de Servico')),
      body: serviceOrdersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Erro ao carregar ordens: $error'),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('Nenhuma ordem encontrada'));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return ListTile(
                title: Text(order.status),
                subtitle: Text('Total: R\$ ${order.totalAmount.toStringAsFixed(2)}'),
                onTap: () => context.push('/service-orders/${order.id}'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/service-orders/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
