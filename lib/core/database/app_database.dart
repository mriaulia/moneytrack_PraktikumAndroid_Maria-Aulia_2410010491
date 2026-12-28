import 'package:drift/drift.dart';

import 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart';
import 'tables/accounts.dart';
import 'tables/app_profiles.dart';
import 'tables/categories.dart';
import 'tables/tags.dart';
import 'tables/transaction_attachments.dart';
import 'tables/transaction_tag_links.dart';
import 'tables/transactions.dart';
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
  Transactions,
  TransactionTagLinks,
  TransactionAttachments,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement('PRAGMA foreign_keys = ON');
          await _createIndexes();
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
          if (from < 4) {
            await m.createTable(transactions);
            await m.createTable(transactionTagLinks);
            await m.createTable(transactionAttachments);
            await _createIndexes();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_workspace_date '
      'ON transactions(workspace_id, transaction_date DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_account_date '
      'ON transactions(account_id, transaction_date DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_category '
      'ON transactions(category_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_linked '
      'ON transactions(linked_transaction_id)',
    );
  }
}