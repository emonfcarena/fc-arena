import 'package:flutter/material.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final List> _matches = [
    {
      'title': 'FC Arena Cup - Qualifier 1',
      'mode': 'Solo / Squad',
      'prize': '500 SAR',
      'status': 'Open',
    },
    {
      'title': 'Midnight Showdown',
      'mode': 'Duo',
      'prize': '250 SAR',
      'status': 'Live Soon',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Matches'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _matches.length,
        itemBuilder: (context, index) {
          final match = _matches[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(match['title'].toString()),
              subtitle: Text('${match['mode']} • Prize: ${match['prize']}'),
              trailing: Chip(
                label: Text(match['status'].toString()),
              ),
            ),
          );
        },
      ),
    );
  }
}
