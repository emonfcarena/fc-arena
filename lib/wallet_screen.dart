import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _supabase = Supabase.instance.client;
  final _picker = ImagePicker();
  final _matchIdController = TextEditingController();

  Map<String, dynamic>? _profile;
  List> _txns = [];
  bool _loading = true;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  @override
  void dispose() {
    _matchIdController.dispose();
    super.dispose();
  }

  Future<void> _loadWallet() async {
    setState(() => _loading = true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final txns = await _supabase
          .from('wallet_transactions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(20);

      if (mounted) {
        setState(() {
          _profile = profile;
          _txns = List>.from(txns);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ওয়ালেট লোড হয়নি: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _uploadMatchProof() async {
    final user = _supabase.auth.currentUser;
    final matchId = _matchIdController.text.trim();
    if (user == null) return;
    if (matchId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('আগে Match UUID বসাও।')),
      );
      return;
    }

    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final ext = file.name.split('.').last.toLowerCase();
      final path = '${user.id}/$matchId-${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _supabase.storage.from('match-proofs').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: 'image/$ext', upsert: true),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ম্যাচ প্রুফ আপলোড হয়েছে!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('আপলোড এরর: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  String _formatMoney(dynamic value) {
    final numVal = num.tryParse(value?.toString() ?? '0') ?? 0;
    return NumberFormat('#,##0.##').format(numVal);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final balance = _formatMoney(_profile?['wallet_balance'] ?? 0);
    final locked = _formatMoney(_profile?['locked_escrow'] ?? 0);

    return RefreshIndicator(
      onRefresh: _loadWallet,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ওয়ালেট ব্যালেন্স',
                    style: TextStyle(color: FcArenaColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    balance,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: FcArenaColors.gold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Locked Escrow: $locked'),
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
                  const Text(
                    'Match Proof Upload',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: FcArenaColors.gold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _matchIdController,
                    decoration: const InputDecoration(
                      labelText: 'Match UUID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _uploading ? null : _uploadMatchProof,
                      icon: const Icon(Icons.upload),
                      label: Text(_uploading ? 'Uploading...' : 'Upload Proof Image'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'সাম্প্রতিক লেনদেন',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: FcArenaColors.gold,
            ),
          ),
          const SizedBox(height: 8),
          if (_txns.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text('কোনো লেনদেন পাওয়া যায়নি।'),
              ),
            )
          else
            ..._txns.map(
              (tx) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text((tx['type'] ?? 'transaction').toString()),
                  subtitle: Text((tx['status'] ?? '').toString()),
                  trailing: Text(
                    _formatMoney(tx['amount'] ?? 0),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: FcArenaColors.gold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
