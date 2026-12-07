// lib/features/characters/ui/pickup_debug_screen.dart

// ignore_for_file: avoid_print

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mero_focus/features/te/pickup_detector.dart';
import 'package:sensors_plus/sensors_plus.dart';

class PickupDebugScreen extends StatefulWidget {
  const PickupDebugScreen({super.key});

  @override
  State<PickupDebugScreen> createState() => _PickupDebugScreenState();
}

class _PickupDebugScreenState extends State<PickupDebugScreen> {
  // مؤقت للتشخيص: stillDuration صفر = يتسلّح فوراً بدون انتظار
  final _detector = PickupDetector(
    const PickupConfig(stillDuration: Duration.zero),
  );
  StreamSubscription<AccelerometerEvent>? _sub;

  int _events = 0;
  int _pickups = 0;
  double _peak = 0;
  double _stillJitter = 0.06;
  String? _error;

  // معايرة على الطاولة
  bool _calibrating = false;
  final List<double> _calibSamples = [];
  DateTime? _calibStart;
  DateTime? _calibEnd;

  @override
  void initState() {
    super.initState();
    _sub = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen(
          (e) {
            final wasArmed = _detector.isArmed;
            final picked = _detector.process(accelMagnitude(e), DateTime.now());
            final nowArmed = _detector.isArmed;

            if (wasArmed != nowArmed) {
              print(
                '[DBG] armed: $wasArmed -> $nowArmed '
                '(dev=${_detector.lastDeviation.toStringAsFixed(2)}, '
                'jitter=${_detector.lastJitter.toStringAsFixed(3)})',
              );
            }
            if (picked) print('[DBG] >>> رفعة <<<');

            if (_calibrating) {
              final nowT = DateTime.now();
              final j = _detector.lastJitter;
              if (nowT.isAfter(_calibStart!) && j.isFinite) {
                _calibSamples.add(j);
              }
              if (nowT.isAfter(_calibEnd!)) {
                _calibrating = false;
                if (_calibSamples.isEmpty) {
                  print('[DBG] معايرة فشلت: ما وصلت قراءات');
                } else {
                  _calibSamples.sort();
                  final median = _calibSamples[_calibSamples.length ~/ 2];
                  final maxJ = _calibSamples.last;
                  _stillJitter = (median * 3).clamp(0.02, 0.5).toDouble();
                  _detector.config = _detector.config.copyWith(
                    stillJitter: _stillJitter,
                  );
                  print(
                    '[DBG] معايرة: وسيط=${median.toStringAsFixed(3)} '
                    'أعلى=${maxJ.toStringAsFixed(3)} -> '
                    'عتبة=${_stillJitter.toStringAsFixed(3)}',
                  );
                }
              }
            }

            if (!mounted) return;
            setState(() {
              _events++;
              if (_detector.lastDeviation > _peak) {
                _peak = _detector.lastDeviation;
              }
              if (picked) _pickups++;
            });
          },
          onError: (Object err, StackTrace st) {
            print('[DBG] ERROR: $err');
            if (mounted) setState(() => _error = err.toString());
          },
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _startCalibration() {
    final now = DateTime.now();
    setState(() {
      _calibrating = true;
      _calibSamples.clear();
      // نستنى ثانية عشان لمسة الزر ما تدخل بالقياس، وبعدين نقيس ثانيتين
      _calibStart = now.add(const Duration(milliseconds: 1000));
      _calibEnd = now.add(const Duration(milliseconds: 3000));
    });
  }

  Widget _row(String label, String value, {Color? color}) => ListTile(
    dense: true,
    title: Text(label),
    trailing: Text(
      value,
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final jitter = _detector.lastJitter;
    final jitterText = jitter.isFinite ? jitter.toStringAsFixed(3) : '...';
    final cfg = _detector.config;

    return Scaffold(
      appBar: AppBar(title: const Text('Pickup debug')),
      body: ListView(
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'خطأ: $_error',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          _row(
            'أحداث الحساس',
            '$_events',
            color: _events == 0 ? Colors.red : Colors.green,
          ),
          _row('الانحراف الحالي', _detector.lastDeviation.toStringAsFixed(3)),
          _row(
            'الاهتزاز (آخر ثانية)',
            jitterText,
            color: jitter < cfg.stillJitter ? Colors.green : Colors.orange,
          ),
          _row('أعلى انحراف', _peak.toStringAsFixed(3)),
          _row(
            'متسلّح؟',
            _detector.isArmed ? 'نعم' : 'لا',
            color: _detector.isArmed ? Colors.green : Colors.orange,
          ),
          _row('عدد الرفعات', '$_pickups'),
          const Divider(),
          ListTile(
            title: Text(
              'عتبة الاهتزاز: ${_stillJitter.toStringAsFixed(3)}  (أقل منها = على الطاولة)',
            ),
            subtitle: Slider(
              min: 0.01,
              max: 0.5,
              value: _stillJitter,
              onChanged: (v) => setState(() {
                _stillJitter = v;
                _detector.config = _detector.config.copyWith(stillJitter: v);
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: _calibrating ? null : _startCalibration,
              child: Text(
                _calibrating
                    ? 'عم أعاير... لا تلمس الموبايل'
                    : 'معايرة على الطاولة',
              ),
            ),
          ),
          TextButton(
            onPressed: () => setState(() {
              _peak = 0;
              _pickups = 0;
            }),
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
  }
}
