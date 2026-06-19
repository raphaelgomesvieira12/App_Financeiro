import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transacao.dart';
import '../services/transacao_repository.dart';

class FinanceiroProvider extends ChangeNotifier {
  final TransacaoRepository _repository = TransacaoRepository();

  final List<Transacao> _transacoes = [];

  bool _carregando = false;
  bool _metaAutomatica = true;
  double _metaManual = 6000.0;

  List<Transacao> get transacoes => List.unmodifiable(_transacoes);

  bool get carregando => _carregando;
  bool get metaAutomatica => _metaAutomatica;
  double get metaManual => _metaManual;

  double get totalReceitas {
    return _transacoes
        .where((t) => t.tipo == 'receita')
        .fold(0.0, (total, t) => total + t.valor);
  }

  double get totalDespesas {
    return _transacoes
        .where((t) => t.tipo == 'despesa')
        .fold(0.0, (total, t) => total + t.valor);
  }

  double get saldoAtual => totalReceitas - totalDespesas;

  double get reservaSugerida => totalReceitas * 0.10;

  double get percentualGastos {
    if (totalReceitas <= 0) return 0;
    return totalDespesas / totalReceitas;
  }

  double get percentualPoupanca {
    if (totalReceitas <= 0) return 0;
    return saldoAtual / totalReceitas;
  }

  int get saudeFinanceira {
    if (totalReceitas <= 0) return 0;

    int pontos = 0;

    if (saldoAtual > 0) pontos += 30;
    if (percentualGastos <= 0.50) {
      pontos += 30;
    } else if (percentualGastos <= 0.75) {
      pontos += 20;
    } else if (percentualGastos <= 0.90) {
      pontos += 10;
    }

    if (reservaSugerida > 0) pontos += 15;
    if (progressoReserva >= 0.10) pontos += 10;
    if (progressoReserva >= 0.25) pontos += 15;

    if (pontos > 100) return 100;
    return pontos;
  }

  String get statusSaudeFinanceira {
    if (saudeFinanceira >= 80) return 'Excelente';
    if (saudeFinanceira >= 60) return 'Boa';
    if (saudeFinanceira >= 40) return 'Atenção';
    return 'Crítica';
  }

  Color get corSaudeFinanceira {
    if (saudeFinanceira >= 80) return Colors.green;
    if (saudeFinanceira >= 60) return Colors.lightGreen;
    if (saudeFinanceira >= 40) return Colors.orange;
    return Colors.red;
  }

  List<String> get insights {
    final lista = <String>[];

    if (totalReceitas <= 0) {
      lista.add('Adicione uma receita para começar a análise financeira.');
      return lista;
    }

    lista.add(
      'Você gastou ${(percentualGastos * 100).toStringAsFixed(1)}% das suas receitas.',
    );

    if (saldoAtual > 0) {
      lista.add(
        'Mantendo este ritmo, poderá guardar € ${saldoAtual.toStringAsFixed(2).replaceAll('.', ',')} este mês.',
      );
    } else {
      lista.add('As despesas estão acima das receitas. Reveja os gastos.');
    }

    final faltaReserva = metaReserva - reservaSugerida;

    if (faltaReserva > 0) {
      lista.add(
        'Faltam € ${faltaReserva.toStringAsFixed(2).replaceAll('.', ',')} para atingir a meta da reserva.',
      );
    } else {
      lista.add('Parabéns! A meta da reserva foi atingida.');
    }

    if (percentualGastos <= 0.50) {
      lista.add('Excelente controlo: as despesas estão abaixo de 50% das receitas.');
    } else if (percentualGastos <= 0.75) {
      lista.add('Atenção moderada: as despesas estão entre 50% e 75% das receitas.');
    } else {
      lista.add('Alerta: as despesas estão muito altas em relação às receitas.');
    }

    return lista;
  }

  double get metaReserva {
    if (_metaAutomatica) {
      return totalDespesas * 6;
    }

    return _metaManual;
  }

  double get progressoReserva {
    if (metaReserva <= 0) return 0;

    final progresso = reservaSugerida / metaReserva;

    if (progresso > 1) return 1;

    return progresso;
  }

  Map<String, double> get despesasPorCategoria {
    final Map<String, double> categorias = {};

    for (final t in _transacoes) {
      if (t.tipo != 'despesa') continue;

      categorias[t.categoria] = (categorias[t.categoria] ?? 0) + t.valor;
    }

    return categorias;
  }

  Future<void> carregarTudo() async {
    _carregando = true;
    notifyListeners();

    await carregarConfiguracoes();

    final dados = await _repository.obterTodos();

    _transacoes
      ..clear()
      ..addAll(dados);

    _carregando = false;
    notifyListeners();
  }

  Future<void> carregarConfiguracoes() async {
    final prefs = await SharedPreferences.getInstance();

    _metaAutomatica = prefs.getBool('metaAutomatica') ?? true;
    _metaManual = prefs.getDouble('metaManual') ?? 6000.0;
  }

  Future<void> salvarConfiguracoesReserva({
    required bool metaAutomatica,
    required double metaManual,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('metaAutomatica', metaAutomatica);
    await prefs.setDouble('metaManual', metaManual);

    _metaAutomatica = metaAutomatica;
    _metaManual = metaManual;

    notifyListeners();
  }

  Future<void> adicionarTransacao(Transacao transacao) async {
    final id = await _repository.inserir(transacao);
    _transacoes.insert(0, transacao.copyWith(id: id));
    notifyListeners();
  }

  Future<void> atualizarTransacao(Transacao transacao) async {
    if (transacao.id == null) return;

    await _repository.atualizar(transacao);

    final index = _transacoes.indexWhere((t) => t.id == transacao.id);

    if (index >= 0) {
      _transacoes[index] = transacao;
      notifyListeners();
    }
  }

  Future<void> apagarTransacao(int id) async {
    await _repository.apagar(id);
    _transacoes.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> importarTransacoes(List<Transacao> lista) async {
    for (final transacao in lista) {
      final id = await _repository.inserir(transacao);

      _transacoes.insert(
        0,
        transacao.copyWith(id: id),
      );
    }

    notifyListeners();
  }}

