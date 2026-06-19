import '../models/transacao.dart';
import 'database_service.dart';

class TransacaoRepository {
  Future<List<Transacao>> obterTodos() async {
    final db = await DatabaseService.instance.database;

    final resultado = await db.query(
      'transacoes',
      orderBy: 'id DESC',
    );

    return resultado.map((e) {
      return Transacao(
        id: e['id'] as int,
        descricao: e['descricao'].toString(),
        valor: (e['valor'] as num).toDouble(),
        tipo: e['tipo'].toString(),
        categoria: e['categoria'].toString(),
        data: DateTime.parse(e['data'].toString()),
      );
    }).toList();
  }

  Future<int> inserir(Transacao t) async {
    final db = await DatabaseService.instance.database;

    return await db.insert('transacoes', {
      'descricao': t.descricao,
      'valor': t.valor,
      'tipo': t.tipo,
      'categoria': t.categoria,
      'data': t.data.toIso8601String(),
    });
  }

  Future<int> atualizar(Transacao t) async {
    final db = await DatabaseService.instance.database;

    return await db.update(
      'transacoes',
      {
        'descricao': t.descricao,
        'valor': t.valor,
        'tipo': t.tipo,
        'categoria': t.categoria,
        'data': t.data.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> apagar(int id) async {
    final db = await DatabaseService.instance.database;

    return await db.delete(
      'transacoes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
