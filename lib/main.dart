// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'features/investigations/investigations_list_page.dart';
import 'features/investigations/investigation_workspace_page.dart';
import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';

import 'core/cache/hive_cache.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveCache.init();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: TraceIntelApp()));
}

final _router = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = session != null;
    final isAuthRoute =
        state.matchedLocation.startsWith('/login') ||
        state.matchedLocation.startsWith('/register');

    if (!isLoggedIn && !isAuthRoute) {
      return '/login';
    }
    if (isLoggedIn && isAuthRoute) {
      return '/home';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) =>
          const InvestigationsListPage(), // Ganti dashboard dengan list investigasi sebagai home sementara
    ),
    GoRoute(
      path: '/investigation/:id',
      builder: (context, state) => InvestigationWorkspacePage(
        investigationId: state.pathParameters['id']!,
      ),
    ),
  ],
);

class TraceIntelApp extends StatelessWidget {
  const TraceIntelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TraceIntel Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}
