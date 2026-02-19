import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/http_client.dart';
import 'inventory_provider.dart';

class InventoryFormScreen extends ConsumerStatefulWidget {
  const InventoryFormScreen({super.key});

  @override
  ConsumerState<InventoryFormScreen> createState() => _InventoryFormScreenState();
}

class _InventoryFormScreenState extends ConsumerState<InventoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _minQuantityController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _quantityController.dispose();
    _minQuantityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final costPrice = double.tryParse(_costPriceController.text.trim());
    final sellingPrice = double.tryParse(_sellingPriceController.text.trim());
    final quantity = int.tryParse(_quantityController.text.trim());
    final minQuantity = int.tryParse(_minQuantityController.text.trim());

    if (costPrice == null || sellingPrice == null || quantity == null || minQuantity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valores numericos invalidos')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(dioProvider).post<dynamic>(
        '/inventory',
        data: {
          'name': _nameController.text.trim(),
          'cost_price': costPrice,
          'selling_price': sellingPrice,
          'quantity': quantity,
          'min_quantity': minQuantity,
        },
      );

      ref.invalidate(inventoryListProvider);

      if (mounted) {
        context.pop();
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['detail']?.toString() ?? 'Erro ao salvar peca')
          : 'Erro ao salvar peca';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao salvar peca')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Peca')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nome obrigatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _costPriceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Preco de Custo'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Preco de custo obrigatorio';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Informe um numero valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sellingPriceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Preco de Venda'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Preco de venda obrigatorio';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Informe um numero valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantidade atual'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Quantidade obrigatoria';
                  }
                  if (int.tryParse(value.trim()) == null) {
                    return 'Informe um numero inteiro valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minQuantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantidade minima'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Quantidade minima obrigatoria';
                  }
                  if (int.tryParse(value.trim()) == null) {
                    return 'Informe um numero inteiro valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
