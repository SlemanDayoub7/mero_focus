import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings that belong to the reports (weekly goal, weekly reminder). They
/// are kept with `shared_preferences`, so no existing entity or database
/// migration is needed.
class ReportSettings {
  const ReportSettings({this.weeklyGoalMinutes = 0, this.weeklyReportEnabled = false});

  /// 0 = no weekly goal set.
  final int weeklyGoalMinutes;
  final bool weeklyReportEnabled;

  ReportSettings copyWith({int? weeklyGoalMinutes, bool? weeklyReportEnabled}) =>
      ReportSettings(
        weeklyGoalMinutes: weeklyGoalMinutes ?? this.weeklyGoalMinutes,
        weeklyReportEnabled: weeklyReportEnabled ?? this.weeklyReportEnabled,
      );
}

const String _kWeeklyGoalKey = 'reports.weeklyGoalMinutes';
const String _kWeeklyReportKey = 'reports.weeklyReportEnabled';

class ReportSettingsNotifier extends AsyncNotifier<ReportSettings> {
  @override
  Future<ReportSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    return ReportSettings(
      weeklyGoalMinutes: prefs.getInt(_kWeeklyGoalKey) ?? 0,
      weeklyReportEnabled: prefs.getBool(_kWeeklyReportKey) ?? false,
    );
  }

  ReportSettings get _current => state.value ?? const ReportSettings();

  Future<void> setWeeklyGoal(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kWeeklyGoalKey, minutes);
    state = AsyncData(_current.copyWith(weeklyGoalMinutes: minutes));
  }

  Future<void> setWeeklyReportEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kWeeklyReportKey, enabled);
    state = AsyncData(_current.copyWith(weeklyReportEnabled: enabled));
  }
}

final reportSettingsProvider =
    AsyncNotifierProvider<ReportSettingsNotifier, ReportSettings>(
      ReportSettingsNotifier.new,
    );
