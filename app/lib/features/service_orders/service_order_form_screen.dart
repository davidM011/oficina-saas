import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/http_client.dart';
import '../vehicles/vehicles_provider.dart';
import 'service_orders_provider.dart';

class ServiceOrderFormScreen extends ConsumerStatefulWidget {
  const ServiceOrderFormScreen({super.key});

  @override
  ConsumerState<ServiceOrderFormScreen> createState() => _ServiceOrderFormScreenState();
}

class _ServiceOrderFormScreenState extends ConsumerState<ServiceOrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedVehicleId;
  bool _isSaving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedVehicleId == null || _selectedVehicleId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um veiculo')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(dioProvider).post<dynamic>(
        '/service-orders',
        data: {'vehicle_id': _selectedVehicleId},
      );

      ref.invalidate(serviceOrdersListProvider);

      if (mounted) {
        context.pop();
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['detail']?.toString() ?? 'Erro ao abrir OS')
          : 'Erro ao abrir OS';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao abrir OS')),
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
    final vehiclesAsync = ref.watch(vehiclesListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nova OS')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: vehiclesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Text('Erro ao carregar veiculos: $error'),
          ),
          data: (vehicles) {
            return Form(
              key: _formKey,
              child: ListView(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedVehicleId,
                    decoration: const InputDecoration(labelText: 'Veiculo'),
                    items: vehicles
                        .map(
                          (vehicle) => DropdownMenuItem<String>(
                            value: vehicle.id,
                            child: Text('${vehicle.model} - ${vehicle.plate}'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedVehicleId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veiculo obrigatorio';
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
                        : const Text('Abrir OS'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
