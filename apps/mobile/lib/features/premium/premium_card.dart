import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/motion.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const _gold = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [PremiumColors.start, PremiumColors.end],
);

/// The word on everything that needs Premium.
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: PremiumColors.badge,
      borderRadius: AppRadii.pill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        AppLocalizations.of(context).premiumBadge,
        style: context.text.labelSmall?.copyWith(
          color: PremiumColors.onBadge,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    ),
  );
}

/// A golden panel with a gleam that runs over it now and then.
class PremiumPanel extends StatefulWidget {
  const PremiumPanel({required this.child, super.key});

  final Widget child;

  @override
  State<PremiumPanel> createState() => _PremiumPanelState();
}

class _PremiumPanelState extends State<PremiumPanel>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.alive(context)) {
      _clock.value = 0;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: AppRadii.large,
      gradient: _gold,
      boxShadow: [
        BoxShadow(
          color: PremiumColors.end.withValues(alpha: 0.35),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: AppRadii.large,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _GleamPainter(_clock)),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    ),
  );
}

class _GleamPainter extends CustomPainter {
  _GleamPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    // Runs across in the first part of each round and then rests.
    final way = clock.value / 0.35;
    if (way <= 0 || way >= 1) return;
    final x = (size.width + 160) * way - 80;
    canvas
      ..translate(x, size.height / 2)
      ..rotate(0.35)
      ..drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: 56,
          height: size.height * 2.4,
        ),
        Paint()
          ..shader = LinearGradient(
            colors: [
              PremiumColors.shine.withValues(alpha: 0),
              PremiumColors.shine.withValues(alpha: 0.6),
              PremiumColors.shine.withValues(alpha: 0),
            ],
          ).createShader(const Rect.fromLTRB(-28, 0, 28, 1)),
      );
  }

  @override
  bool shouldRepaint(_GleamPainter old) => false;
}

/// Opens the Premium page from a feature that needs it.
class PremiumCard extends StatefulWidget {
  const PremiumCard({
    required this.title,
    required this.body,
    required this.onTap,
    super.key,
  });

  final String title;
  final String body;

  /// Null while there is nothing to save yet.
  final VoidCallback? onTap;

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _touched = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    // Large text needs the whole width.
    final roomy = MediaQuery.textScalerOf(context).scale(1) < 1.5;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: PressScale(
          pressed: _touched,
          child: PremiumPanel(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: (touched) =>
                    setState(() => _touched = touched),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      if (roomy) ...[
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: PremiumColors.badge,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Icon(
                              AppIcons.premium,
                              color: PremiumColors.onBadge,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  widget.title,
                                  style: context.text.titleMedium?.copyWith(
                                    color: PremiumColors.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const PremiumBadge(),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              widget.body,
                              style: context.text.titleSmall?.copyWith(
                                color: PremiumColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(AppIcons.forward, color: PremiumColors.ink),
                    ],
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
