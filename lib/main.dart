
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_screen.dart';
import 'admin_screen.dart';
import 'matches_screen.dart';
import 'profile_screen.dart';
import 'reset_password_screen.dart';
import 'theme.dart';
import 'wallet_screen.dart';

const String kSupabaseUrl =
    'https://jpbxhxjcxvebiqbeqveg.supabase.co';

const String kSupabaseAnonKey =
    'sb_publishable_XpFrtNxqz9ip_MU6DPofxqQ_0exSB1jK';

final ValueNotifier<bool> isPasswordRecovery =
    ValueNotifier<bool>(false);

StreamSubscription<AuthState>? authSubscription;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: kSupabaseUrl,
    anonKey: kSupabaseAnonKey,
  );

  // Supabase চালু হওয়ার পরই Auth Listener চালু হবে।
  authSubscription = Supabase.instance.client.auth
      .onAuthStateChange
      .listen((data) {
    if (data.event == AuthChangeEvent.passwordRecovery) {
      isPasswordRecovery.value = true;
    }

    if (data.event == AuthChangeEvent.userUpdated ||
        data.event == AuthChangeEvent.signedOut) {
      isPasswordRecovery.value = false;
    }
  });

  runApp(const FcArenaApp());
}

class FcArenaApp extends StatelessWidget {
  const FcArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FC ARENA',
      debugShowCheckedModeBanner: false,
      theme: buildFcArenaTheme(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isPasswordRecovery,
      builder: (context, recovery, child) {
        if (recovery) {
          return const ResetPasswordScreen();
        }

        final session =
            Supabase.instance.client.auth.currentSession;

        if (session == null) {
          return const AuthScreen();
        }

        return const HomeShell();
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const MatchesScreen(),
      const WalletScreen(),
      const AdminScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports),
            label: 'Matches',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
