import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transacao.dart';
import '../providers/financeiro_provider.dart';
import '../widgets/resumo_card.dart';
import 'transacao_form_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  String moeda(double valor) {
    return '€ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  Future<void> _abrirMenuTransacao(
    BuildContext context,
    Transacao transacao,
  ) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text('Editar lançamento'),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TransacaoFormPage(
                          tipo: transacao.tipo,
                          transacao: transacao,
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text(
                    'Apagar lançamento',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmarApagar(context, transacao);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmarApagar(
    BuildContext context,
    Transacao transacao,
  ) async {
    final provider = context.read<FinanceiroProvider>();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Apagar lançamento'),
          content: Text(
            'Deseja realmente apagar "${transacao.descricao}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Apagar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true && transacao.id != null) {
      await provider.apagarTransacao(transacao.id!);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lançamento apagado com sucesso.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final financeiro = context.watch<FinanceiroProvider>();
    final progresso = financeiro.progressoReserva;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'App Financeiro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1B5E20),
                  Color(0xFF2E7D32),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo atual',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  moeda(financeiro.saldoAtual),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Reserva: ${moeda(financeiro.reservaSugerida)} / ${moeda(financeiro.metaReserva)}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progresso,
                    minHeight: 9,
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(progresso * 100).toStringAsFixed(1)}% da meta atingida',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            elevation: 0,
            color: financeiro.corSaudeFinanceira.withValues(alpha: 0.12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        financeiro.corSaudeFinanceira.withValues(alpha: 0.20),
                    child: Icon(
                      Icons.monitor_heart,
                      color: financeiro.corSaudeFinanceira,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Saúde financeira',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${financeiro.saudeFinanceira}/100 • ${financeiro.statusSaudeFinanceira}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: financeiro.corSaudeFinanceira,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: financeiro.saudeFinanceira / 100,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(20),
                          color: financeiro.corSaudeFinanceira,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Insights inteligentes',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...financeiro.insights.map(
                    (insight) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline, size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Text(insight)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ResumoCard(
                  titulo: 'Receitas',
                  valor: moeda(financeiro.totalReceitas),
                  icone: Icons.trending_up,
                  cor: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ResumoCard(
                  titulo: 'Despesas',
                  valor: moeda(financeiro.totalDespesas),
                  icone: Icons.trending_down,
                  cor: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const TransacaoFormPage(tipo: 'receita'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Receita'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const TransacaoFormPage(tipo: 'despesa'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.remove),
                  label: const Text('Despesa'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            'Últimos lançamentos',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Toque e segure num lançamento para editar ou apagar.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 10),
          if (financeiro.carregando)
            const Center(child: CircularProgressIndicator())
          else if (financeiro.transacoes.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Nenhum lançamento cadastrado ainda.',
                textAlign: TextAlign.center,
              ),
            )
          else
            ...financeiro.transacoes.map((t) {
              final isReceita = t.tipo == 'receita';

              return InkWell(
                onLongPress: () => _abrirMenuTransacao(context, t),
                child: Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isReceita
                          ? Colors.green.withValues(alpha: 0.15)
                          : Colors.red.withValues(alpha: 0.15),
                      child: Icon(
                        isReceita
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        color: isReceita ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      t.descricao,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${t.categoria} • ${t.data.day}/${t.data.month}/${t.data.year}',
                    ),
                    trailing: Text(
                      moeda(t.valor),
                      style: TextStyle(
                        color: isReceita ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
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
