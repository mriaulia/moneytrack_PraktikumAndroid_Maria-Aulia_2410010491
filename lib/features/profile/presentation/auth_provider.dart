import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage.dart';
import '../../workspace/data/workspace_repository.dart';
import '../data/profile_repository.dart';
import 'auth_state.dart';

class SessionState {
  final AppProfile? activeProfile;
  final Workspace? activeWorkspace;

  const SessionState({this.activeProfile, this.activeWorkspace});

  SessionState copyWith({
    AppProfile? activeProfile,
    Workspace? activeWorkspace,
    bool clearProfile = false,
    bool clearWorkspace = false,
  }) {
    return SessionState(
      activeProfile: clearProfile ? null : (activeProfile ?? this.activeProfile),
      activeWorkspace:
          clearWorkspace ? null : (activeWorkspace ?? this.activeWorkspace),
    );
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  void setProfile(AppProfile? profile) {
    state = state.copyWith(
      activeProfile: profile,
      clearProfile: profile == null,
      clearWorkspace: true,
    );
  }

  void setWorkspace(Workspace workspace) {
    state = state.copyWith(activeWorkspace: workspace);
  }

  void logout() {
    state = const SessionState();
  }
}

final authStateProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final session = ref.watch(sessionProvider);

    if (session.activeProfile != null && session.activeWorkspace != null) {
      return AuthReady(session.activeProfile!, session.activeWorkspace!);
    }

    if (session.activeProfile != null) {
      return AuthNeedsWorkspace(session.activeProfile!);
    }

    final storage = ref.read(secureStorageProvider);
    final profileRepo = ref.read(profileRepositoryProvider);

    final savedId = await storage.readActiveProfileId();
    if (savedId == null) return const AuthNeedsOnboarding();

    final profile = await profileRepo.findById(savedId);
    if (profile == null) {
      await storage.clearActiveProfileId();
      return const AuthNeedsOnboarding();
    }

    return AuthNeedsPin(profile);
  }

  Future<void> unlockWithProfile(AppProfile profile) async {
    final wsRepo = ref.read(workspaceRepositoryProvider);
    final workspaces = await wsRepo.forProfile(profile.id);
    final notifier = ref.read(sessionProvider.notifier);

    notifier.setProfile(profile);
    if (workspaces.isNotEmpty) {
      notifier.setWorkspace(workspaces.first);
    }
    ref.invalidateSelf();
  }

  Future<AppProfile> createProfileAndLogin({
    required String displayName,
    required String pin,
  }) async {
    final repo = ref.read(profileRepositoryProvider);
    final profile = await repo.createProfile(
      displayName: displayName,
      pin: pin,
    );
    await ref.read(secureStorageProvider).saveActiveProfileId(profile.id);
    ref.read(sessionProvider.notifier).setProfile(profile);
    return profile;
  }

  Future<Workspace> createWorkspaceAndSelect({
    required String name,
    required String type,
  }) async {
    final profile = ref.read(sessionProvider).activeProfile;
    if (profile == null) throw StateError('Tidak ada profil aktif');
    final repo = ref.read(workspaceRepositoryProvider);
    final ws = await repo.createWorkspace(
      name: name,
      type: type,
      ownerProfileId: profile.id,
    );
    ref.read(sessionProvider.notifier).setWorkspace(ws);
    return ws;
  }

  Future<void> switchWorkspace(Workspace workspace) async {
    ref.read(sessionProvider.notifier).setWorkspace(workspace);
  }

  void lock() {
    ref.read(sessionProvider.notifier).logout();
  }

  Future<void> logoutAndForget() async {
    ref.read(sessionProvider.notifier).logout();
    await ref.read(secureStorageProvider).clearActiveProfileId();
    ref.invalidateSelf();
  }
}