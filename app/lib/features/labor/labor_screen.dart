import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'labor_provider.dart';

class LaborScreen extends ConsumerWidget {
  const LaborScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final laborAsync = ref.watch(laborListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Servicos')),
      body: laborAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Erro ao carregar servicos: $error'),
        ),
        data: (services) {
          if (services.isEmpty) {
            return const Center(child: Text('Nenhum servico encontrado'));
          }

          return ListView.builder(
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return ListTile(
                title: Text(service.name),
                subtitle: Text('Preco: R\$ ${service.price.toStringAsFixed(2)}'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/labor/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
