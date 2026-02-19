import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'public_quote_model.dart';

class PublicQuoteScreen extends StatefulWidget {
  const PublicQuoteScreen({required this.token, super.key});

  final String token;

  @override
  State<PublicQuoteScreen> createState() => _PublicQuoteScreenState();
}

class _PublicQuoteScreenState extends State<PublicQuoteScreen> {
  late final Dio _publicDio;

  PublicQuoteResponse? _quote;
  bool _isLoading = true;
  bool _isReplying = false;
  String? _error;
  String? _resultMessage;

  @override
  void initState() {
    super.initState();
    _publicDio = Dio(
      BaseOptions(
        baseUrl: const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://localhost:8000',
        ),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _loadQuote();
  }

  Future<void> _loadQuote() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _publicDio.get<dynamic>('/quotes/public/${widget.token}');
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception('Resposta invalida');
      }

      setState(() {
        _quote = PublicQuoteResponse.fromJson(data);
      });
    } catch (e) {
      setState(() {
        _error = 'Erro ao carregar orçamento: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _reply(String action) async {
    setState(() {
      _isReplying = true;
    });

    try {
      await _publicDio.post<dynamic>(
        '/quotes/public/${widget.token}/reply',
        data: {'action': action},
      );

      if (!mounted) return;

      setState(() {
        _resultMessage = action == 'APPROVED'
            ? 'Orcamento Aprovado com Sucesso!'
            : 'Orcamento Rejeitado.';
        if (_quote != null) {
          _quote = PublicQuoteResponse(
            status: action,
            totalAmount: _quote!.totalAmount,
            items: _quote!.items,
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao responder orçamento: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isReplying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orcamento')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Text(_error!)
                    : _quote == null
                        ? const Text('Orcamento nao encontrado')
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total: R\$ ${_quote!.totalAmount.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: _quote!.items.length,
                                  itemBuilder: (context, index) {
                                    final item = _quote!.items[index];
                                    return ListTile(
                                      title: Text(item.description),
                                      subtitle: Text(
                                        '${item.quantity} x R\$ ${item.unitPrice.toStringAsFixed(2)} = R\$ ${item.lineTotal.toStringAsFixed(2)}',
                                      ),
                                    );
                                  },
                                ),
                              ),
                              if (_resultMessage != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    _resultMessage!,
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                              if (_quote!.status == 'PENDING' && _resultMessage == null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                          onPressed: _isReplying ? null : () => _reply('APPROVED'),
                                          child: const Text('Aprovar Orcamento'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          onPressed: _isReplying ? null : () => _reply('REJECTED'),
                                          child: const Text('Rejeitar'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
          ),
        ),
      ),
    );
  }
}
