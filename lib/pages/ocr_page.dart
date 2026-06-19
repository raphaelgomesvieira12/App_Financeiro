import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../utils/categorias_utils.dart';
import 'transacao_form_page.dart';

class OcrPage extends StatefulWidget {
  const OcrPage({super.key});

  @override
  State<OcrPage> createState() => _OcrPageState();
}

class _OcrPageState extends State<OcrPage> {
  String _texto = 'Nenhum talão lido ainda.';
  String _categoriaSugerida = 'Outros';
  double? _valorSugerido;

  Future<void> _lerTalao() async {
    final picker = ImagePicker();
    final imagem = await picker.pickImage(source: ImageSource.camera);

    if (imagem == null) return;

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final input = InputImage.fromFilePath(imagem.path);
    final result = await recognizer.processImage(input);
    await recognizer.close();

    final categoria = CategoriasUtils.sugerirCategoriaPorTexto(result.text);
    final valor = CategoriasUtils.tentarExtrairTotal(result.text);

    setState(() {
      _texto = result.text;
      _categoriaSugerida = categoria;
      _valorSugerido = valor;
    });
  }

  void _criarDespesa() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransacaoFormPage(
          tipo: 'despesa',
          descricaoInicial: 'Despesa por talão',
          valorInicial: _valorSugerido,
          categoriaInicial: _categoriaSugerida,
        ),
      ),
    );
  }

  String moeda(double? valor) {
    if (valor == null) return 'Não identificado';
    return ' ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    final temSugestao = _valorSugerido != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ler talão'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: _lerTalao,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Fotografar talão'),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Categoria sugerida'),
              subtitle: Text(_categoriaSugerida),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.euro),
              title: const Text('Valor sugerido'),
              subtitle: Text(moeda(_valorSugerido)),
            ),
          ),
          if (temSugestao)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FilledButton.icon(
                onPressed: _criarDespesa,
                icon: const Icon(Icons.add),
                label: const Text('Criar despesa com estes dados'),
              ),
            ),
          const SizedBox(height: 20),
          const Text(
            'Texto reconhecido:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_texto),
            ),
          ),
        ],
      ),
    );
  }
}
