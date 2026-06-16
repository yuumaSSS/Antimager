import '../../../../core/constants/app_constants.dart';
import 'quadrant.dart';
import 'recurrence.dart';
import 'task_status.dart';

/// A single Eisenhower-matrix task — the core domain entity (PRD §6.1).
///
/// This is an immutable, framework-free value object. Persistence mapping
/// to/from Drift rows happens in the data layer, never here.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.quadrant,
    this.deadline,
    required this.points,
    this.status = TaskStatus.active,
    this.recurrence = Recurrence.none,
    this.penaltyApplied = false,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String? description;
  final Quadrant quadrant;
  final DateTime? deadline;

  /// Game-points value (1..10).
  final int points;

  final TaskStatus status;

  /// How this task repeats after completion.
  final Recurrence recurrence;

  /// Whether the deadline-miss penalty has already been applied (runs once).
  final bool penaltyApplied;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  /// The point penalty incurred if this task misses its deadline:
  /// half its value, rounded down (PRD §6.1).
  int get penaltyAmount => points ~/ 2;

  /// Whether [points] is within the allowed range.
  bool get hasValidPoints =>
      points >= AppConstants.minTaskPoints &&
      points <= AppConstants.maxTaskPoints;

  /// Whether this active task is past its deadline at [now].
  bool isOverdueAt(DateTime now) =>
      status == TaskStatus.active &&
      deadline != null &&
      now.isAfter(deadline!);

  Task copyWith({
    String? title,
    String? Function()? description,
    Quadrant? quadrant,
    DateTime? Function()? deadline,
    int? points,
    TaskStatus? status,
    Recurrence? recurrence,
    bool? penaltyApplied,
    DateTime? updatedAt,
    DateTime? Function()? completedAt,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description != null ? description() : this.description,
      quadrant: quadrant ?? this.quadrant,
      deadline: deadline != null ? deadline() : this.deadline,
      points: points ?? this.points,
      status: status ?? this.status,
      recurrence: recurrence ?? this.recurrence,
      penaltyApplied: penaltyApplied ?? this.penaltyApplied,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt != null ? completedAt() : this.completedAt,
    );
  }
}
