import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MetasPage extends StatefulWidget {
  const MetasPage({super.key});

  @override
  State<MetasPage> createState() => _MetasPageState();
}

class _MetasPageState extends State<MetasPage> {
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();

  String _nome = 'Fundo de emergência';
  double _valor = 5000;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nome = prefs.getString('meta_nome') ?? 'Fundo de emergência';
      _valor = prefs.getDouble('meta_valor') ?? 5000;
      _nomeController.text = _nome;
      _valorController.text = _valor.toStringAsFixed(2).replaceAll('.', ',');
    });
  }

  Future<void> _salvar() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0;

    await prefs.setString('meta_nome', _nomeController.text);
    await prefs.setDouble('meta_valor', valor);

    await _carregar();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meta guardada.')),
      );
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progresso = 0.10;

    return Scaffold(
      appBar: AppBar(title: const Text('Metas financeiras')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nomeController,
            decoration: const InputDecoration(
              labelText: 'Nome da meta',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _valorController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Valor da meta',
              prefixText: '€ ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _salvar,
            icon: const Icon(Icons.save),
            label: const Text('Guardar meta'),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Meta: € ${_valor.toStringAsFixed(2).replaceAll('.', ',')}'),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: progresso),
                  const SizedBox(height: 8),
                  const Text('Progresso inicial: 10%'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
