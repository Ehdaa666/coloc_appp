import 'package:flutter/material.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bilan des dépenses')),
      body: const Center(
        child: Text('Bilan des dépenses (à implémenter)'),
      ),
    );
  }
}
