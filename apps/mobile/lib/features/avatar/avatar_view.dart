import 'dart:math';

import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_images.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_painter.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:material_ui/material_ui.dart';

/// What the character does while it stands there.
enum AvatarMood { calm, waving, cheering }

/// A living character: it breathes, blinks and looks around. A new [reaction]
/// makes it jump for joy once.
class AvatarView extends StatefulWidget {
  const AvatarView(
    this.avatar, {
    this.mood = AvatarMood.calm,
    this.look,
    this.reaction = 0,
    this.part = const Rect.fromLTWH(0, 0, 200, 400),
    super.key,
  });

  final Avatar avatar;
  final AvatarMood mood;

  /// Where to look, from -1 to 1. Null looks around by itself.
  final Offset? look;
  final int reaction;

  /// The piece of the character to show, in the space of [avatarSize].
  final Rect part;

  @override
  State<AvatarView> createState() => _AvatarViewState();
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

  AvatarPose _pose() {
    final time = _clock.value;
    double wave(int times, [double shift = 0]) =>
        sin((time * times + shift) * 2 * pi);
    // Up, two small hops, and down again.
    final joy = _joy.isAnimating ? sin(_joy.value * pi) : 0.0;
    final hop = _joy.isAnimating
        ? 16 * sin(_joy.value * 3 * pi).abs() * (1 - _joy.value * 0.5)
        : 0.0;
    (double, double) mix((double, double) a, (double, double) b, double t) =>
        (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);

    final rest = (0.16 + 0.03 * wave(2), 0.07 + 0.03 * wave(2, 0.1));
    final up = (2.45 + 0.12 * wave(8), 0.35 + 0.2 * wave(8, 0.1));
    final (left, right) = switch (widget.mood) {
      AvatarMood.calm => (rest, rest),
      AvatarMood.waving => (rest, (2.2, 0.62 + 0.34 * wave(10))),
      AvatarMood.cheering => (up, up),
    };
    const joyful = (2.5, 0.3);
    return (
      left: mix(left, joyful, joy),
      right: mix(right, joyful, joy),
      look:
          widget.look ??
          // Rests in the middle and glances to each side.
          Offset(pow(wave(1), 3).toDouble(), 0.35 * pow(wave(2, 0.3), 3)),
      tilt: 0.035 * wave(1, 0.15) + (widget.look?.dx ?? 0) * 0.05,
      breath: wave(3),
      hop: hop + (widget.mood == AvatarMood.cheering ? 5 * wave(8).abs() : 0),
      blink: (time * 3) % 1 > 0.965 ? 1 : 0,
      laugh: joy > 0.15 || widget.mood == AvatarMood.cheering,
    );
  }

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
            (widget.mood, widget.look),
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
  const AvatarPicture(this.avatar, {required this.part, super.key});

  /// The head with the shoulders.
  static const face = Rect.fromLTWH(32, -10, 136, 160);

  final Avatar avatar;
  final Rect part;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _StillPainter(avatar, part),
      ),
    ),
  );
}

class _StillPainter extends CustomPainter {
  const _StillPainter(this.avatar, this.part);

  final Avatar avatar;
  final Rect part;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = min(size.width / part.width, size.height / part.height);
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-part.center.dx, -part.center.dy);
    paintAvatar(canvas, avatar);
  }

  @override
  bool shouldRepaint(_StillPainter old) =>
      old.avatar != avatar || old.part != part;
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
