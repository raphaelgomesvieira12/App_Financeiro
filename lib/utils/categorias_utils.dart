class CategoriasUtils {
  static List<String> receitas = [
    'Salário',
    'Subsídio',
    'Extra',
    'Reembolso',
    'Investimentos',
    'Outros',
  ];

  static List<String> despesas = [
    'Alimentação',
    'Mercado',
    'Combustível',
    'Casa',
    'Renda/Prestação',
    'Água',
    'Luz',
    'Internet',
    'Telemóvel',
    'Saúde',
    'Farmácia',
    'Educação',
    'Transporte',
    'Lazer',
    'Streaming',
    'Vestuário',
    'Restaurante',
    'Outros',
  ];

  static List<String> porTipo(String tipo) {
    if (tipo == 'receita') {
      return receitas;
    }

    return despesas;
  }

  static String sugerirCategoriaPorTexto(String texto) {
    final t = texto.toLowerCase();

    if (t.contains('continente') ||
        t.contains('pingo doce') ||
        t.contains('lidl') ||
        t.contains('aldi') ||
        t.contains('auchan') ||
        t.contains('mercadona') ||
        t.contains('intermarch')) {
      return 'Mercado';
    }

    if (t.contains('galp') ||
        t.contains('repsol') ||
        t.contains('bp') ||
        t.contains('cepsa') ||
        t.contains('combust')) {
      return 'Combustível';
    }

    if (t.contains('farmacia') ||
        t.contains('farmácia') ||
        t.contains('saúde') ||
        t.contains('saude')) {
      return 'Farmácia';
    }

    if (t.contains('netflix') ||
        t.contains('spotify') ||
        t.contains('disney') ||
        t.contains('prime video') ||
        t.contains('hbo')) {
      return 'Streaming';
    }

    if (t.contains('restaurante') ||
        t.contains('cafe') ||
        t.contains('café') ||
        t.contains('burger') ||
        t.contains('mcdonald')) {
      return 'Restaurante';
    }

    return 'Outros';
  }

  static double? tentarExtrairTotal(String texto) {
    final linhas = texto.split('\n');

    final candidatos = <double>[];

    for (final linha in linhas) {
      final l = linha.toLowerCase();

      if (l.contains('total') ||
          l.contains('valor') ||
          l.contains('a pagar') ||
          l.contains('pagamento')) {
        final regex = RegExp(r'(\d+[,.]\d{2})');
        final match = regex.allMatches(linha).toList();

        for (final m in match) {
          final valor = double.tryParse(
            m.group(1)!.replaceAll(',', '.'),
          );

          if (valor != null) {
            candidatos.add(valor);
          }
        }
      }
    }

    if (candidatos.isEmpty) {
      final regex = RegExp(r'(\d+[,.]\d{2})');
      final match = regex.allMatches(texto).toList();

      for (final m in match) {
        final valor = double.tryParse(
          m.group(1)!.replaceAll(',', '.'),
        );

        if (valor != null) {
          candidatos.add(valor);
        }
      }
    }

    if (candidatos.isEmpty) return null;

    candidatos.sort();

    return candidatos.last;
  }
}
