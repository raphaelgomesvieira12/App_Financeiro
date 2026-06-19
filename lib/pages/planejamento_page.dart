import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlanejamentoPage extends StatefulWidget {
  const PlanejamentoPage({super.key});

  @override
  State<PlanejamentoPage> createState() => _PlanejamentoPageState();
}

class _PlanejamentoPageState extends State<PlanejamentoPage> {
  final _receitaController = TextEditingController();
  final _gastosController = TextEditingController();

  double receita = 0;
  double gastos = 0;

  double get disponivel => receita - gastos;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      receita = prefs.getDouble('planejamento_receita') ?? 0;
      gastos = prefs.getDouble('planejamento_gastos') ?? 0;
      _receitaController.text = receita.toStringAsFixed(2).replaceAll('.', ',');
      _gastosController.text = gastos.toStringAsFixed(2).replaceAll('.', ',');
    });
  }

  Future<void> _salvar() async {
    final prefs = await SharedPreferences.getInstance();

    receita = double.tryParse(_receitaController.text.replaceAll(',', '.')) ?? 0;
    gastos = double.tryParse(_gastosController.text.replaceAll(',', '.')) ?? 0;

    await prefs.setDouble('planejamento_receita', receita);
    await prefs.setDouble('planejamento_gastos', gastos);

    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Planejamento guardado.')),
      );
    }
  }

  @override
  void dispose() {
    _receitaController.dispose();
    _gastosController.dispose();
    super.dispose();
  }

  String moeda(double valor) => '€ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Planejamento mensal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _receitaController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Receita prevista',
              prefixText: '€ ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _gastosController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Gastos previstos',
              prefixText: '€ ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _salvar,
            icon: const Icon(Icons.save),
            label: const Text('Guardar planejamento'),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Disponível previsto'),
              subtitle: Text(moeda(disponivel)),
            ),
          ),
        ],
      ),
    );
  }
}
