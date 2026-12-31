import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import 'converters.dart';
import 'tables.gen.dart';

part 'database.g.dart';

@DataClassName('SettingRow')
class SettingRows extends Table {
  @override
  String get tableName => 'settings';
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    SettingRows,
    AreaRows,
    GoalRows,
    MilestoneRows,
    ProjectRows,
    TaskRows,
    SubtaskRows,
    TimeBlockRows,
    HabitRows,
    HabitLogRows,
    RoutineRows,
    RoutineStepRows, //
    RoutineRunRows,
    SleepPlanRows,
    SleepLogRows,
    FocusSessionRows,
    ScreenGroupRows,
    ScreenSampleRows,
    ScreenPassRows,
    BookRows,
    BookNoteRows,
    ReadingSessionRows,
    WorkoutRows,
    WorkSessionRows,
    CheckInRows,
    ReviewRows,
    QuestRows,
    StationModuleRows,
    ShopItemRows,
    AchievementRows,
    DaySummaryRows,
    SavedViewRows,
    RuleRows,
    RuleRunRows, LedgerEntryRows, PairedBrowserRows, AppliedOperationRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = OFF');
      await customStatement('PRAGMA synchronous = NORMAL');
      // A notification action may write from a second connection.
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA busy_timeout = 4000');
    },
  );

  late final Map<String, TableInfo> tablesByName = {for (final t in allTables) t.actualTableName: t};
}
