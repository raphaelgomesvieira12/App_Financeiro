import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transacao.dart';

class BackupService {
  Future<String> exportarBackup(List<Transacao> transacoes) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/backup_app_financeiro.json';

    final dados = {
      'app': 'Ajudante financeiro By RGV Sistemas',
      'versao': '1.0.0',
      'dataBackup': DateTime.now().toIso8601String(),
      'transacoes': transacoes.map((t) {
        return {
          'id': t.id,
          'descricao': t.descricao,
          'valor': t.valor,
          'tipo': t.tipo,
          'categoria': t.categoria,
          'data': t.data.toIso8601String(),
        };
      }).toList(),
    };

    final file = File(path);
    await file.writeAsString(jsonEncode(dados));

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: 'Backup do Ajudante financeiro By RGV Sistemas',
      ),
    );

    return path;
  }

  Future<List<Transacao>?> importarBackup() async {
    return null;
  }
}
