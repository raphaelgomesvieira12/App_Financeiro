import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/financeiro_provider.dart';
import 'transacao_form_page.dart';

class LancamentosPage extends StatelessWidget {
  const LancamentosPage({super.key});

  String moeda(double valor) {
    return '€ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    final financeiro = context.watch<FinanceiroProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lançamentos'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TransacaoFormPage(tipo: 'receita'),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Nova Receita'),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TransacaoFormPage(tipo: 'despesa'),
                ),
              );
            },
            icon: const Icon(Icons.remove),
            label: const Text('Nova Despesa'),
          ),
          const SizedBox(height: 24),
          if (financeiro.transacoes.isEmpty)
            const Center(
              child: Text('Nenhum lançamento cadastrado.'),
            )
          else
            ...financeiro.transacoes.map((t) {
              final isReceita = t.tipo == 'receita';

              return Card(
                child: ListTile(
                  leading: Icon(
                    isReceita ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isReceita ? Colors.green : Colors.red,
                  ),
                  title: Text(t.descricao),
                  subtitle: Text('${t.categoria} • ${t.data.day}/${t.data.month}/${t.data.year}'),
                  trailing: Text(
                    moeda(t.valor),
                    style: TextStyle(
                      color: isReceita ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
