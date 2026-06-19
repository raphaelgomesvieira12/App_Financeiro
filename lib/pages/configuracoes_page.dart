import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/financeiro_provider.dart';
import '../services/pin_service.dart';
import 'backup_page.dart';
import 'metas_page.dart';
import 'ocr_page.dart';
import 'planejamento_page.dart';
import 'sobre_page.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  final _metaController = TextEditingController();
  final _pinService = PinService();

  bool _metaAutomatica = true;
  bool _pinAtivo = false;

  @override
  void initState() {
    super.initState();
    _carregarPin();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final financeiro = context.watch<FinanceiroProvider>();

    _metaAutomatica = financeiro.metaAutomatica;
    _metaController.text =
        financeiro.metaManual.toStringAsFixed(2).replaceAll('.', ',');
  }

  @override
  void dispose() {
    _metaController.dispose();
    super.dispose();
  }

  Future<void> _carregarPin() async {
    final existe = await _pinService.existePin();

    if (!mounted) return;

    setState(() {
      _pinAtivo = existe;
    });
  }

  Future<String?> _pedirPin({
    required String titulo,
    required String descricao,
  }) async {
    final controller = TextEditingController();

    final resultado = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(titulo),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(descricao),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'PIN de 4 dígitos',
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (resultado == null || resultado.length != 4) {
      return null;
    }

    return resultado;
  }

  Future<void> _criarOuAlterarPin() async {
    final novoPin = await _pedirPin(
      titulo: _pinAtivo ? 'Alterar PIN' : 'Criar PIN',
      descricao: 'Defina um PIN de 4 dígitos para proteger o app.',
    );

    if (novoPin == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN inválido. Informe 4 dígitos.')),
        );
      }
      return;
    }

    await _pinService.guardarPin(novoPin);
    await _carregarPin();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_pinAtivo
              ? 'PIN atualizado com sucesso.'
              : 'PIN criado com sucesso.'),
        ),
      );
    }
  }

  Future<void> _removerPin() async {
    final pinAtual = await _pedirPin(
      titulo: 'Remover PIN',
      descricao: 'Introduza o PIN atual para remover a proteção.',
    );

    if (pinAtual == null) return;

    final valido = await _pinService.validarPin(pinAtual);

    if (!valido) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN incorreto.')),
        );
      }
      return;
    }

    await _pinService.removerPin();
    await _carregarPin();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN removido com sucesso.')),
      );
    }
  }

  Future<void> _salvarReserva() async {
    final valor = double.tryParse(_metaController.text.replaceAll(',', '.')) ?? 0;

    await context.read<FinanceiroProvider>().salvarConfiguracoesReserva(
          metaAutomatica: _metaAutomatica,
          metaManual: valor <= 0 ? 6000.0 : valor,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuração da reserva guardada.')),
      );
    }
  }

  void _abrir(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final financeiro = context.watch<FinanceiroProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Segurança',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Card(
            child: ListTile(
              leading: Icon(_pinAtivo ? Icons.lock : Icons.lock_open),
              title: const Text('PIN de acesso'),
              subtitle: Text(
                _pinAtivo
                    ? 'Ativo. O app pedirá PIN ao abrir.'
                    : 'Inativo. Toque para criar um PIN.',
              ),
              trailing: FilledButton(
                onPressed: _criarOuAlterarPin,
                child: Text(_pinAtivo ? 'Alterar' : 'Criar'),
              ),
            ),
          ),
          if (_pinAtivo)
            Card(
              child: ListTile(
                leading: const Icon(Icons.no_encryption),
                title: const Text('Remover PIN'),
                subtitle: const Text('Desativar proteção de acesso ao app.'),
                trailing: FilledButton.tonal(
                  onPressed: _removerPin,
                  child: const Text('Remover'),
                ),
              ),
            ),

          const SizedBox(height: 18),
          const Text(
            'Reserva',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('Meta automática da reserva'),
              subtitle: const Text('Calcula 6x o valor das despesas atuais'),
              value: _metaAutomatica,
              onChanged: (value) {
                setState(() {
                  _metaAutomatica = value;
                });
              },
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _metaController,
            enabled: !_metaAutomatica,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Meta manual da reserva',
              prefixText: '€ ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _salvarReserva,
            icon: const Icon(Icons.save),
            label: const Text('Guardar reserva'),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.savings),
              title: const Text('Meta atual'),
              subtitle: Text(
                financeiro.metaAutomatica
                    ? 'Automática: 6x despesas'
                    : 'Manual: € ${financeiro.metaManual.toStringAsFixed(2).replaceAll('.', ',')}',
              ),
            ),
          ),

          const SizedBox(height: 18),
          const Text(
            'Ferramentas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Backup e Restore'),
              subtitle: const Text('Exportar backup em JSON. Restore será ativado depois.'),
              onTap: () => _abrir(context, const BackupPage()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.flag),
              title: const Text('Metas financeiras'),
              subtitle: const Text('Criar objetivo financeiro.'),
              onTap: () => _abrir(context, const MetasPage()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Planejamento mensal'),
              subtitle: const Text('Receitas e gastos previstos.'),
              onTap: () => _abrir(context, const PlanejamentoPage()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.document_scanner),
              title: const Text('OCR de talões'),
              subtitle: const Text('Fotografar talão e reconhecer texto.'),
              onTap: () => _abrir(context, const OcrPage()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Sobre'),
              subtitle: const Text('Ajudante financeiro By RGV Sistemas.'),
              onTap: () => _abrir(context, const SobrePage()),
            ),
          ),
        ],
      ),
    );
  }
}
