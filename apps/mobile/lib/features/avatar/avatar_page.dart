import 'dart:async';
import 'dart:math';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_confirm.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/async_view.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/avatar/avatar.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/avatar/setup_pages.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:beyond_diary/features/profile/profile_view.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

typedef AvatarItem = ({String code, bool premium});

/// What the server lets a character wear, and what needs Premium.
final avatarCatalogueProvider =
    FutureProvider.autoDispose<Map<AvatarPart, List<AvatarItem>>>((ref) async {
      final json = await ref
          .watch(apiClientProvider)
          .get('me/avatar-catalogue');
      final parts = json['parts'] as Map<String, dynamic>;
      return {
        for (final part in AvatarPart.values)
          part: [
            for (final item
                in (parts[part.name] as List? ?? const [])
                    .cast<Map<String, dynamic>>())
              (code: item['code'] as String, premium: item['premium'] as bool),
          ],
      };
    });

/// Making the character: first who, then everything about them.
class AvatarPage extends StatelessWidget {
  const AvatarPage({this.setup = false, super.key});

  /// Part of the first-time setup, where it can be skipped.
  final bool setup;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ProfileView(
      builder: (_, profile) => _Studio(profile: profile, setup: setup),
    ),
  );
}

class _Studio extends ConsumerStatefulWidget {
  const _Studio({required this.profile, required this.setup});

  final Profile profile;
  final bool setup;

  @override
  ConsumerState<_Studio> createState() => _StudioState();
}

class _StudioState extends ConsumerState<_Studio> {
  final _past = <Avatar>[];
  final _future = <Avatar>[];

  /// Null until Male or Female was chosen.
  late Avatar? _avatar = widget.profile.avatar;
  int _reaction = 0;
  Offset? _look;
  bool _fashion = false;
  AvatarPart _part = AvatarPart.hair;
  final _tiles = ScrollController();

  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void dispose() {
    _tiles.dispose();
    super.dispose();
  }

