import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel da Oficina'),
        actions: [
          IconButton(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('Menu')),
            const ListTile(title: Text('Inicio')),
            ListTile(
              title: const Text('Clientes'),
              onTap: () {
                Navigator.pop(context);
                context.push('/customers');
              },
            ),
            ListTile(
              title: const Text('Veiculos'),
              onTap: () {
                Navigator.pop(context);
                context.push('/vehicles');
              },
            ),
            ListTile(
              title: const Text('Estoque'),
              onTap: () {
                Navigator.pop(context);
                context.push('/inventory');
              },
            ),
            ListTile(
              title: const Text('Servicos'),
              onTap: () {
                Navigator.pop(context);
                context.push('/labor');
              },
            ),
            ListTile(
              title: const Text('Ordens de Servico'),
              onTap: () {
                Navigator.pop(context);
                context.push('/service-orders');
              },
            ),
          ],
        ),
      ),
      body: const Center(
        child: Text('Bem-vindo ao painel da oficina'),
      ),
    );
  }
}
