import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/features/focus/domain/entities/subtask.dart';
import 'package:mero_focus/features/focus/presentation/providers/subtasks_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'subtasks belong to a task and support add, done, rename and remove',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await Future<void>.delayed(Duration.zero);

      final notifier = container.read(subtasksProvider.notifier);
      await notifier.add('task-1', 'Theory');
      await notifier.add('task-1', 'Practical');
      await notifier.add('task-2', 'Other');

      final first = container
          .read(subtasksProvider)
          .firstWhere(
            (item) => item.taskId == 'task-1' && item.name == 'Theory',
          );
      expect(first.done, isFalse);

      await notifier.setDone(first.id, done: true);
      expect(
        container
            .read(subtasksProvider)
            .firstWhere((item) => item.id == first.id)
            .done,
        isTrue,
      );

      await notifier.rename(first.id, 'Theory 2');
      expect(
        container
            .read(subtasksProvider)
            .firstWhere((item) => item.id == first.id)
            .name,
        'Theory 2',
      );

      await notifier.removeForTask('task-1');
      expect(
        container.read(subtasksProvider).map((item) => item.taskId),
        <String>['task-2'],
      );

      final restored = Subtask.fromJson(<String, Object?>{
        'id': first.id,
        'taskId': 'task-1',
        'name': 'Theory 2',
        'done': true,
      });
      expect(restored, isNotNull);
      expect(restored!.done, isTrue);
      expect(restored.taskId, 'task-1');
    },
  );
}
