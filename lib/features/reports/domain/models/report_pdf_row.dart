/// One horizontal bar (e.g. a subject): [fraction] is 0..1.
class ReportPdfRow {
  const ReportPdfRow({
    required this.label,
    required this.fraction,
    required this.value,
  });

  final String label;
  final double fraction;
  final String value;
}
