import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final _supabase = Supabase.instance.client;
  List> _matches = [];
  bool _loading = true;
  bool _busy = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadMatches();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadMatches() async {
    setState(() => _loading = true);
    try {
      final rows = await _supabase
          .from('matches')
          .select()
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _matches = List>.from(rows);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ম্যাচ লোড হয়নি: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _lockEscrow(String matchId) async {
    setState(() => _busy = true);
    try {
      await _supabase.rpc('lock_escrow', params: {'p_match_id': matchId});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('এস্ক্রো লক সম্পন্ন হয়েছে!')),
        );
      }
      await _loadMatches();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('এস্ক্রো লক এরর: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _formatRemaining(String? deadlineIso) {
    if (deadlineIso == null) return 'টাইমার নেই';
    final deadline = DateTime.tryParse(deadlineIso)?.toLocal();
    if (deadline == null) return 'টাইমার নেই';
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) return 'সময় শেষ';
    final mins = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadMatches,
      child: _matches.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('কোনো লাইভ ম্যাচ পাওয়া যায়নি।')),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _matches.length,
              itemBuilder: (context, index) {
                final m = _matches[index];
                final id = m['id'].toString();
                final title = (m['title'] ?? m['game'] ?? 'FC Arena Match').toString();
                final status = (m['status'] ?? 'open').toString();
                final roomCode = (m['room_code'] ?? '---').toString();
                final fee = m['entry_fee']?.toString() ?? '0';
                final timerText = _formatRemaining(m['join_deadline']?.toString());

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: FcArenaColors.gold,
                                ),
                              ),
                            ),
                            Text(
                              status.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: FcArenaColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Entry Fee: $fee • Room: $roomCode'),
                        const SizedBox(height: 4),
                        Text('Join Timer: $timerText'),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _busy ? null : () => _lockEscrow(id),
                            child: const Text('Lock Escrow'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
