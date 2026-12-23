import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/ids/record_ids.dart';
import '../../domain/entities/subtask.dart';

/// The subtask picked for the current focus session (UI-only state).
final activeSubtaskIdProvider =
    NotifierProvider<ActiveSubtaskIdNotifier, String?>(
      ActiveSubtaskIdNotifier.new,
    );

class ActiveSubtaskIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final subtasksProvider = NotifierProvider<SubtasksNotifier, List<Subtask>>(
  SubtasksNotifier.new,
);

/// Subtasks of every task, kept in local storage as a small JSON list.
class SubtasksNotifier extends Notifier<List<Subtask>> {
  static const String _key = 'subtasks_json';
  bool _disposed = false;

  @override
  List<Subtask> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_load());
    return const <Subtask>[];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        state = <Subtask>[for (final item in decoded) ?Subtask.fromJson(item)];
      }
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(<Object?>[for (final item in state) item.toJson()]),
    );
  }

  List<Subtask> forTask(String taskId) => <Subtask>[
    for (final item in state)
      if (item.taskId == taskId) item,
  ];

  Future<void> add(String taskId, String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty) return;
    state = <Subtask>[
      ...state,
      Subtask(id: newRecordId(), taskId: taskId, name: name),
    ];
    await _persist();
  }

  Future<void> rename(String id, String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty) return;
    state = <Subtask>[
      for (final item in state)
        item.id == id ? item.copyWith(name: name) : item,
    ];
    await _persist();
  }

  Future<void> setDone(String id, {required bool done}) async {
    state = <Subtask>[
      for (final item in state)
        item.id == id ? item.copyWith(done: done) : item,
    ];
    await _persist();
  }

  /// Removing a subtask also removes its time from the subtask totals (the
  /// log entries stay but no longer match an existing subtask).
  Future<void> remove(String id) async {
    state = <Subtask>[
      for (final item in state)
        if (item.id != id) item,
    ];
    await _persist();
  }

  /// Drops every subtask owned by a deleted task.
  Future<void> removeForTask(String taskId) async {
    final before = state.length;
    state = <Subtask>[
      for (final item in state)
        if (item.taskId != taskId) item,
    ];
    if (state.length != before) await _persist();
  }
}

final subtaskLogProvider =
    NotifierProvider<SubtaskLogNotifier, List<SubtaskLogEntry>>(
      SubtaskLogNotifier.new,
    );

class SubtaskLogNotifier extends Notifier<List<SubtaskLogEntry>> {
  static const String _key = 'subtask_log_json';
  bool _disposed = false;

  @override
  List<SubtaskLogEntry> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_load());
    return const <SubtaskLogEntry>[];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        state = <SubtaskLogEntry>[
          for (final item in decoded) ?SubtaskLogEntry.fromJson(item),
        ];
      }
    } catch (_) {}
  }

  Future<void> add(String sessionId, String subtaskId) async {
    state = <SubtaskLogEntry>[
      ...state,
      SubtaskLogEntry(sessionId: sessionId, subtaskId: subtaskId),
    ];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(<Object?>[for (final item in state) item.toJson()]),
    );
  }
}
