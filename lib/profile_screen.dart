
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  String gamerTag = 'Player';
  int totalMatches = 0;
  int totalWins = 0;
  int totalLosses = 0;
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      setState(() => loading = false);
      return;
    }

    try {
      final profile = await supabase
          .from('users')
          .select('gamer_tag')
          .eq('id', user.id)
          .maybeSingle();

      final entries = await supabase
          .from('match_entries')
          .select('status, match_id, matches(title, status, winner_id, created_at)')
          .eq('user_id', user.id);

      int wins = 0;
      int losses = 0;
      final List<Map<String, dynamic>> records = [];

      for (final item in entries) {
        final match = item['matches'];

        if (match == null) continue;

        final entryStatus = item['status']?.toString();
        final matchStatus = match['status']?.toString();
        final winnerId = match['winner_id']?.toString();

        if (entryStatus == 'refunded' ||
            matchStatus == 'refunded') {
          records.add({
            'title': match['title'] ?? 'Match',
            'result': 'Refunded',
            'date': match['created_at'],
          });
          continue;
        }

        if (matchStatus == 'completed' && winnerId != null) {
          if (winnerId == user.id) {
            wins++;
          } else {
            losses++;
          }
        }

        records.add({
          'title': match['title'] ?? 'Match',
          'result': matchStatus == 'completed'
              ? (winnerId == user.id ? 'Won' : 'Lost')
              : 'Pending',
          'date': match['created_at'],
        });
      }

      if (!mounted) return;

      setState(() {
        gamerTag = profile?['gamer_tag'] ?? 'Player';
        totalMatches = entries.length;
        totalWins = wins;
        totalLosses = losses;
        history = records;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile load error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => loading = true);
              loadProfile();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CircleAvatar(
              radius: 42,
              child: Icon(Icons.person, size: 45),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                gamerTag,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _statCard('Matches', totalMatches),
                _statCard('Wins', totalWins),
                _statCard('Losses', totalLosses),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Match History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (history.isEmpty)
              const Text('No match history yet.')
            else
              ...history.map((item) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.sports_esports),
                    title: Text(item['title'].toString()),
                    subtitle: Text(
                      item['date']?.toString() ?? '',
                    ),
                    trailing: Text(item['result'].toString()),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, int value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}
