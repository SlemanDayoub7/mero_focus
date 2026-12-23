/// A part of a task, e.g. "Practical" or "Theory" under "Maintenance".
/// Stored locally; sessions are linked to it through the subtask log, never
/// through the database schema.
class Subtask {
  const Subtask({
    required this.id,
    required this.taskId,
    required this.name,
    this.done = false,
  });

  final String id;
  final String taskId;
  final String name;
  final bool done;

  Subtask copyWith({String? name, bool? done}) => Subtask(
    id: id,
    taskId: taskId,
    name: name ?? this.name,
    done: done ?? this.done,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'taskId': taskId,
    'name': name,
    'done': done,
  };

  static Subtask? fromJson(Object? source) {
    if (source is! Map) return null;
    final id = source['id'];
    final taskId = source['taskId'];
    final name = source['name'];
    if (id is! String || taskId is! String || name is! String) return null;
    return Subtask(
      id: id,
      taskId: taskId,
      name: name,
      done: source['done'] == true,
    );
  }
}

/// Links one saved focus session to the subtask it was spent on.
class SubtaskLogEntry {
  const SubtaskLogEntry({required this.sessionId, required this.subtaskId});

  final String sessionId;
  final String subtaskId;

  Map<String, Object?> toJson() => <String, Object?>{
    'sessionId': sessionId,
    'subtaskId': subtaskId,
  };

  static SubtaskLogEntry? fromJson(Object? source) {
    if (source is! Map) return null;
    final sessionId = source['sessionId'];
    final subtaskId = source['subtaskId'];
    if (sessionId is! String || subtaskId is! String) return null;
    return SubtaskLogEntry(sessionId: sessionId, subtaskId: subtaskId);
  }
}
