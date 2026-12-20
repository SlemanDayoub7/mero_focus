/// A study subject/category. Stored in the existing `Tags` table.
class Subject {
  const Subject({this.id, required this.name, required this.colorHex});

  final String? id;
  final String name;
  final String colorHex;

  Subject copyWith({String? id, String? name, String? colorHex}) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
    );
  }
}
