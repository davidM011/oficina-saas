import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/http_client.dart';
import '../inventory/inventory_provider.dart';
import '../labor/labor_provider.dart';
import 'service_orders_provider.dart';

class ServiceOrderItemFormScreen extends ConsumerStatefulWidget {
  const ServiceOrderItemFormScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<ServiceOrderItemFormScreen> createState() => _ServiceOrderItemFormScreenState();
}

class _ServiceOrderItemFormScreenState extends ConsumerState<ServiceOrderItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();

  String itemType = 'part';
  String? selectedPartId;
  String? selectedLaborId;
  bool _isSaving = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    super.dispose();
  }

  void _onChangeItemType(String? value) {
    if (value == null) {
      return;
    }

    setState(() {
      itemType = value;
      selectedPartId = null;
      selectedLaborId = null;
      _unitPriceController.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final quantity = double.tryParse(_quantityController.text.trim());
    final unitPrice = double.tryParse(_unitPriceController.text.trim());

    if (quantity == null || unitPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Valores numericos invalidos')),
      );
      return;
    }

    if (itemType == 'part' && (selectedPartId == null || selectedPartId!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma peca')),
      );
      return;
    }

    if (itemType == 'labor' && (selectedLaborId == null || selectedLaborId!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um servico')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(dioProvider).post<dynamic>(
            '/service-orders/${widget.orderId}/items',
            data: {
              'quantity': quantity,
              'unit_price': unitPrice,
              'part_id': itemType == 'part' ? selectedPartId : null,
              'labor_id': itemType == 'labor' ? selectedLaborId : null,
            },
          );

      ref.invalidate(serviceOrdersListProvider);

      if (mounted) {
        context.pop();
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['detail']?.toString() ?? 'Erro ao adicionar item')
          : 'Erro ao adicionar item';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao adicionar item')),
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
    final inventoryAsync = ref.watch(inventoryListProvider);
    final laborAsync = ref.watch(laborListProvider);

    final parts = inventoryAsync.value ?? const [];
    final services = laborAsync.value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButton<String>(
                value: itemType,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'part', child: Text('Peca')),
                  DropdownMenuItem(value: 'labor', child: Text('Servico')),
                ],
                onChanged: _onChangeItemType,
              ),
              const SizedBox(height: 12),
              if (itemType == 'part')
                DropdownButtonFormField<String>(
                  initialValue: selectedPartId,
                  decoration: const InputDecoration(labelText: 'Peca'),
                  items: parts
                      .map(
                        (part) => DropdownMenuItem<String>(
                          value: part.id,
                          child: Text(part.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedPartId = value;
                      final selected = parts.where((p) => p.id == value).firstOrNull;
                      if (selected != null) {
                        _unitPriceController.text = selected.sellingPrice.toString();
                      }
                    });
                  },
                  validator: (value) {
                    if (itemType == 'part' && (value == null || value.isEmpty)) {
                      return 'Selecione uma peca';
                    }
                    return null;
                  },
                ),
              if (itemType == 'labor')
                DropdownButtonFormField<String>(
                  initialValue: selectedLaborId,
                  decoration: const InputDecoration(labelText: 'Servico'),
                  items: services
                      .map(
                        (service) => DropdownMenuItem<String>(
                          value: service.id,
                          child: Text(service.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedLaborId = value;
                      final selected = services.where((s) => s.id == value).firstOrNull;
                      if (selected != null) {
                        _unitPriceController.text = selected.price.toString();
                      }
                    });
                  },
                  validator: (value) {
                    if (itemType == 'labor' && (value == null || value.isEmpty)) {
                      return 'Selecione um servico';
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Quantidade'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Quantidade obrigatoria';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Informe um numero valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unitPriceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Preco Unitario'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Preco unitario obrigatorio';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Informe um numero valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Adicionar a OS'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _FirstWhereOrNullExtension<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
