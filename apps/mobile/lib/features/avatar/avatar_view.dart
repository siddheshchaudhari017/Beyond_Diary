import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/core/design/components/mood.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_painter.dart';
import 'package:beyond_diary/features/avatar/avatar_pose.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the character does with its body.
enum AvatarAction {
  rest,
  wave,
  cheer,

  /// A raised fist: you can do it.
  motivate,
  clap,

  /// Hands on the hips.
  proud,

  /// A hand on the heart.
  comfort,
  think,

  /// Points at what stands at the right.
  point,
  read,
  hug,
  speak,
}

/// A living character: it breathes, blinks and looks around. A new [reaction]
/// makes it jump for joy once. Its face shows [feeling].
class AvatarView extends StatefulWidget {
  const AvatarView(
    this.avatar, {
    this.action = AvatarAction.rest,
    this.feeling,
    this.seated = false,
    this.talking = false,
    this.look,
    this.reaction = 0,
    this.part = const Rect.fromLTWH(0, 0, 200, 400),
    super.key,
  });

  final Avatar avatar;
  final AvatarAction action;
  final Feeling? feeling;
  final bool seated;

  /// Moves the mouth while the phone reads aloud.
  final bool talking;

  /// Where to look, from -1 to 1. Null looks around by itself.
  final Offset? look;
  final int reaction;

  /// The piece of the character to show, in the space of [avatarSize].
  final Rect part;

  @override
  State<AvatarView> createState() => _AvatarViewState();
}

