import 'package:hive/hive.dart';

class CharacterData {
  const CharacterData({
    this.id = const Id(-1),
    this.name = '',
    this.description = const CharacterDescription(),
    this.imageUrl
  });

  final Id id;
  final String name;
  final CharacterDescription description;
  final String? imageUrl;
}

class CharacterDescription {
  const CharacterDescription({
    this.status,
    this.species,
    this.type,
    this.gender
  });

  final String? status;
  final String? species;
  final String? type;
  final String? gender;
}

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

class IdAdapter extends TypeAdapter<Id> {
  @override
  int get typeId => 0;

  @override
  Id read(BinaryReader reader) {
    return Id(reader.readInt());
  }

  @override
  void write(BinaryWriter writer, Id obj) {
    writer.writeInt(obj.value);
  }
}
