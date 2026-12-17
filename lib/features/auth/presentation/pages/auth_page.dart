import 'package:flutter/material.dart';

import '../widgets/auth_form.dart';

/// Sign-up and login screen. The footer link swaps between the two modes.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.initialMode = AuthMode.signUp});

  final AuthMode initialMode;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AuthMode _mode = widget.initialMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: AuthForm(
                  key: ValueKey(_mode),
                  mode: _mode,
                  onSwitchMode: () => setState(
                    () => _mode = _mode == AuthMode.login
                        ? AuthMode.signUp
                        : AuthMode.login,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
