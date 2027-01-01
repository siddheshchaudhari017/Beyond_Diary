import 'dart:ui';

import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:flutter/foundation.dart';

enum AvatarHand { fist, open, point }

/// What the character holds in front of it.
enum AvatarProp { none, book, letter, microphone }

enum AvatarEyes { own, wide, half, smiling, resting }

enum AvatarMouth { own, laugh, smile, soft, flat, wavy, frown, teeth, yawn }

/// What floats beside the head to make a feeling clear.
enum AvatarSign { none, sparks, heart, thought, sleep, tear, sweat, steam }

typedef AvatarFace = ({
  AvatarEyes eyes,
  AvatarMouth mouth,

  /// How far the inner ends of the eyebrows rise. Negative looks angry.
  double worry,
  double browLift,

  /// Where the eyes drift to, from -1 to 1.
  Offset look,
  AvatarSign sign,
});

/// The face of one feeling. Without a feeling the character keeps the eyes and
/// the mouth that were chosen for it.
AvatarFace faceOf(Feeling? feeling) => switch (feeling) {
  Feeling.happy => (
    eyes: AvatarEyes.own,
    mouth: AvatarMouth.laugh,
    worry: 0,
    browLift: 2,
    look: Offset.zero,
    sign: AvatarSign.sparks,
  ),
  Feeling.excited => (
    eyes: AvatarEyes.wide,
    mouth: AvatarMouth.laugh,
    worry: 0,
    browLift: 5,
    look: Offset.zero,
    sign: AvatarSign.sparks,
  ),
  Feeling.grateful => (
    eyes: AvatarEyes.smiling,
    mouth: AvatarMouth.smile,
    worry: 1,
    browLift: 2,
    look: Offset.zero,
    sign: AvatarSign.heart,
  ),
  Feeling.calm => (
    eyes: AvatarEyes.resting,
    mouth: AvatarMouth.soft,
    worry: 0,
    browLift: 0,
    look: Offset.zero,
    sign: AvatarSign.none,
  ),
  Feeling.reflective => (
    eyes: AvatarEyes.own,
    mouth: AvatarMouth.flat,
    worry: 2,
    browLift: 2,
    look: const Offset(0.6, -0.9),
    sign: AvatarSign.thought,
  ),
  Feeling.tired => (
    eyes: AvatarEyes.half,
    mouth: AvatarMouth.yawn,
    worry: 2,
    browLift: -1,
    look: const Offset(0, 0.4),
    sign: AvatarSign.sleep,
  ),
  Feeling.sad => (
    eyes: AvatarEyes.own,
    mouth: AvatarMouth.frown,
    worry: 5,
    browLift: 0,
    look: const Offset(0, 0.9),
    sign: AvatarSign.tear,
  ),
  Feeling.stressed => (
    eyes: AvatarEyes.wide,
    mouth: AvatarMouth.wavy,
    worry: 4,
    browLift: 1,
    look: const Offset(0.3, 0),
    sign: AvatarSign.sweat,
  ),
  Feeling.angry => (
    eyes: AvatarEyes.own,
    mouth: AvatarMouth.teeth,
    worry: -5,
    browLift: -4,
    look: Offset.zero,
    sign: AvatarSign.steam,
  ),
  null => (
    eyes: AvatarEyes.own,
    mouth: AvatarMouth.own,
    worry: 0,
    browLift: 0,
    look: Offset.zero,
    sign: AvatarSign.none,
  ),
};

/// Where the limbs, the eyes and the face are at one moment.
@immutable
class AvatarPose {
  const AvatarPose({
    this.left = (0.16, 0.06),
    this.right = (0.16, 0.06),
    this.leftTo,
    this.rightTo,
    this.hold = 1,
    this.leftHand = AvatarHand.fist,
    this.rightHand = AvatarHand.fist,
    this.look = Offset.zero,
    this.tilt = 0,
    this.breath = 0,
    this.hop = 0,
    this.blink = 0,
    this.laugh = false,
    this.feeling,
    this.talk = 0,
    this.cheer = 0,
    this.prop = AvatarProp.none,
    this.seated = false,
    this.time = 0,
  });

  /// Shoulder and elbow of each arm. Zero hangs down, pi points up.
  final (double, double) left;
  final (double, double) right;

  /// Where the elbow and the hand are instead, for arms that bend towards the
  /// reader. Measured from the middle of the body, outwards and down.
  final (Offset, Offset)? leftTo;
  final (Offset, Offset)? rightTo;

  /// How much [leftTo] and [rightTo] count, from 0 to 1.
  final double hold;
  final AvatarHand leftHand;
  final AvatarHand rightHand;

  /// From -1 to 1 in both directions.
  final Offset look;
  final double tilt;

  /// Breathing, from -1 to 1.
  final double breath;
  final double hop;

  /// 0 is open, 1 is closed.
  final double blink;
  final bool laugh;
  final Feeling? feeling;

  /// How far the mouth is open while it speaks.
  final double talk;

  /// Lines of energy around the right hand, from 0 to 1.
  final double cheer;
  final AvatarProp prop;

  /// Sits on the ground with crossed legs.
  final bool seated;

  /// Runs from 0 to 1 and starts again. Moves the sign of the feeling.
  final double time;
}
