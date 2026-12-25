import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/secure_storage.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _biometricSupported = false;
  bool _biometricEnabled = false;
  bool _loadingBiometric = true;
  String? _loadedProfileId;

  Future<void> _loadBiometricStatus(String profileId) async {
    final bio = ref.read(biometricServiceProvider);
    final storage = ref.read(secureStorageProvider);

    final supported = await bio.isAvailable();
    final enabled = supported ? await storage.isBiometricEnabled(profileId) : false;

    if (!mounted) return;
    setState(() {
      _loadedProfileId = profileId;
      _biometricSupported = supported;
      _biometricEnabled = enabled;
      _loadingBiometric = false;
    });
  }

  Future<void> _toggleBiometric(String profileId, bool value) async {
    final bio = ref.read(biometricServiceProvider);
    final storage = ref.read(secureStorageProvider);

    if (value) {
      final ok = await bio.authenticate(
        reason: 'Aktifkan kunci biometrik untuk MoneyTrack',
      );
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Verifikasi biometrik gagal atau dibatalkan')),
          );
        }
        return;
      }
    }

    await storage.setBiometricEnabled(profileId, value);
    if (!mounted) return;
    setState(() => _biometricEnabled = value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value ? 'Biometrik diaktifkan' : 'Biometrik dinonaktifkan',
        ),
      ),
    );
  }

  Future<void> _showChangePinDialog(
    BuildContext context,
    String profileId,
  ) async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: 'PIN Lama'),
            ),
            TextField(
              controller: newCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: 'PIN Baru'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await ref.read(profileRepositoryProvider).changePin(
                      profileId: profileId,
                      oldPin: oldCtrl.text.trim(),
                      newPin: newCtrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN berhasil diubah')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    oldCtrl.dispose();
    newCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final profile = session.activeProfile;

    if (profile != null && _loadedProfileId != profile.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadBiometricStatus(profile.id);
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Keamanan')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(profile?.displayName ?? 'Pengguna'),
            subtitle: Text('Workspace: ${session.activeWorkspace?.name ?? '-'}'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Akun Keuangan'),
            subtitle: const Text('Kelola akun & saldo awal'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.accounts),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Kategori'),
            subtitle: const Text('Atur kategori pemasukan & pengeluaran'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.categories),
          ),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('Tag'),
            subtitle: const Text('Kelola label transaksi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.tags),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Buka Kunci Biometrik'),
            subtitle: Text(
              _loadingBiometric
                  ? 'Memeriksa dukungan perangkat...'
                  : _biometricSupported
                      ? 'Gunakan sidik jari / biometrik saat unlock'
                      : 'Tidak tersedia di perangkat / browser ini',
            ),
            value: _biometricEnabled,
            onChanged: (profile == null || _loadingBiometric || !_biometricSupported)
                ? null
                : (val) => _toggleBiometric(profile.id, val),
          ),
          ListTile(
            leading: const Icon(Icons.pin),
            title: const Text('Ganti PIN'),
            onTap: profile == null
                ? null
                : () => _showChangePinDialog(context, profile.id),
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Kunci Aplikasi'),
            onTap: () => ref.read(authStateProvider.notifier).lock(),
          ),
          ListTile(
            leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
            title: Text(
              'Keluar & Hapus Sesi Perangkat',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: () =>
                ref.read(authStateProvider.notifier).logoutAndForget(),
          ),
        ],
      ),
    );
  }
}