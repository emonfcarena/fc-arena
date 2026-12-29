
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  final List<Map<String, dynamic>> _matches = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _supabase
          .from('matches')
          .select()
          .order('created_at', ascending: false);

      final rows = response as List<dynamic>;

      final parsed = rows
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      if (!mounted) return;

      setState(() {
        _matches
          ..clear()
          ..addAll(parsed);

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'ম্যাচ লোড করা যায়নি: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FcArenaColors.navy,
      appBar: AppBar(
        title: const Text('Matches'),
        backgroundColor: FcArenaColors.navy,
        foregroundColor: FcArenaColors.gold,
      ),
      body: RefreshIndicator(
        onRefresh: _loadMatches,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: FcArenaColors.textWhite,
              ),
            ),
          ),
        ],
      );
    }

    if (_matches.isEmpty) {
      return ListView(
        children: const [
          Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'কোনো ম্যাচ পাওয়া যায়নি।',
              style: TextStyle(
                color: FcArenaColors.textMuted,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _matches.length,
      itemBuilder: (context, index) {
        final match = _matches[index];

        final title =
            (match['title'] ?? 'FC Arena Match').toString();

        final status =
            (match['status'] ?? 'Upcoming').toString();

        return Card(
          color: FcArenaColors.cardNavy,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
              title,
              style: const TextStyle(
                color: FcArenaColors.textWhite,
              ),
            ),
            subtitle: Text(
              status,
              style: const TextStyle(
                color: FcArenaColors.textMuted,
              ),
            ),
          ),
        );
      },
    );
  }
}
