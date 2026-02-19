import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/http_client.dart';
import 'labor_provider.dart';

class LaborFormScreen extends ConsumerStatefulWidget {
  const LaborFormScreen({super.key});

  @override
  ConsumerState<LaborFormScreen> createState() => _LaborFormScreenState();
}

class _LaborFormScreenState extends ConsumerState<LaborFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _estimatedTimeController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _estimatedTimeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final price = double.tryParse(_priceController.text.trim());
    final estimatedTimeText = _estimatedTimeController.text.trim();
    final estimatedTime = estimatedTimeText.isEmpty ? null : int.tryParse(estimatedTimeText);

    if (price == null || (estimatedTimeText.isNotEmpty && estimatedTime == null)) {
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
        '/labor',
        data: {
          'name': _nameController.text.trim(),
          'price': price,
          'estimated_time_minutes': estimatedTime,
        },
      );

      ref.invalidate(laborListProvider);

      if (mounted) {
        context.pop();
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['detail']?.toString() ?? 'Erro ao salvar servico')
          : 'Erro ao salvar servico';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao salvar servico')),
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
      appBar: AppBar(title: const Text('Novo Servico')),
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
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Preco do Servico'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Preco obrigatorio';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Informe um numero valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _estimatedTimeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tempo estimado (minutos)'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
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
