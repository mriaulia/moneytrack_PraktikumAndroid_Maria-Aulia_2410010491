import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/presentation/auth_provider.dart';
import '../../workspace/presentation/workspace_switcher_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final ws = session.activeWorkspace;
    final profile = session.activeProfile;

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => showModalBottomSheet(
            context: context,
            builder: (_) => const WorkspaceSwitcherSheet(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ws?.name ?? 'MoneyTrack'),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Kunci Aplikasi',
            icon: const Icon(Icons.lock_outline),
            onPressed: () => ref.read(authStateProvider.notifier).lock(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Selamat datang, ${profile?.displayName ?? 'User'}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('Workspace aktif: ${ws?.name ?? '-'} (${ws?.type ?? '-'})'),
          ],
        ),
      ),
    );
  }
}