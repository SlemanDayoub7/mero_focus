import 'report_pdf_row.dart';
import 'report_pdf_stat.dart';

/// Everything the report page needs, already localized and formatted, so the
/// renderer has no dependency on l10n or the database.
class ReportPdfData {
  const ReportPdfData({
    required this.isRtl,
    required this.title,
    required this.subtitle,
    required this.generated,
    required this.todayLabel,
    required this.todayValue,
    required this.goalText,
    required this.progress,
    required this.stats,
    required this.chartTitle,
    required this.peakLabel,
    required this.bars,
    required this.barLabels,
    required this.rowsTitle,
    required this.rows,
    required this.footer,
  });

  final bool isRtl;
  final String title;
  final String subtitle;
  final String generated;
  final String todayLabel;
  final String todayValue;
  final String goalText;
  final double progress;
  final List<ReportPdfStat> stats;
  final String chartTitle;
  final String peakLabel;
  final List<double> bars;
  final List<String> barLabels;
  final String rowsTitle;
  final List<ReportPdfRow> rows;
  final String footer;
}
