import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:productcart/features/initial/presentation/initial_screen.dart';

import 'authentication_page.dart';
import 'providers/auth_provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();

    if (provider.isCheckingSession) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (provider.isAuthenticated) {
      return const InitialScreen();
    }
    if (provider.sessionError != null) {
      return _SessionRecovery(message: provider.sessionError!);
    }
    return const AuthenticationPage();
  }
}

class _SessionRecovery extends StatelessWidget {
  const _SessionRecovery({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Restore session')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: provider.isCheckingSession
                      ? null
                      : provider.initialize,
                  child: const Text('Retry session check'),
                ),
                TextButton(
                  onPressed: provider.continueToLogin,
                  child: const Text('Go to login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