  void _change(Avatar next) {
    if (next == _avatar) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      if (_avatar case final now?) _past.add(now);
      _future.clear();
      _avatar = next;
      _reaction++;
    });
  }

  void _step(List<Avatar> from, List<Avatar> to) => setState(() {
    to.add(_avatar!);
    _avatar = from.removeLast();
  });

  void _wear(AvatarPart part, String code) {
    var next = part == AvatarPart.body
        ? _avatar!.as(code)
        : _avatar!.wearing(part, code);
    // Nothing of the trousers would be seen below a dress.
    if ((part == AvatarPart.bottom || part == AvatarPart.bottomColour) &&
        const {'dress', 'gown'}.contains(next[AvatarPart.top])) {
      next = next.wearing(AvatarPart.top, 'tee');
    }
    _change(next);
  }

  void _surprise(Map<AvatarPart, List<AvatarItem>> all) {
    final random = Random();
    var next = _avatar!;
    for (final MapEntry(key: part, value: items) in all.entries) {
      if (part == AvatarPart.body || part == AvatarPart.skin) continue;
      final open = [
        for (final item in items)
          if (!item.premium || widget.profile.premium) item.code,
      ];
      if (open.isEmpty) continue;
      next = next.wearing(part, open[random.nextInt(open.length)]);
    }
    if (next[AvatarPart.body] == 'female') {
      next = next.wearing(AvatarPart.beard, 'none');
    }
    _change(next);
  }

  void _follow(Offset at, Size stage) => setState(
    () => _look = Offset(
      ((at.dx - stage.width / 2) / (stage.width / 2)).clamp(-1, 1),
      ((at.dy - stage.height * 0.4) / (stage.height / 2)).clamp(-1, 1),
    ),
  );

  /// Premium things that are only being tried on.
  List<AvatarPart> _tried(Map<AvatarPart, List<AvatarItem>> all) =>
      widget.profile.premium
      ? const []
      : [
          for (final MapEntry(key: part, value: items) in all.entries)
            if (_avatar?[part] != widget.profile.avatar?[part] &&
                items.any(
                  (item) => item.premium && item.code == _avatar![part],
                ))
              part,
        ];

  Future<void> _save() async {
    final tried = _tried(ref.read(avatarCatalogueProvider).value ?? const {});
    // Not awaited: the button is not busy while the user decides.
    if (tried.isNotEmpty) return unawaited(_offer(tried));
    try {
      await ref.read(apiClientProvider).patch('me', {
        'avatar': _avatar!.toJson(),
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.code == ApiException.premiumRequired) {
        return unawaited(_offer(tried));
      }
      showAppMessage(context, errorText(l10n, error));
      return;
    }
    if (!mounted) return;
    ref.invalidate(profileProvider);
    if (widget.setup) {
      context.go(AppRoutes.setupPreferences);
    } else {
      showAppMessage(context, l10n.avatarSaved);
      leave(context, AppRoutes.profile);
    }
  }

  Future<void> _offer(List<AvatarPart> tried) async {
    final buy = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.surface,
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheet),
      builder: (context) => _PremiumOffer(
        avatar: _avatar!,
        items: [for (final part in tried) itemName(_avatar![part])],
      ),
    );
    if (buy == null || !mounted) return;
    if (buy) {
      unawaited(context.push(AppRoutes.premium));
      return;
    }
    var next = _avatar!;
    final before =
        widget.profile.avatar ??
        (next[AvatarPart.body] == 'female'
            ? Avatar.standardFemale
            : Avatar.standard);
    for (final part in tried) {
      next = next.wearing(part, before[part]);
    }
    _change(next);
  }

  Future<void> _close() async {
    if (widget.setup) {
      context.go(AppRoutes.setupPreferences);
      return;
    }
    if (_past.isNotEmpty &&
        _avatar != widget.profile.avatar &&
        !await confirm(
          context,
          title: l10n.avatarLeaveTitle,
          body: l10n.avatarLeaveBody,
          action: l10n.avatarLeaveAction,
        )) {
      return;
    }
    if (mounted) leave(context, AppRoutes.profile);
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _avatar;
    if (avatar == null) {
      return _WhoIsIt(
        setup: widget.setup,
        onClose: _close,
        onChosen: (first) => setState(() {
          _avatar = first;
          _reaction++;
        }),
      );
    }
    final catalogue = ref.watch(avatarCatalogueProvider);
    final all = catalogue.value ?? const {};
    final stage = _Stage(
      avatar: avatar,
      reaction: _reaction,
      look: _look,
      onLook: _follow,
      onPoke: () => setState(() => _reaction++),
      top: Row(
        children: [
          _Pill(
            label: widget.setup ? l10n.actionSkip : l10n.avatarClose,
            icon: widget.setup ? null : AppIcons.close,
            onTap: _close,
          ),
          const SizedBox(width: AppSpacing.md),
          if (widget.setup) const SetupSteps(1),
          const Spacer(),
          _SaveButton(onSave: _save),
        ],
      ),
      bottom: Row(
        children: [
          _Pill(
            label: l10n.avatarUndo,
            icon: AppIcons.undo,
            onTap: _past.isEmpty ? null : () => _step(_past, _future),
          ),
          const SizedBox(width: AppSpacing.sm),
          _Pill(
            label: l10n.avatarRedo,
            icon: AppIcons.redo,
            onTap: _future.isEmpty ? null : () => _step(_future, _past),
          ),
          const Spacer(),
          _Pill(
            label: l10n.avatarSurprise,
            icon: AppIcons.surprise,
            onTap: all.isEmpty ? null : () => _surprise(all),
          ),
        ],
      ),
      note: _tried(all).isEmpty ? null : l10n.avatarTrying,
    );
    final sheet = AsyncView(
      value: catalogue,
      errorTitle: l10n.avatarLoadError,
      onRetry: () => ref.refresh(avatarCatalogueProvider.future),
      builder: (_, all) => _Wardrobe(
        avatar: avatar,
        all: all,
        fashion: _fashion,
        part: _part,
        scroll: _tiles,
        onTab: (fashion) => setState(() {
          _fashion = fashion;
          _part = fashion ? AvatarPart.top : AvatarPart.hair;
        }),
        onPart: (part) {
          setState(() => _part = part);
          if (_tiles.hasClients) _tiles.jumpTo(0);
        },
        onWear: _wear,
      ),
    );
    return LayoutBuilder(
      builder: (context, space) {
        if (space.maxWidth >= 840) {
          return Row(
            children: [
              Expanded(child: stage),
              SizedBox(
                width: min(520, space.maxWidth * 0.5),
                child: SafeArea(left: false, child: sheet),
              ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(flex: 9, child: stage),
            Expanded(
              flex: 11,
              child: DecoratedBox(
                decoration: BoxDecoration(color: context.colors.surface),
                child: SafeArea(top: false, child: sheet),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The first question: two characters that wave at the user.
class _WhoIsIt extends StatelessWidget {
  const _WhoIsIt({
    required this.setup,
    required this.onClose,
    required this.onChosen,
  });

  final bool setup;
  final VoidCallback onClose;
  final ValueChanged<Avatar> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget person(Avatar avatar, String label) => Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: () => onChosen(avatar),
        child: Material(
          color: context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.large,
            side: BorderSide(color: context.colors.controlBorder, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChosen(avatar),
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.lg,
                      bottom: AppSpacing.sm,
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AvatarView(avatar, action: AvatarAction.wave),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    0,
                    AppSpacing.xs,
                    AppSpacing.lg,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: context.text.titleLarge),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return CustomPaint(
      size: Size.infinite,
      painter: _Backdrop(Theme.of(context).brightness, floor: false),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, space) => SingleChildScrollView(
            child: Container(
              alignment: Alignment.topCenter,
              constraints: BoxConstraints(minHeight: space.maxHeight),
              padding: const EdgeInsets.all(AppSpacing.page),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _Pill(
                          label: setup ? l10n.actionSkip : l10n.avatarClose,
                          icon: setup ? null : AppIcons.close,
                          onTap: onClose,
                        ),
                        const Spacer(),
                        if (setup) const SetupSteps(1),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.avatarTitle,
                        textAlign: TextAlign.center,
                        style: context.text.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.avatarBody,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      // As tall as the characters are in the width there is.
                      height: min(
                        (space.maxHeight * 0.64).clamp(260, 600),
                        min(space.maxWidth, AppSizes.maxContentWidth) + 40,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          person(Avatar.standard, l10n.avatarMale),
                          const SizedBox(width: AppSpacing.lg),
                          person(Avatar.standardFemale, l10n.avatarFemale),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.avatar,
    required this.reaction,
    required this.look,
    required this.onLook,
    required this.onPoke,
    required this.top,
    required this.bottom,
    required this.note,
  });

  final Avatar avatar;
  final int reaction;
  final Offset? look;
  final void Function(Offset at, Size stage) onLook;
  final VoidCallback onPoke;
  final Widget top;
  final Widget bottom;
  final String? note;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) => Listener(
      onPointerHover: (event) => onLook(event.localPosition, space.biggest),
      onPointerMove: (event) => onLook(event.localPosition, space.biggest),
      onPointerDown: (event) => onLook(event.localPosition, space.biggest),
      child: CustomPaint(
        painter: _Backdrop(Theme.of(context).brightness),
        child: SafeArea(
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                // Leaves room above the head for a tall hat.
                padding: const EdgeInsets.fromLTRB(0, 44, 0, 22),
                child: Center(
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    onTap: onPoke,
                    child: AvatarView(avatar, look: look, reaction: reaction),
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.sm,
                child: top,
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
                child: bottom,
              ),
              if (note case final note?)
                Positioned(
                  top: 64,
                  right: AppSpacing.md,
                  child: Semantics(
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: AppRadii.pill,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              AppIcons.premium,
                              size: AppSizes.iconSmall,
                              color: AppColors.onGold,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              note,
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.3),
                              style: context.text.titleSmall?.copyWith(
                                color: AppColors.onGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Light from above and a round floor to stand on.
class _Backdrop extends CustomPainter {
  const _Backdrop(this.brightness, {this.floor = true});

  final Brightness brightness;
  final bool floor;

  @override
  void paint(Canvas canvas, Size size) {
    final night = brightness == Brightness.dark;
    final top = night ? AvatarColors.stageNightTop : AvatarColors.stageTop;
    final low = night ? AvatarColors.stageNightLow : AvatarColors.stageLow;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, low],
        ).createShader(Offset.zero & size),
    );
    if (!floor) return;
    final centre = Offset(size.width / 2, size.height * 0.45);
    for (final (index, radius) in const [0.62, 0.48, 0.34].indexed) {
      canvas.drawCircle(
        centre,
        size.height * radius,
        Paint()
          ..color = AvatarColors.light.withValues(
            alpha: (night ? 0.03 : 0.22) + index * 0.02,
          ),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 26),
        width: size.height * 0.62,
        height: 34,
      ),
      Paint()
        ..color = night
            ? AvatarColors.stageNightFloor
            : AvatarColors.stageFloor,
    );
  }

  @override
  bool shouldRepaint(_Backdrop old) =>
      old.brightness != brightness || old.floor != floor;
}

/// A round button that stays readable on the stage.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: icon == null ? '' : label,
        excludeFromSemantics: true,
        child: Material(
          color: c.surface.withValues(alpha: onTap == null ? 0.5 : 0.95),
          shape: StadiumBorder(side: BorderSide(color: c.border)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.touchTarget,
                minHeight: AppSizes.touchTarget,
              ),
              child: icon != null
                  ? Icon(
                      icon,
                      color: onTap == null
                          ? c.textSecondary.withValues(alpha: 0.5)
                          : c.textPrimary,
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          label,
                          textScaler: MediaQuery.textScalerOf(context)
                              .clamp(maxScaleFactor: 1.3),
                          style: context.text.titleSmall,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onSave});

  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 104,
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: AppButton(
        label: AppLocalizations.of(context).actionSave,
        onPressed: onSave,
      ),
    ),
  );
}

/// `side_part` is read aloud as "side part".
String itemName(String code) => code.replaceAll('_', ' ');

/// The tabs, the kinds of things and the things themselves.
class _Wardrobe extends StatelessWidget {
  const _Wardrobe({
    required this.avatar,
    required this.all,
    required this.fashion,
    required this.part,
    required this.scroll,
    required this.onTab,
    required this.onPart,
    required this.onWear,
  });

  final Avatar avatar;
  final Map<AvatarPart, List<AvatarItem>> all;
  final bool fashion;
  final AvatarPart part;
  final ScrollController scroll;
  final ValueChanged<bool> onTab;
  final ValueChanged<AvatarPart> onPart;
  final void Function(AvatarPart part, String code) onWear;

  static const _looks = [
    AvatarPart.body,
    AvatarPart.skin,
    AvatarPart.hair,
    AvatarPart.eyes,
    AvatarPart.brows,
    AvatarPart.mouth,
    AvatarPart.beard,
  ];
  static const _clothes = [
    AvatarPart.top,
    AvatarPart.bottom,
    AvatarPart.shoes,
    AvatarPart.glasses,
    AvatarPart.hat,
  ];

  static const _colourOf = {
    AvatarPart.hair: AvatarPart.hairColour,
    AvatarPart.eyes: AvatarPart.eyeColour,
    AvatarPart.top: AvatarPart.topColour,
    AvatarPart.bottom: AvatarPart.bottomColour,
    AvatarPart.shoes: AvatarPart.shoesColour,
  };

  /// The piece of the character that shows a part best.
  static Rect _crop(AvatarPart part) => switch (part) {
    AvatarPart.hair => const Rect.fromLTWH(14, -8, 172, 172),
    AvatarPart.eyes => const Rect.fromLTWH(58, 50, 84, 62),
    AvatarPart.brows => const Rect.fromLTWH(58, 42, 84, 62),
    AvatarPart.mouth => const Rect.fromLTWH(64, 78, 72, 54),
    AvatarPart.beard => const Rect.fromLTWH(48, 52, 104, 82),
    AvatarPart.top => const Rect.fromLTWH(26, 112, 148, 138),
    AvatarPart.bottom => const Rect.fromLTWH(28, 216, 144, 190),
    AvatarPart.shoes => const Rect.fromLTWH(46, 330, 108, 76),
    AvatarPart.glasses => const Rect.fromLTWH(42, 38, 116, 92),
    AvatarPart.hat => const Rect.fromLTWH(18, -44, 164, 176),
    AvatarPart.body => const Rect.fromLTWH(0, 0, 200, 400),
    _ => AvatarPicture.face,
  };

  static String title(AppLocalizations l10n, AvatarPart part) => switch (part) {
    AvatarPart.body => l10n.avatarPartBody,
    AvatarPart.skin => l10n.avatarPartSkin,
    AvatarPart.hair => l10n.avatarPartHair,
    AvatarPart.eyes => l10n.avatarPartEyes,
    AvatarPart.brows => l10n.avatarPartBrows,
    AvatarPart.mouth => l10n.avatarPartMouth,
    AvatarPart.beard => l10n.avatarPartBeard,
    AvatarPart.top => l10n.avatarPartTop,
    AvatarPart.bottom => l10n.avatarPartBottom,
    AvatarPart.shoes => l10n.avatarPartShoes,
    AvatarPart.glasses => l10n.avatarPartGlasses,
    AvatarPart.hat => l10n.avatarPartHat,
    _ => l10n.avatarPartColour,
  };

  static const _longHair = {
    'bob',
    'straight',
    'wavy',
    'ponytail',
    'bun',
    'pigtails',
    'braid',
    'space_buns',
  };

  /// Everyone can wear everything; the likelier hair styles come first.
  List<AvatarItem> get _items {
    final items = all[part] ?? const <AvatarItem>[];
    if (part != AvatarPart.hair || avatar[AvatarPart.body] != 'female') {
      return items;
    }
    return [
      for (final long in [true, false])
        for (final item in items)
          if (_longHair.contains(item.code) == long) item,
    ];
  }

  /// The character in an item, without what would hide it.
  Avatar _wearing(String code) {
    if (part == AvatarPart.body) return avatar.as(code);
    var next = avatar.wearing(part, code);
    if (part == AvatarPart.bottom) next = next.wearing(AvatarPart.top, 'tee');
    if (part == AvatarPart.shoes) {
      next = next
          .wearing(AvatarPart.bottom, 'shorts')
          .wearing(AvatarPart.top, 'tee');
    }
    if (part == AvatarPart.hair) next = next.wearing(AvatarPart.hat, 'none');
    if (part == AvatarPart.eyes || part == AvatarPart.brows) {
      next = next
          .wearing(AvatarPart.glasses, 'none')
          .wearing(AvatarPart.hat, 'none');
    }
    return next;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final colour = _colourOf[part];
    final items = _items;
    Widget tab(String label, {required bool clothes}) => Expanded(
      child: Semantics(
        button: true,
        selected: fashion == clothes,
        child: InkWell(
          onTap: () => onTab(clothes),
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Column(
              children: [
                Text(
                  label,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: context.text.titleMedium?.copyWith(
                    color: fashion == clothes ? c.brandText : c.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedContainer(
                  duration: AppMotion.quick(context),
                  height: 3,
                  width: fashion == clothes ? 72 : 0,
                  decoration: BoxDecoration(
                    color: c.brandText,
                    borderRadius: AppRadii.pill,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Material(
      color: c.surface,
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.border)),
            ),
            child: Row(
              children: [
                tab(l10n.avatarTabLooks, clothes: false),
                tab(l10n.avatarTabFashion, clothes: true),
              ],
            ),
          ),
          SizedBox(
            height: 76,
            child: ScrollConfiguration(
              // A mouse can pull the row too.
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: PointerDeviceKind.values.toSet(),
                scrollbars: false,
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                children: [
                  for (final kind in fashion ? _clothes : _looks)
                    if (kind != AvatarPart.beard ||
                        avatar[AvatarPart.body] == 'male')
                      _Kind(
                        label: title(l10n, kind),
                        selected: kind == part,
                        onTap: () => onPart(kind),
                        child: AvatarPicture(avatar, part: _crop(kind)),
                      ),
                ],
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              controller: scroll,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title(l10n, part),
                        style: context.text.titleMedium,
                      ),
                    ),
                  ),
                ),
                if (colour != null)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Wrap(
                        children: [
                          for (final item in all[colour] ?? const [])
                            _Swatch(
                              label: l10n.avatarItem(
                                l10n.avatarPartColour,
                                itemName(item.code),
                              ),
                              color: _paint(colour, item.code),
                              premium: item.premium,
                              selected: avatar[colour] == item.code,
                              onTap: () => onWear(colour, item.code),
                            ),
                        ],
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 128,
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.92,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _Tile(
                        label: l10n.avatarItem(
                          title(l10n, part),
                          itemName(item.code),
                        ),
                        premium: item.premium,
                        selected: avatar[part] == item.code,
                        onTap: () => onWear(part, item.code),
                        child: AvatarPicture(
                          _wearing(item.code),
                          part: _crop(part),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _paint(AvatarPart part, String code) =>
      switch (part) {
        AvatarPart.hairColour => AvatarColors.hair,
        AvatarPart.eyeColour => AvatarColors.eyes,
        _ => AvatarColors.cloth,
      }[code] ??
      AvatarColors.light;
}

class _Kind extends StatelessWidget {
  const _Kind({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: AnimatedContainer(
              duration: AppMotion.quick(context),
              width: 60,
              height: 60,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? c.levelSurface : c.surfaceMuted,
                border: Border.all(
                  color: selected ? c.brandText : c.border,
                  width: selected ? 2.5 : 1,
                ),
              ),
              child: ClipOval(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _Crown extends StatelessWidget {
  const _Crown({this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.gold,
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: const EdgeInsets.all(2),
      child: Icon(AppIcons.premium, size: size - 4, color: AppColors.onGold),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.premium,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool premium;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: premium
          ? AppLocalizations.of(context).avatarPremiumItem(label)
          : label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSizes.touchTarget,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: AppMotion.quick(context),
                width: selected ? 42 : 34,
                height: selected ? 42 : 34,
                padding: EdgeInsets.all(selected ? 3 : 0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? c.brandText : c.controlBorder,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              if (premium)
                const Positioned(right: 1, top: 1, child: _Crown(size: 18)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.premium,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool premium;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: premium
          ? AppLocalizations.of(context).avatarPremiumItem(label)
          : label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? c.levelSurface : c.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.large,
          side: BorderSide(
            color: selected ? c.brandText : c.border,
            width: selected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(padding: const EdgeInsets.all(5), child: child),
              if (premium) const Positioned(right: 6, top: 6, child: _Crown()),
              if (selected)
                Positioned(
                  left: 6,
                  top: 6,
                  child: Icon(AppIcons.done, size: 22, color: c.brandText),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Says what needs Premium. True opens the offer, false takes the items off.
class _PremiumOffer extends StatelessWidget {
  const _PremiumOffer({required this.avatar, required this.items});

  final Avatar avatar;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: Center(
              child: AvatarView(
                avatar,
                action: AvatarAction.cheer,
                part: const Rect.fromLTWH(-20, -36, 240, 226),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.avatarPremiumTitle,
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.avatarPremiumBody(items.join(', ')),
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: l10n.avatarPremiumSee,
            icon: AppIcons.premium,
            style: AppButtonStyle.gold,
            onPressed: () {
              Navigator.pop(context, true);
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.avatarPremiumTakeOff,
            style: AppButtonStyle.secondary,
            onPressed: () {
              Navigator.pop(context, false);
              return null;
            },
          ),
        ],
      ),
    );
  }
}
