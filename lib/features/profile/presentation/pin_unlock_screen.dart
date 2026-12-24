import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';
import 'auth_provider.dart';
import 'auth_state.dart';

class PinUnlockScreen extends ConsumerStatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  ConsumerState<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends ConsumerState<PinUnlockScreen> {
  final _pinController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlock(String profileId) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repo = ref.read(profileRepositoryProvider);
      final valid = await repo.verifyPin(profileId, _pinController.text.trim());
      if (!valid) {
        setState(() => _error = 'PIN salah');
        return;
      }
      final profile = await repo.findById(profileId);
      if (profile != null) {
        await ref.read(authStateProvider.notifier).unlockWithProfile(profile);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider).valueOrNull;
    final profile = authState is AuthNeedsPin ? authState.profile : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buka Kunci Aplikasi'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(authStateProvider.notifier).logoutAndForget(),
            child: const Text('Ganti Akun'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              profile != null
                  ? 'Masukkan PIN untuk ${profile.displayName}'
                  : 'Masukkan PIN',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'PIN 6 digit',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) {
                if (profile != null) _unlock(profile.id);
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const Spacer(),
            FilledButton(
              onPressed:
                  (_loading || profile == null) ? null : () => _unlock(profile.id),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Buka Kunci'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}