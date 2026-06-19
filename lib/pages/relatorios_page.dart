import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/financeiro_provider.dart';

class RelatoriosPage extends StatelessWidget {
  const RelatoriosPage({super.key});

  String moeda(double valor) {
    return '€ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    final financeiro = context.watch<FinanceiroProvider>();
    final categorias = financeiro.despesasPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalDespesas = financeiro.totalDespesas;
    final totalReceitas = financeiro.totalReceitas;
    final maiorValor = [
      totalReceitas,
      totalDespesas,
      1.0,
    ].reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Receitas x Despesas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        maxY: maiorValor * 1.2,
                        barGroups: [
                          BarChartGroupData(
                            x: 0,
                            barRods: [
                              BarChartRodData(
                                toY: totalReceitas,
                                width: 42,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 1,
                            barRods: [
                              BarChartRodData(
                                toY: totalDespesas,
                                width: 42,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ],
                          ),
                        ],
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value == 0) {
                                  return const Text('Receitas');
                                }
                                if (value == 1) {
                                  return const Text('Despesas');
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: true),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.trending_up, color: Colors.green),
              title: const Text('Total de receitas'),
              subtitle: Text(moeda(totalReceitas)),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.trending_down, color: Colors.red),
              title: const Text('Total de despesas'),
              subtitle: Text(moeda(totalDespesas)),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Saldo atual'),
              subtitle: Text(moeda(financeiro.saldoAtual)),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Despesas por categoria',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (categorias.isEmpty)
                    const Text('Ainda não existem despesas cadastradas.')
                  else
                    SizedBox(
                      height: 260,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 42,
                          sections: categorias.map((categoria) {
                            final percentual = totalDespesas == 0
                                ? 0.0
                                : categoria.value / totalDespesas;

                            return PieChartSectionData(
                              value: categoria.value,
                              title:
                                  '${(percentual * 100).toStringAsFixed(0)}%',
                              radius: 82,
                              titleStyle: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  ...categorias.map((categoria) {
                    final percentual = totalDespesas == 0
                        ? 0.0
                        : categoria.value / totalDespesas;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              categoria.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${moeda(categoria.value)} • ${(percentual * 100).toStringAsFixed(1)}%',
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Meta da reserva',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${moeda(financeiro.reservaSugerida)} / ${moeda(financeiro.metaReserva)}',
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: financeiro.progressoReserva,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(financeiro.progressoReserva * 100).toStringAsFixed(1)}% concluído',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
