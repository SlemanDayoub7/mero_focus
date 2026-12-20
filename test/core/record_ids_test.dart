import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/ids/record_ids.dart';

void main() {
  test('newRecordId returns a unique RFC 4122 version 7 UUID', () {
    final ids = <String>{for (var i = 0; i < 100; i++) newRecordId()};

    expect(ids, hasLength(100));
    for (final id in ids) {
      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    }
  });

  test('legacyRecordId is a deterministic UUID that scopes by table', () {
    final first = legacyRecordId('tags', 1);
    final again = legacyRecordId('tags', 1);
    final otherTable = legacyRecordId('tasks', 1);
    final otherId = legacyRecordId('tags', 2);

    expect(first, again);
    expect(
      first,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(first, isNot(otherTable));
    expect(first, isNot(otherId));
  });
}
