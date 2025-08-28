class Id {
  final int value;

  const Id(this.value);

  @override
  bool operator ==(Object other) =>
      other is Id && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => '$value';
}

class CharacterData {
  const CharacterData({
    this.id = const Id(-1),
    this.name = '',
    this.description = '',
    this.imageUrl
  });

  final Id id;
  final String name;
  final String description;
  final String? imageUrl;
}
