import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/onboarding_page.dart';
import 'features/tasks/presentation/pages/home_page.dart';
import 'injection_container.dart';

class TaskManagerApp extends StatelessWidget {
  TaskManagerApp({super.key});

  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>()..add(const AuthSubscriptionRequested()),
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: _navigatorKey,
        builder: (context, child) => BlocListener<AuthBloc, AuthState>(
          listenWhen: (p, c) => p.status != c.status,
          // Drop any pushed auth/task screens when the user signs in or out.
          listener: (_, _) =>
              _navigatorKey.currentState?.popUntil((r) => r.isFirst),
          child: child!,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) => p.status != c.status || p.user != c.user,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.unauthenticated:
            return const OnboardingPage();
          case AuthStatus.authenticated:
            return HomePage(
              key: ValueKey(state.user!.uid),
              userId: state.user!.uid,
            );
        }
      },
    );
  }
}
