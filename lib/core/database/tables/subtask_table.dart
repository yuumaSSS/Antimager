import 'package:drift/drift.dart';

import 'task_table.dart';

/// A checklist item belonging to a task (PRD §6.1 follow-up — subtasks).
///
/// Subtasks cascade-delete with their parent task. They carry no points; they
/// are a lightweight breakdown to help the user track progress within a task.
@DataClassName('SubtaskRow')
class Subtasks extends Table {
  TextColumn get id => text()();

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Manual ordering position within the parent task's checklist.
  IntColumn get position => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