/// How the body stands at [time], which runs from 0 to 1 in eight seconds.
///
/// [joy] runs from 0 to 1 once, after a tap.
AvatarPose poseOf(
  AvatarAction action,
  double time, {
  Feeling? feeling,
  Offset? look,
  double joy = 0,
  bool seated = false,
  bool talking = false,
}) {
  double wave(int times, [double shift = 0]) =>
      sin((time * times + shift) * 2 * pi);
  // Up, two small hops, and down again.
  final up = sin(joy * pi);
  (double, double) mix((double, double) a, (double, double) b, double t) =>
      (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);

  final rest = (0.16 + 0.03 * wave(2), 0.07 + 0.03 * wave(2, 0.1));
  final high = (2.45 + 0.12 * wave(8), 0.35 + 0.2 * wave(8, 0.1));
  final beat = wave(8);
  final sway = 1.5 * wave(3);
  (double, double) left = rest;
  (double, double) right = rest;
  (Offset, Offset)? leftTo;
  (Offset, Offset)? rightTo;
  var leftHand = AvatarHand.fist;
  var rightHand = AvatarHand.fist;
  var prop = AvatarProp.none;
  switch (action) {
    case AvatarAction.rest:
      break;
    case AvatarAction.wave:
      right = (2.2, 0.62 + 0.34 * wave(10));
      rightHand = AvatarHand.open;
    case AvatarAction.cheer:
      left = high;
      right = high;
      leftHand = AvatarHand.open;
      rightHand = AvatarHand.open;
    case AvatarAction.motivate:
      final pump = 7 * beat;
      rightTo = (Offset(67, 160 + pump * 0.5), Offset(68, 104 + pump));
      leftTo = (const Offset(66, 184), const Offset(36, 212));
    case AvatarAction.clap:
      final apart = 4 + 13 * beat.abs();
      leftTo = (Offset(50 + apart * 0.3, 188), Offset(apart, 168));
      rightTo = (Offset(50 + apart * 0.3, 188), Offset(apart, 168));
      leftHand = AvatarHand.open;
      rightHand = AvatarHand.open;
    case AvatarAction.proud:
      leftTo = (Offset(67 + sway, 182), const Offset(36, 211));
      rightTo = (Offset(67 + sway, 182), const Offset(36, 211));
    case AvatarAction.comfort:
      rightTo = (const Offset(54, 190), Offset(8, 170 + sway));
      rightHand = AvatarHand.open;
    case AvatarAction.think:
      rightTo = (Offset(44, 184 + sway), Offset(13, 128 + sway * 0.5));
      leftTo = (const Offset(50, 190), const Offset(-16, 192));
    case AvatarAction.point:
      right = (1.45 + 0.05 * wave(6), 0.25 + 0.06 * wave(6, 0.1));
      rightHand = AvatarHand.point;
    case AvatarAction.read || AvatarAction.hug:
      prop = action == AvatarAction.read ? AvatarProp.book : AvatarProp.letter;
      final side = action == AvatarAction.read ? 40.0 : 35.0;
      leftTo = (Offset(52, 190 + sway), Offset(side, 194));
      rightTo = (Offset(52, 190 + sway), Offset(side, 194));
    case AvatarAction.speak:
      prop = AvatarProp.microphone;
      rightTo = (const Offset(56, 188), Offset(25, 148 + sway * 0.5));
      // The free hand underlines the words.
      leftTo = talking
          ? (
              Offset(58, 184 + 4 * wave(6)),
              Offset(62 + 6 * wave(4), 158 + 9 * wave(6, 0.2)),
            )
          : null;
      leftHand = talking ? AvatarHand.open : AvatarHand.fist;
  }
  final low = feeling == Feeling.sad || feeling == Feeling.tired;
  const joyful = (2.5, 0.3);
  final hop = switch (action) {
    AvatarAction.cheer => 5 * beat.abs(),
    AvatarAction.motivate => 2 * beat.abs(),
    _ => feeling == Feeling.excited ? 5 * wave(12).abs() : 0.0,
  };
  return AvatarPose(
    left: mix(left, joyful, up),
    right: mix(right, joyful, up),
    leftTo: leftTo,
    rightTo: rightTo,
    hold: 1 - up,
    leftHand: joy > 0 ? AvatarHand.open : leftHand,
    rightHand: joy > 0 ? AvatarHand.open : rightHand,
    look:
        look ??
        switch (action) {
          AvatarAction.read => Offset(0.5 * wave(2), 0.9),
          AvatarAction.point => const Offset(0.8, 0),
          // Rests in the middle and glances to each side.
          _ => Offset(pow(wave(1), 3).toDouble(), 0.35 * pow(wave(2, 0.3), 3)),
        },
    tilt:
        0.035 * wave(1, 0.15) +
        (look?.dx ?? 0) * 0.05 +
        (low ? 0.07 : 0) +
        (action == AvatarAction.think ? -0.05 : 0),
    breath: wave(3) + (low ? 2 : 0),
    hop: hop + 16 * sin(joy * 3 * pi).abs() * (1 - joy * 0.5),
    blink: (time * 3) % 1 > 0.965 ? 1 : 0,
    laugh: up > 0.15 || (action == AvatarAction.cheer && feeling == null),
    feeling: feeling,
    talk: talking ? 0.15 + 0.85 * (wave(28) * wave(11, 0.2)).abs() : 0,
    cheer: action == AvatarAction.motivate ? 0.6 + 0.4 * beat.abs() : 0,
    prop: prop,
    seated: seated,
    time: time,
  );
}

