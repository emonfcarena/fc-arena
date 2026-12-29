
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  final List<Map<String, dynamic>> _transactions = [];

  double _balance = 0.0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          _balance = 0.0;
          _transactions.clear();
          _isLoading = false;
        });
        return;
      }

      final profile = await _supabase
          .from('profiles')
          .select('balance')
          .eq('id', user.id)
          .maybeSingle();

      final rows = await _supabase
          .from('transactions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final rawList = rows as List<dynamic>;

      final parsedRows = rawList
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      final rawBalance = profile?['balance'];

      final parsedBalance = rawBalance is num
          ? rawBalance.toDouble()
          : double.tryParse(rawBalance?.toString() ?? '') ?? 0.0;

      if (!mounted) return;

      setState(() {
        _balance = parsedBalance;

        _transactions
          ..clear()
          ..addAll(parsedRows);

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'ওয়ালেট লোড করা যায়নি: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FcArenaColors.navy,
      appBar: AppBar(
        title: const Text('Wallet'),
        backgroundColor: FcArenaColors.navy,
        foregroundColor: FcArenaColors.gold,
      ),
      body: RefreshIndicator(
        onRefresh: _loadWallet,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Card(
              color: FcArenaColors.cardNavy,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Balance',
                      style: TextStyle(
                        color: FcArenaColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _balance.toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: FcArenaColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_errorMessage != null)
              Card(
                color: FcArenaColors.cardNavy,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: FcArenaColors.textWhite,
                    ),
                  ),
                ),
              )
            else if (_transactions.isEmpty)
              const Card(
                color: FcArenaColors.cardNavy,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'কোনো লেনদেন পাওয়া যায়নি।',
                    style: TextStyle(
                      color: FcArenaColors.textMuted,
                    ),
                  ),
                ),
              )
            else
              ..._transactions.map((tx) {
                final title =
                    (tx['type'] ?? 'Transaction').toString();

                final amount =
                    (tx['amount'] ?? '0').toString();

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
                    trailing: Text(
                      amount,
                      style: const TextStyle(
                        color: FcArenaColors.gold,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
