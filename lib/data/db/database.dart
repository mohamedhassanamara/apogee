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
    SeasonRows,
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
    UrgeRows,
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
  int get schemaVersion => version;

  /// 2 added seasons, urge checks, the frog of the day, if-then plans and identities.
  static const version = 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Only adds. Nothing that exists is rewritten, so no task, streak or XP can get lost here.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(seasonRows);
        await m.createTable(urgeRows);
        await m.createIndex(urgesLogicalDay);
        await m.addColumn(taskRows, taskRows.frogDay);
        await m.addColumn(taskRows, taskRows.cue);
        await m.addColumn(habitRows, habitRows.identity);
        await m.addColumn(goalRows, goalRows.identity);
      }
    },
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