class _AvatarViewState extends State<AvatarView> with TickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  late final _joy = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.alive(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void didUpdateWidget(AvatarView old) {
    super.didUpdateWidget(old);
    if (old.reaction != widget.reaction &&
        !MediaQuery.disableAnimationsOf(context)) {
      _joy.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _joy.dispose();
    super.dispose();
  }

  AvatarPose _pose() => poseOf(
    widget.action,
    _clock.value,
    feeling: widget.feeling,
    look: widget.look,
    joy: _joy.isAnimating ? _joy.value : 0,
    seated: widget.seated,
    talking: widget.talking,
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: AspectRatio(
        aspectRatio: widget.part.width / widget.part.height,
        child: CustomPaint(
          painter: _AvatarPainter(
            widget.avatar,
            widget.part,
            _pose,
            Listenable.merge([_clock, _joy]),
            (
              widget.action,
              widget.feeling,
              widget.look,
              widget.seated,
              widget.talking,
            ),
          ),
        ),
      ),
    ),
  );
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(
    this.avatar,
    this.part,
    this.pose,
    Listenable clock,
    this.state,
  ) : super(repaint: clock);

  final Avatar avatar;
  final Rect part;
  final AvatarPose Function() pose;
  final Object state;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / part.width)
      ..translate(-part.left, -part.top)
      // Hands and hats may reach out of the picture, but not the legs.
      ..clipRect(
        Rect.fromLTRB(-200, -200, 400, part.bottom < 400 ? part.bottom : 420),
      );
    paintAvatar(canvas, avatar, pose());
  }

  @override
  bool shouldRepaint(_AvatarPainter old) =>
      old.avatar != avatar || old.part != part || old.state != state;
}

/// A piece of a character that does not move, for small pictures.
class AvatarPicture extends StatelessWidget {
  const AvatarPicture(
    this.avatar, {
    required this.part,
    this.pose = const AvatarPose(),
    super.key,
  });

  /// The head with the shoulders.
  static const face = Rect.fromLTWH(32, -10, 136, 160);

  /// Only the head, for the smallest pictures.
  static const head = Rect.fromLTWH(38, 4, 124, 124);

  final Avatar avatar;
  final Rect part;
  final AvatarPose pose;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _StillPainter(avatar, part, pose),
      ),
    ),
  );
}

class _StillPainter extends CustomPainter {
  const _StillPainter(this.avatar, this.part, this.pose);

  final Avatar avatar;
  final Rect part;
  final AvatarPose pose;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width / part.width, size.height / part.height);
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-part.center.dx, -part.center.dy);
    paintAvatar(canvas, avatar, pose);
  }

  @override
  bool shouldRepaint(_StillPainter old) =>
      old.avatar != avatar || old.part != part || old.pose != pose;
}

/// The round picture of a person: their photo, or else their character.
class ProfilePicture extends StatelessWidget {
  const ProfilePicture(this.profile, {this.size = 48, super.key});

  final Profile profile;
  final double size;

  @override
  Widget build(BuildContext context) => AppAvatar(
    name: profile.name,
    image: profile.photo,
    size: size,
    drawing: ColoredBox(
      color: context.colors.levelSurface,
      child: AvatarPicture(
        profile.avatar ?? Avatar.standard,
        part: AvatarPicture.face,
      ),
    ),
  );
}

/// The character of the person who is signed in. Every page takes it from
/// here, so a change shows everywhere at once.
final userAvatarProvider = Provider.autoDispose<Avatar>(
  (ref) =>
      ref.watch(profileProvider.select((profile) => profile.value?.avatar)) ??
      Avatar.standard,
);

/// From the top of the hair down to the waist, with room for a tall hat.
Rect waistUp(Avatar avatar) =>
    switch ((avatar[AvatarPart.hat], avatar[AvatarPart.hair])) {
      ('party' || 'crown' || 'beanie', _) => const Rect.fromLTRB(
        -12,
        -40,
        212,
        228,
      ),
      (_, 'bun' || 'space_buns' || 'mohawk' || 'spiky' || 'afro') =>
        const Rect.fromLTRB(-8, -16, 208, 228),
      _ => const Rect.fromLTRB(-4, 2, 204, 228),
    };

/// The whole character when it sits on the ground.
Rect seatedPart(Avatar avatar) =>
    Rect.fromLTRB(24, waistUp(avatar).top, 176, 278);

/// Sitting with a book, as on the cover.
final readingPose = poseOf(AvatarAction.read, 0.03, seated: true);

/// What someone does who feels like this.
AvatarAction actionOf(Feeling? feeling) => switch (feeling) {
  Feeling.happy => AvatarAction.wave,
  Feeling.excited => AvatarAction.cheer,
  Feeling.grateful => AvatarAction.comfort,
  Feeling.reflective || Feeling.stressed => AvatarAction.think,
  Feeling.angry => AvatarAction.proud,
  Feeling.calm || Feeling.tired || Feeling.sad => AvatarAction.rest,
  null => AvatarAction.wave,
};

