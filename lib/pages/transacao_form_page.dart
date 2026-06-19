import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transacao.dart';
import '../providers/financeiro_provider.dart';
import '../utils/categorias_utils.dart';

class TransacaoFormPage extends StatefulWidget {
  final String tipo;
  final Transacao? transacao;
  final String? descricaoInicial;
  final double? valorInicial;
  final String? categoriaInicial;

  const TransacaoFormPage({
    super.key,
    required this.tipo,
    this.transacao,
    this.descricaoInicial,
    this.valorInicial,
    this.categoriaInicial,
  });

  @override
  State<TransacaoFormPage> createState() => _TransacaoFormPageState();
}

class _TransacaoFormPageState extends State<TransacaoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  late String _categoria;

  bool get editando => widget.transacao != null;

  @override
  void initState() {
    super.initState();

    final categorias = CategoriasUtils.porTipo(widget.tipo);

    _descricaoController.text =
        widget.transacao?.descricao ?? widget.descricaoInicial ?? '';

    final valor = widget.transacao?.valor ?? widget.valorInicial;
    _valorController.text =
        valor == null ? '' : valor.toStringAsFixed(2).replaceAll('.', ',');

    _categoria =
        widget.transacao?.categoria ??
        widget.categoriaInicial ??
        categorias.first;
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final valor = double.parse(
      _valorController.text.replaceAll(',', '.'),
    );

    final transacao = Transacao(
      id: widget.transacao?.id,
      descricao: _descricaoController.text.trim(),
      valor: valor,
      tipo: widget.tipo,
      categoria: _categoria,
      data: widget.transacao?.data ?? DateTime.now(),
    );

    final provider = context.read<FinanceiroProvider>();

    if (editando) {
      await provider.atualizarTransacao(transacao);
    } else {
      await provider.adicionarTransacao(transacao);
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categorias = CategoriasUtils.porTipo(widget.tipo);
    final isReceita = widget.tipo == 'receita';

    return Scaffold(
      appBar: AppBar(
        title: Text(editando
            ? 'Editar lançamento'
            : isReceita
                ? 'Nova receita'
                : 'Nova despesa'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Icon(
                      isReceita
                          ? Icons.trending_up
                          : Icons.trending_down,
                      size: 56,
                      color: isReceita ? Colors.green : Colors.red,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _descricaoController,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Informe uma descrição.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _valorController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Valor',
                        prefixText: ' ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final valor = double.tryParse(
                          (value ?? '').replaceAll(',', '.'),
                        );

                        if (valor == null || valor <= 0) {
                          return 'Informe um valor válido.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: categorias.contains(_categoria)
                          ? _categoria
                          : categorias.first,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
                      ),
                      items: categorias.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setState(() {
                          _categoria = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _salvar,
                        icon: const Icon(Icons.save),
                        label: Text(editando ? 'Guardar alterações' : 'Guardar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
