class Transacao {
  final int? id;
  final String descricao;
  final double valor;
  final String tipo;
  final String categoria;
  final DateTime data;

  Transacao({
    this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    required this.data,
  });

  Transacao copyWith({
    int? id,
    String? descricao,
    double? valor,
    String? tipo,
    String? categoria,
    DateTime? data,
  }) {
    return Transacao(
      id: id ?? this.id,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      tipo: tipo ?? this.tipo,
      categoria: categoria ?? this.categoria,
      data: data ?? this.data,
    );
  }
}
