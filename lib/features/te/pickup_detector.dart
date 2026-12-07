// lib/features/characters/detection/pickup_detector.dart
//
// pubspec.yaml:
//   sensors_plus: ^<latest>
//   flutter_riverpod: ^<your version>

import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// العتبات. القيم الافتراضية تخمين، وبتنضبط بالتجربة على جهازك.
class PickupConfig {
  const PickupConfig({
    this.stillThreshold = 0.2, // انحراف عن خط الأساس: تحت هالقيمة = ثابت
    this.stillJitter =
        0.06, // اهتزاز (انحراف معياري): تحت هالقيمة = على الطاولة مش بالإيد
    this.jitterWindow = const Duration(
      milliseconds: 1000,
    ), // نافذة قياس الاهتزاز
    this.moveThreshold = 0.9, // فوق هالقيمة = حركة حقيقية
    this.stillDuration = const Duration(
      seconds: 3,
    ), // كم لازم يثبت قبل ما "يتسلّح"
    this.moveDuration = const Duration(
      milliseconds: 150,
    ), // كم لازم تستمر الحركة
    this.baselineAlpha = 0.03, // سرعة تتبّع خط الأساس
    this.minJitterSamples = 6, // أقل عدد قراءات بالنافذة لنحكم
  });

  final double stillThreshold;
  final double stillJitter;
  final Duration jitterWindow;
  final double moveThreshold;
  final Duration stillDuration;
  final Duration moveDuration;
  final double baselineAlpha;
  final int minJitterSamples;

  PickupConfig copyWith({
    double? stillThreshold,
    double? stillJitter,
    Duration? jitterWindow,
    double? moveThreshold,
    Duration? stillDuration,
    Duration? moveDuration,
    double? baselineAlpha,
    int? minJitterSamples,
  }) => PickupConfig(
    stillThreshold: stillThreshold ?? this.stillThreshold,
    stillJitter: stillJitter ?? this.stillJitter,
    jitterWindow: jitterWindow ?? this.jitterWindow,
    moveThreshold: moveThreshold ?? this.moveThreshold,
    stillDuration: stillDuration ?? this.stillDuration,
    moveDuration: moveDuration ?? this.moveDuration,
    baselineAlpha: baselineAlpha ?? this.baselineAlpha,
    minJitterSamples: minJitterSamples ?? this.minJitterSamples,
  );
}

class _Sample {
  _Sample(this.time, this.value);
  final DateTime time;
  final double value;
}

/// منطق نقي بدون حساسات، سهل الاختبار.
///
/// "ثابت" هون معناها: انحرافه عن خط الأساس صغير + اهتزازه خلال آخر ثانية
/// صغير كمان. الإيد (حتى لو ثابتة) عندها رجفة بتخلّي الاهتزاز أعلى من الطاولة.
/// لما يتسلّح (ثابت على الطاولة)، أي حركة مستمرة أكتر من moveDuration = رفعة.
/// بعد الرفعة ما يتسلّح من جديد إلا لما يثبت مرة تانية.
class PickupDetector {
  PickupDetector([this.config = const PickupConfig()]);

  /// مش final عشان شاشة الـ debug تقدر تعدّل العتبات لحظياً.
  PickupConfig config;

  final Queue<_Sample> _window = Queue<_Sample>();
  double? _baseline;
  DateTime? _stillSince;
  DateTime? _movingSince;
  bool _armed = false;

  /// قيم للعرض والتشخيص.
  double lastDeviation = 0;
  double lastJitter = double.infinity;

  bool get isArmed => _armed;
  double get baseline => _baseline ?? 0;

  /// [magnitude]: مقدار التسارع الخام (√(x²+y²+z²)) بوحدة m/s².
  /// بترجع true لحظة اكتشاف الرفع.
  bool process(double magnitude, DateTime now) {
    _baseline ??= magnitude;
    final dev = (magnitude - _baseline!).abs();
    lastDeviation = dev;

    // خط الأساس بيتبع القراءة ببطء، بس لما الحركة صغيرة،
    // عشان ما يلحق الرفعة نفسها ويمتصها.
    if (dev < config.moveThreshold) {
      _baseline = _baseline! + config.baselineAlpha * (magnitude - _baseline!);
    }

    // نافذة الاهتزاز
    _window.addLast(_Sample(now, magnitude));
    while (_window.isNotEmpty &&
        now.difference(_window.first.time) > config.jitterWindow) {
      _window.removeFirst();
    }
    lastJitter = _windowStd();

    if (!_armed) {
      final still =
          dev < config.stillThreshold && lastJitter < config.stillJitter;
      if (still) {
        _stillSince ??= now;
        if (now.difference(_stillSince!) >= config.stillDuration) {
          _armed = true;
        }
      } else {
        _stillSince = null;
      }
      return false;
    }

    if (dev > config.moveThreshold) {
      _movingSince ??= now;
      if (now.difference(_movingSince!) >= config.moveDuration) {
        _armed = false;
        _stillSince = null;
        _movingSince = null;
        return true;
      }
    } else {
      // هزّة قصيرة (مثلاً حدا خبط الطاولة): تجاهلها وضل متسلّح
      _movingSince = null;
    }
    return false;
  }

  double _windowStd() {
    final n = _window.length;
    if (n < config.minJitterSamples) return double.infinity;
    var sum = 0.0;
    for (final s in _window) {
      sum += s.value;
    }
    final mean = sum / n;
    var sq = 0.0;
    for (final s in _window) {
      final d = s.value - mean;
      sq += d * d;
    }
    return math.sqrt(sq / n);
  }
}

/// مقدار التسارع الخام.
double accelMagnitude(AccelerometerEvent e) =>
    math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);

/// بيطلع وقت كل رفعة.
Stream<DateTime> pickupStream({PickupConfig config = const PickupConfig()}) {
  final detector = PickupDetector(config);
  return accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
      .where((e) => detector.process(accelMagnitude(e), DateTime.now()))
      .map((_) => DateTime.now());
}

final pickupProvider = StreamProvider<DateTime>((ref) => pickupStream());
