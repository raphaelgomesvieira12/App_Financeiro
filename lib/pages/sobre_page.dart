import 'package:flutter/material.dart';

class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.account_balance_wallet),
              title: Text('Ajudante financeiro'),
              subtitle: Text('By RGV Sistemas'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.info),
              title: Text('Versão'),
              subtitle: Text('1.0.0'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.privacy_tip),
              title: Text('Privacidade'),
              subtitle: Text('Os dados ficam guardados localmente no dispositivo.'),
            ),
          ),
        ],
      ),
    );
  }
}
