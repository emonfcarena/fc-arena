import 'package:flutter/material.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 0.0;

  final List> _txns = [
    {
      'title': 'Welcome Bonus',
      'amount': '+0.00 SAR',
      'status': 'Completed',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                title: const Text('Current Balance'),
                subtitle: Text('${_balance.toStringAsFixed(2)} SAR'),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Transactions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _txns.length,
                itemBuilder: (context, index) {
                  final txn = _txns[index];
                  return Card(
                    child: ListTile(
                      title: Text(txn['title'].toString()),
                      subtitle: Text(txn['status'].toString()),
                      trailing: Text(txn['amount'].toString()),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
