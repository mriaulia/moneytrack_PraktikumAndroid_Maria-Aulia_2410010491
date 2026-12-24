import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showChangePinDialog(
    BuildContext context,
    WidgetRef ref,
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final profile = session.activeProfile;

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
            leading: const Icon(Icons.pin),
            title: const Text('Ganti PIN'),
            onTap: profile == null
                ? null
                : () => _showChangePinDialog(context, ref, profile.id),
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