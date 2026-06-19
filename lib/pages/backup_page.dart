import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/financeiro_provider.dart';
import '../services/backup_service.dart';

class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = BackupService();

    return Scaffold(
      appBar: AppBar(title: const Text('Backup e Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Exportar backup'),
              subtitle: const Text('Gera um ficheiro JSON com os seus dados.'),
              onTap: () async {
                final provider = context.read<FinanceiroProvider>();

                await service.exportarBackup(provider.transacoes);

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup exportado.')),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Restaurar backup'),
              subtitle: const Text('Importa um ficheiro JSON anterior.'),
              onTap: () async {
                final provider = context.read<FinanceiroProvider>();
                final transacoes = await service.importarBackup();

                if (transacoes == null) return;

                await provider.importarTransacoes(transacoes);

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup restaurado.')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
