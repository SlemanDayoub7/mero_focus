import 'dart:ui' show Path;

/// Parses the generated path data: absolute `M`, `L` and `Z` only.
///
/// The collage backdrop and the navigation marks are emitted as const strings
/// instead of taking an SVG dependency, which keeps them tree-shakeable and
/// lets a painter scale, clip and recolour them at run time. Parsing happens
/// once per distinct string, so a frame only ever does lookups.
final Map<String, Path> _cache = <String, Path>{};

/// Matches one path command or one number, whatever the spacing.
final RegExp _token = RegExp(r'([MLZ])|(-?\d*\.?\d+(?:[eE][-+]?\d+)?)');

/// Turns one generated path string into a [Path], cached by [data].
Path parsePathData(String data) => _cache.putIfAbsent(data, () => _parse(data));

/// Minimal parser for the generated data, which only uses absolute commands.
/// Keeping the parser this small is why the artwork can stay data instead of
/// a third-party SVG package. Generated commands are always written out, so an
/// implicit pair only ever continues a line.
Path _parse(String data) {
  final tokens = <String>[
    for (final match in _token.allMatches(data))
      match.group(1) ?? match.group(2)!,
  ];
  final path = Path();
  var command = '';
  var i = 0;
  while (i < tokens.length) {
    final token = tokens[i];
    if (token.length == 1 && (token == 'M' || token == 'L' || token == 'Z')) {
      command = token;
      i++;
      if (command == 'Z') path.close();
      continue;
    }
    if (i + 1 >= tokens.length) {
      throw FormatException('Path data ends in a lone number: $data');
    }
    final x = double.parse(token);
    final y = double.parse(tokens[i + 1]);
    i += 2;
    switch (command) {
      case 'M':
        path.moveTo(x, y);
        command = 'L';
      case 'L':
        path.lineTo(x, y);
      default:
        throw FormatException('Unsupported path command "$command" in $data');
    }
  }
  return path;
}
