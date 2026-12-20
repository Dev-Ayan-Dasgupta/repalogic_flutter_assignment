import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:design_system/design_system.dart';

import 'package:core_localization/core_localization.dart';

import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loginAttempted = false;
  bool _passwordVisible = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (!_loginAttempted) return;
        if (state is AuthSignedIn) {
          _loginAttempted = false;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(strings.loginSuccess)));
        } else if (state is AuthSignedOut) {
          _loginAttempted = false;
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.storefront_rounded,
                            size: 42,
                            color: AppColors.brand,
                          ),
                          const SizedBox(height: 22),
                          Text(
                            strings.loginTitle,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            strings.appTitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 28),
                          AppTextField(
                            label: strings.email,
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) =>
                                value != null && value.contains('@')
                                ? null
                                : strings.requiredField,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: strings.password,
                            controller: _password,
                            obscureText: !_passwordVisible,
                            suffixIcon: IconButton(
                              tooltip: _passwordVisible
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: () => setState(
                                () => _passwordVisible = !_passwordVisible,
                              ),
                              icon: Icon(
                                _passwordVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                            validator: (value) =>
                                value != null && value.isNotEmpty
                                ? null
                                : strings.requiredField,
                          ),
                          const SizedBox(height: 20),
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) => PrimaryButton(
                              label: strings.login,
                              busy: state is AuthChecking && _loginAttempted,
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  _loginAttempted = true;
                                  context.read<AuthCubit>().login(
                                    _email.text,
                                    _password.text,
                                  );
                                }
                              },
                            ),
                          ),
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) =>
                                state is AuthSignedOut && state.error != null
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Text(
                                      state.error == 'sessionExpired'
                                          ? strings.sessionExpired
                                          : strings.loginError,
                                      style: const TextStyle(
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            strings.demoAccountHint,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'rep1@tyrios.test  ·  rep2@tyrios.test  ·  manager@tyrios.test',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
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
