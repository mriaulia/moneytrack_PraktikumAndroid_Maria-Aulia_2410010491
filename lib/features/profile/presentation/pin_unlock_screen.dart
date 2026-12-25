import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage.dart';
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
  bool _canUseBiometric = false;
  bool _autoPrompted = false;
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _initBiometric(AppProfile profile) async {
    final bio = ref.read(biometricServiceProvider);
    final storage = ref.read(secureStorageProvider);

    final supported = await bio.isAvailable();
    final enabled = supported ? await storage.isBiometricEnabled(profile.id) : false;

    if (!mounted) return;
    setState(() => _canUseBiometric = enabled);

    if (enabled && !_autoPrompted) {
      _autoPrompted = true;
      await _unlockWithBiometric(profile);
    }
  }

  Future<void> _unlockWithBiometric(AppProfile profile) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final ok = await ref.read(biometricServiceProvider).authenticate(
            reason: 'Buka kunci MoneyTrack untuk ${profile.displayName}',
          );
      if (!ok) {
        if (mounted) {
          setState(() => _error = 'Autentikasi biometrik dibatalkan, gunakan PIN');
        }
        return;
      }
      await ref.read(authStateProvider.notifier).unlockWithProfile(profile);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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

    if (profile != null && !_autoPrompted && !_canUseBiometric) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initBiometric(profile);
      });
    }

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
            if (_canUseBiometric && profile != null) ...[
              OutlinedButton.icon(
                onPressed: _loading ? null : () => _unlockWithBiometric(profile),
                icon: const Icon(Icons.fingerprint),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Buka dengan Biometrik'),
                ),
              ),
              const SizedBox(height: 12),
            ],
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