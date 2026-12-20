import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('backup storage channel never replies with kotlin.Unit', () {
    // Flutter's engine cannot encode kotlin.Unit: a Kotlin method that ends in
    // Unit passed to result.success crashes the app inside the reply callback.
    // writeFile/deleteFile return Unit, so runIo must normalize it to null.
    final source = File(
      'android/app/src/main/kotlin/com/sleman/mero_focus/BackupStorageChannel.kt',
    ).readAsStringSync();

    expect(source, contains('val payload = if (value is Unit) null else value'));
    expect(source, contains('result.success(payload)'));
    expect(source, isNot(contains('result.success(value)')));
  });
}
