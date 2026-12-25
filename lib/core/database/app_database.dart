import 'package:drift/drift.dart';

import 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart';
import 'tables/accounts.dart';
import 'tables/app_profiles.dart';
import 'tables/categories.dart';
import 'tables/tags.dart';
import 'tables/workspace_members.dart';
import 'tables/workspaces.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  AppProfiles,
  Workspaces,
  WorkspaceMembers,
  Accounts,
  Categories,
  Tags,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(workspaceMembers);
          }
          if (from < 3) {
            await m.createTable(accounts);
            await m.createTable(categories);
            await m.createTable(tags);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}