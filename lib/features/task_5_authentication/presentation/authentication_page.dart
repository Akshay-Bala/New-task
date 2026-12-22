import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';

class AuthenticationPage extends StatefulWidget {
  const AuthenticationPage({super.key});

  @override
  State<AuthenticationPage> createState() => _AuthenticationPageState();
}

class _AuthenticationPageState extends State<AuthenticationPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _selectedUsername;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AuthProvider>().loadLoginUsers());
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.lock_outline, size: 56),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome back',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  _buildUserPicker(provider),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usernameController,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a username.';
                      }
                      return null;
                    },
                    onChanged: (_) => provider.clearLoginError(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _hidePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(provider),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.key_outlined),
                      suffixIcon: IconButton(
                        tooltip: _hidePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () {
                          setState(() {
                            _hidePassword = !_hidePassword;
                          });
                        },
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a password.';
                      }
                      return null;
                    },
                    onChanged: (_) => provider.clearLoginError(),
                  ),
                  if (provider.loginError != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      provider.loginError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  if (provider.userListError != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      provider.userListError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    TextButton(
                      onPressed: provider.retryLoadingUsers,
                      child: const Text('Retry loading users'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: provider.isSubmitting
                        ? null
                        : () => _submit(provider),
                    child: provider.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Log in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserPicker(AuthProvider provider) {
    if (provider.isLoadingUsers && provider.loginUsers.isEmpty) {
      return const LinearProgressIndicator();
    }
    if (provider.loginUsers.isEmpty) return const SizedBox.shrink();

    return DropdownButtonFormField<String>(
      initialValue: _selectedUsername,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Choose a demo user',
        helperText: 'Selecting a user fills in their /users credentials.',
        border: OutlineInputBorder(),
      ),
      items: provider.loginUsers
          .map(
            (user) => DropdownMenuItem(
              value: user.username,
              child: Text(user.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (username) {
        if (username == null) return;
        for (final user in provider.loginUsers) {
          if (user.username == username) {
            setState(() {
              _selectedUsername = username;
              _usernameController.text = user.username;
              _passwordController.text = user.password;
            });
            break;
          }
        }
      },
    );
  }

  Future<void> _submit(AuthProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    await provider.login(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );
  }
}
