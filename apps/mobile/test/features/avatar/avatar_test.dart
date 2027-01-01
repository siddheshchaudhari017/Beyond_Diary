import 'dart:typed_data';
import 'dart:ui';

import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_painter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';

void main() {
  final parts = avatarCatalogue()['parts']! as Map<String, Object?>;
  List<String> codes(AvatarPart part) => [
    for (final item in parts[part.name]! as List<Map<String, Object?>>)
      item['code']! as String,
  ];

  test('the app knows every part of the server and starts with its codes', () {
    expect(parts.keys, [for (final part in AvatarPart.values) part.name]);
    for (final avatar in [Avatar.standard, Avatar.standardFemale]) {
      for (final part in AvatarPart.values) {
        expect(codes(part), contains(avatar[part]), reason: part.name);
      }
    }
  });

  testWidgets('every code of the server has its own drawing', (tester) async {
    Future<Uint8List> draw(Avatar avatar) async {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..translate(10, 45);
      paintAvatar(canvas, avatar);
      final image = await recorder.endRecording().toImage(220, 450);
      final data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    }

    await tester.runAsync(() async {
      for (final part in AvatarPart.values) {
        final seen = <int, String>{};
        for (final code in codes(part)) {
          final hash = Object.hashAll(
            await draw(Avatar.standard.wearing(part, code)),
          );
          expect(seen[hash], isNull, reason: '${part.name}: $code');
          seen[hash] = code;
        }
      }
    });
  });

  test('unreadable data does not break the app', () {
    expect(Avatar.fromJson(null), isNull);
    expect(Avatar.fromJson({'hair': 3}), Avatar.standard);
    final avatar = Avatar.standardFemale;
    expect(Avatar.fromJson(avatar.toJson()), avatar);
  });

  test('turning into a man or a woman is seen, and choices stay', () {
    final woman = Avatar.standardFemale
        .wearing(AvatarPart.hairColour, 'black')
        .wearing(AvatarPart.glasses, 'round');
    final man = woman.as('male');
    expect(man[AvatarPart.body], 'male');
    expect(man[AvatarPart.hair], Avatar.standard[AvatarPart.hair]);
    expect(man[AvatarPart.top], Avatar.standard[AvatarPart.top]);
    expect(man[AvatarPart.hairColour], 'black');
    expect(man[AvatarPart.glasses], 'round');
    expect(man.as('male'), man);
    expect(Avatar.standard.as('female'), Avatar.standardFemale);
    final bearded = man.wearing(AvatarPart.beard, 'full');
    expect(bearded.as('female')[AvatarPart.beard], 'none');
  });
}
