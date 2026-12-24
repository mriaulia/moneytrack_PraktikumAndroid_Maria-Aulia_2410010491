import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

class WorkspaceSwitcherSheet extends ConsumerWidget {
  const WorkspaceSwitcherSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final profile = session.activeProfile;
    if (profile == null) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pilih Workspace',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<Workspace>>(
              future: ref.read(workspaceRepositoryProvider).forProfile(profile.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? [];
                return Column(
                  children: items.map((ws) {
                    final selected = ws.id == session.activeWorkspace?.id;
                    return ListTile(
                      leading: Icon(
                        ws.type == 'family' ? Icons.groups : Icons.person,
                      ),
                      title: Text(ws.name),
                      subtitle: Text(ws.type),
                      trailing: selected ? const Icon(Icons.check) : null,
                      onTap: () async {
                        await ref
                            .read(authStateProvider.notifier)
                            .switchWorkspace(ws);
                        if (context.mounted) Navigator.pop(context);
                      },
                    );
                  }).toList(),
                );
              },
            ),
            const Divider(),
            OutlinedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                final controller = TextEditingController();
                String type = 'family';
                final created = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => StatefulBuilder(
                    builder: (ctx, setLocal) => AlertDialog(
                      title: const Text('Workspace Baru'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              labelText: 'Nama Workspace',
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButton<String>(
                            value: type,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                value: 'personal',
                                child: Text('Personal'),
                              ),
                              DropdownMenuItem(
                                value: 'family',
                                child: Text('Family'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setLocal(() => type = v);
                            },
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Simpan'),
                        ),
                      ],
                    ),
                  ),
                );
                if (created == true && controller.text.trim().isNotEmpty) {
                  await ref
                      .read(authStateProvider.notifier)
                      .createWorkspaceAndSelect(
                        name: controller.text.trim(),
                        type: type,
                      );
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Workspace'),
            ),
          ],
        ),
      ),
    );
  }
}