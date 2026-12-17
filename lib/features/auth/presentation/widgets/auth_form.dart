import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../bloc/auth_bloc.dart';
import 'social_login_row.dart';

enum AuthMode { signUp, login }

/// Shared form used by the sign-up and login screens.
class AuthForm extends StatefulWidget {
  const AuthForm({super.key, required this.mode, required this.onSwitchMode});

  final AuthMode mode;
  final VoidCallback onSwitchMode;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _emailValid = false;

  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  bool get _isLogin => widget.mode == AuthMode.login;

  @override
  void initState() {
    super.initState();
    _email.addListener(() {
      final valid = _emailRegex.hasMatch(_email.text.trim());
      if (valid != _emailValid) setState(() => _emailValid = valid);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    bloc.add(
      _isLogin
          ? SignInRequested(_email.text, _password.text)
          : SignUpRequested(_email.text, _password.text),
    );
  }

  void _forgotPassword() {
    final email = _email.text.trim();
    if (!_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Enter your email above, then tap "Forgot password?"',
            ),
          ),
        );
      return;
    }
    context.read<AuthBloc>().add(PasswordResetRequested(email));
  }

  String? _validateEmail(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value)) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Password is required';
    if (!_isLogin && value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (p, c) =>
          (c.errorMessage != null && p.errorMessage != c.errorMessage) ||
          (c.infoMessage != null && p.infoMessage != c.infoMessage),
      listener: (context, state) {
        final isError = state.errorMessage != null;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: isError ? AppColors.danger : AppColors.success,
              content: Text(state.errorMessage ?? state.infoMessage!),
            ),
          );
      },
      builder: (context, state) {
        return Form(
          key: _formKey,
          child: Column(
            children: [
              const AppLogo(size: 84),
              const SizedBox(height: 8),
              Text(
                _isLogin ? 'Welcome back!' : "Let's get started!",
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 32),
              LabeledField(
                label: 'Email address',
                child: TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: _validateEmail,
                  decoration: InputDecoration(
                    hintText: 'you@example.com',
                    suffixIcon: _emailValid
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.textDark,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              LabeledField(
                label: 'Password',
                trailing: _isLogin
                    ? GestureDetector(
                        onTap: state.isSubmitting ? null : _forgotPassword,
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : null,
                child: TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: [
                    _isLogin
                        ? AutofillHints.password
                        : AutofillHints.newPassword,
                  ],
                  validator: _validatePassword,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: state.isSubmitting ? null : _submit,
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isLogin ? 'Log in' : 'Sign up'),
              ),
              const SizedBox(height: 28),
              Text(
                _isLogin ? 'or log in with' : 'or sign up with',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              const SocialLoginRow(),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLogin
                        ? "Don't have an account? "
                        : 'Already an account? ',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      context.read<AuthBloc>().add(const AuthMessageCleared());
                      widget.onSwitchMode();
                    },
                    child: Text(
                      _isLogin ? 'Get started!' : 'Log in',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
