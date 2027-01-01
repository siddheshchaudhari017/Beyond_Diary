import 'package:flutter/foundation.dart';

/// One thing that can be chosen for a character. The names are the server's.
enum AvatarPart {
  body,
  skin,
  hair,
  hairColour,
  eyes,
  eyeColour,
  brows,
  mouth,
  beard,
  top,
  topColour,
  bottom,
  bottomColour,
  shoes,
  shoesColour,
  glasses,
  hat,
}

/// The cartoon character of one person.
@immutable
class Avatar {
  const Avatar(this._parts);

  /// Null when the server has none or sends something unreadable.
  static Avatar? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return Avatar({
      for (final part in AvatarPart.values)
        part: switch (json[part.name]) {
          final String code => code,
          _ => standard[part],
        },
    });
  }

  /// Shown to everyone who has not made a character.
  static const standard = Avatar({
    AvatarPart.body: 'male',
    AvatarPart.skin: 'peach',
    AvatarPart.hair: 'quiff',
    AvatarPart.hairColour: 'espresso',
    AvatarPart.eyes: 'round',
    AvatarPart.eyeColour: 'brown',
    AvatarPart.brows: 'thick',
    AvatarPart.mouth: 'smile',
    AvatarPart.beard: 'none',
    AvatarPart.top: 'polo',
    AvatarPart.topColour: 'blue',
    AvatarPart.bottom: 'jeans',
    AvatarPart.bottomColour: 'navy',
    AvatarPart.shoes: 'sneakers',
    AvatarPart.shoesColour: 'white',
    AvatarPart.glasses: 'none',
    AvatarPart.hat: 'none',
  });

  /// Where a girl or woman starts. Everything can be changed afterwards.
  static const standardFemale = Avatar({
    AvatarPart.body: 'female',
    AvatarPart.skin: 'peach',
    AvatarPart.hair: 'wavy',
    AvatarPart.hairColour: 'brown',
    AvatarPart.eyes: 'round',
    AvatarPart.eyeColour: 'brown',
    AvatarPart.brows: 'soft',
    AvatarPart.mouth: 'smile',
    AvatarPart.beard: 'none',
    AvatarPart.top: 'hoodie',
    AvatarPart.topColour: 'purple',
    AvatarPart.bottom: 'jeans',
    AvatarPart.bottomColour: 'sky',
    AvatarPart.shoes: 'sneakers',
    AvatarPart.shoesColour: 'white',
    AvatarPart.glasses: 'none',
    AvatarPart.hat: 'none',
  });

  final Map<AvatarPart, String> _parts;

  String operator [](AvatarPart part) => _parts[part]!;

  Avatar wearing(AvatarPart part, String code) =>
      Avatar({..._parts, part: code});

  /// Turns into a man or a woman. What was chosen before stays; the hair and
  /// what was never changed become those of the new character.
  Avatar as(String body) {
    if (body == this[AvatarPart.body]) return this;
    final from = body == 'female' ? standard : standardFemale;
    final to = body == 'female' ? standardFemale : standard;
    return Avatar({
      for (final MapEntry(key: part, value: code) in _parts.entries)
        part:
            part == AvatarPart.body ||
                part == AvatarPart.hair ||
                part == AvatarPart.beard ||
                code == from[part]
            ? to[part]
            : code,
    });
  }

  Map<String, String> toJson() => {
    for (final MapEntry(:key, :value) in _parts.entries) key.name: value,
  };

  @override
  bool operator ==(Object other) =>
      other is Avatar && mapEquals(other._parts, _parts);

  @override
  int get hashCode => Object.hashAllUnordered([
    for (final MapEntry(:key, :value) in _parts.entries)
      Object.hash(key, value),
  ]);
}
