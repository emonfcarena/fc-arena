import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _supabase = Supabase.instance.client;
  final _matchIdController = TextEditingController();
  final _roomCodeController = TextEditingController(text: 'FC102');
  final _reasonController = TextEditingController();
  final _winnerIdController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _matchIdController.dispose();
    _roomCodeController.dispose();
    _reasonController.dispose();
    _winnerIdController.dispose();
    super.dispose();
  }

  Future<void> _callRpc(
    String fn,
    Map<String, dynamic> params,
    String okMsg,
  ) async {
    final matchId = _matchIdController.text.trim();
    if (matchId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('আগে Match UUID বসাও।')),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      await _supabase.rpc(fn, params: params);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(okMsg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$fn এরর: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchId = _matchIdController.text.trim();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'অ্যাডমিন কন্ট্রোল (FC ARENA)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: FcArenaColors.gold,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _matchIdController,
                  decoration: const InputDecoration(
                    labelText: 'Match UUID',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _roomCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Room Code',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _busy
                        ? null
                        : () => _callRpc(
                              'publish_room_code',
                              {
                                'p_match_id': matchId,
                                'p_room_code': _roomCodeController.text.trim(),
                              },
                              'রুম কোড প্রকাশ হয়েছে (৫ মিনিট)!',
                            ),
                    child: const Text('Publish Room Code (5 min)'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _reasonController,
                  decoration: const InputDecoration(
                    labelText: 'ডিসপিউটের কারণ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _callRpc(
                              'mark_match_disputed',
                              {
                                'p_match_id': matchId,
                                'p_reason': _reasonController.text.trim(),
                              },
                              'ম্যাচ Disputed মার্ক হয়েছে।',
                            ),
                    child: const Text('Mark Match Disputed'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => _callRpc(
                              'refund_escrow',
                              {'p_match_id': matchId},
                              '০% ফি-তে এস্ক্রো রিফান্ড সম্পন্ন!',
                            ),
                    child: const Text('Refund Escrow (0% Fee)'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _winnerIdController,
                  decoration: const InputDecoration(
                    labelText: 'Winner User UUID',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _busy
                        ? null
                        : () => _callRpc(
                              'settle_match',
                              {
                                'p_match_id': matchId,
                                'p_winner_id': _winnerIdController.text.trim(),
                              },
                              'ম্যাচ সেটেল সম্পন্ন!',
                            ),
                    child: const Text('Settle Match'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
