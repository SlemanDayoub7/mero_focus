import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../focus/domain/analytics/focus_analytics.dart';
import '../../../focus/presentation/providers/focus_providers.dart';
import '../providers/report_providers.dart';
import '../theme/report_palette.dart';
import '../widgets/common/report_status.dart';
import '../widgets/insights/year_review_view.dart';

/// "Your year in focus": headline numbers, best day, busiest month and more.
class YearReviewPage extends ConsumerStatefulWidget {
  const YearReviewPage({super.key});

  @override
  ConsumerState<YearReviewPage> createState() => _YearReviewPageState();
}

class _YearReviewPageState extends ConsumerState<YearReviewPage> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sessionsAsync = ref.watch(reportSessionsProvider);
    final preferencesAsync = ref.watch(plannerPreferencesProvider);

    final sources = <AsyncValue<Object>>[sessionsAsync, preferencesAsync];
    Widget body;
    if (sources.any((value) => value.hasError)) {
      body = ReportStatus(
        title: l10n.errorLoadFailed,
        body: l10n.errorGeneric,
        onRetry: () => retryReports(ref),
      );
    } else if (sources.any((value) => !value.hasValue)) {
      body = ReportStatus(loading: true, title: l10n.statusLoading);
    } else {
      final analytics = FocusAnalytics(
        sessionsAsync.value!,
        dailyGoalMinutes: preferencesAsync.value!.dailyGoalMinutes,
        now: DateTime.now(),
      );
      final currentYear = DateTime.now().year;
      body = YearReviewView(
        review: analytics.yearReview(_year),
        year: _year,
        onPrevious: () => setState(() => _year--),
        onNext: () => setState(() {
          if (_year < currentYear) _year++;
        }),
      );
    }

    return Scaffold(
      backgroundColor: context.rc.bg,
      appBar: AppBar(
        backgroundColor: context.rc.bg,
        foregroundColor: context.rc.text,
        elevation: 0,
        title: Text(context.l10n.reportsYearReview),
      ),
      body: body,
    );
  }
}
