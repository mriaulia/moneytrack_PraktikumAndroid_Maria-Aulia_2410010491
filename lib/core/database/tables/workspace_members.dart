import 'package:drift/drift.dart';

class WorkspaceMembers extends Table {
  TextColumn get workspaceId => text()();
  TextColumn get profileId => text()();
  TextColumn get role => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get joinedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {workspaceId, profileId};
}