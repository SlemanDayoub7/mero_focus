import 'paper_nav_icons.dart';

/// One destination of a [PaperNavBar]: a mark plus the words a screen reader
/// announces. The bar itself shows no labels - the mark carries the meaning.
class PaperNavDestination {
  const PaperNavDestination({required this.mark, required this.label});

  final PaperNavMark mark;
  final String label;
}