/// The signed-in person's living character, from the waist up or [seated].
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    this.action = AvatarAction.rest,
    this.feeling,
    this.height,
    this.seated = false,
    this.talking = false,
    this.still = false,
    this.standsOnEdge = false,
    super.key,
  });

  final AvatarAction action;
  final Feeling? feeling;
  final double? height;

  /// True where the lower edge of a picture cuts the character, so that the
  /// waist needs no line of its own.
  final bool standsOnEdge;

  /// A picture that does not move, for pages with many of them.
  final bool still;
  final bool seated;
  final bool talking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatar = ref.watch(userAvatarProvider);
    final part = seated ? seatedPart(avatar) : waistUp(avatar);
    final drawing = still
        ? AvatarPicture(
            avatar,
            part: part,
            pose: poseOf(action, 0.03, feeling: feeling, seated: seated),
          )
        : AvatarView(
            avatar,
            action: action,
            feeling: feeling,
            seated: seated,
            talking: talking,
            part: part,
          );
    return SizedBox(
      height: height,
      child: Center(
        child: seated || standsOnEdge ? drawing : RoundWaist(child: drawing),
      ),
    );
  }
}

/// Ends a character that is shown down to the waist in a clean, round line.
class RoundWaist extends StatelessWidget {
  const RoundWaist({required this.child, this.slope = 0, super.key});

  final Widget child;

  /// How much higher the line ends on the far side, as a part of the height.
  final double slope;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: _WaistClipper(slope), child: child);
}

class _WaistClipper extends CustomClipper<Path> {
  const _WaistClipper(this.slope);

  final double slope;

  @override
  Path getClip(Size size) {
    final low = size.height;
    return Path()
      // Hands, hearts and hats may reach out at the other sides.
      ..moveTo(-size.width, -low)
      ..lineTo(size.width * 2, -low)
      ..lineTo(size.width * 2, low * (0.9 - slope))
      ..lineTo(size.width, low * (0.9 - slope))
      ..quadraticBezierTo(size.width * 0.72, low, size.width * 0.5, low)
      ..quadraticBezierTo(size.width * 0.28, low, 0, low * 0.9)
      ..lineTo(-size.width, low * 0.9)
      ..close();
  }

  @override
  bool shouldReclip(_WaistClipper old) => old.slope != slope;
}

/// The signed-in person's head with the face of a mood, in the colour of that
/// mood. The name of the mood is read aloud.
class MoodFace extends ConsumerWidget {
  const MoodFace(this.mood, {this.size = 40, super.key}) : feeling = null;

  /// Shows one exact feeling instead of the whole mood.
  MoodFace.of(Feeling this.feeling, {this.size = 40, super.key})
    : mood = feeling.mood;

  final Mood mood;
  final Feeling? feeling;
  final double size;

  /// The feeling that stands for a whole mood.
  static Feeling feelingOf(Mood mood) => switch (mood) {
    Mood.great => Feeling.happy,
    Mood.good => Feeling.grateful,
    Mood.okay => Feeling.reflective,
    Mood.notGood => Feeling.sad,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colour = mood.color(context.colors);
    final shown = feeling ?? feelingOf(mood);
    return Semantics(
      label:
          feeling?.label(AppLocalizations.of(context)) ??
          mood.label(AppLocalizations.of(context)),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(context.colors.surface, colour, 0.22),
          border: Border.all(color: colour, width: size < 32 ? 1.6 : 2.4),
        ),
        child: ClipOval(
          child: AvatarPicture(
            ref.watch(userAvatarProvider),
            part: AvatarPicture.head,
            // A moment at which every sign can be seen.
            pose: AvatarPose(feeling: shown, time: 0.06),
          ),
        ),
      ),
    );
  }
}
