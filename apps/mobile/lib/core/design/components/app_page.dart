import 'package:beyond_diary/core/design/app_colors.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Standard scrolling page.
///
/// [action] sits at the bottom when there is room. When the keyboard opens or
/// text is large it joins the scrolling content, so it never covers a field.
class AppPage extends StatelessWidget {
  const AppPage({
    required this.children,
    this.title,
    this.actions,
    this.action,
    this.itemCount = 0,
    this.itemBuilder,
    this.onNearEnd,
    this.onRefresh,
    super.key,
  });

  final String? title;
  final List<Widget>? actions;
  final List<Widget> children;
  final Widget? action;

  /// A long list after [children], built only as it comes into view.
  final int itemCount;
  final IndexedWidgetBuilder? itemBuilder;

  /// The user is close to the end, so more can be loaded.
  final VoidCallback? onNearEnd;

  /// Pulling the page down loads it again.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    Widget readable(Widget child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: child,
      ),
    );
    const side = AppSpacing.page;
    final scroll = CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            side,
            side,
            side,
            itemBuilder == null ? side : 0,
          ),
          sliver: SliverToBoxAdapter(
            child: readable(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
        if (itemBuilder case final build?)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(side, 0, side, side),
            sliver: SliverList.builder(
              itemCount: itemCount,
              itemBuilder: (context, index) => readable(build(context, index)),
            ),
          ),
        if (action != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(side, 0, side, side),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  child: action,
                ),
              ),
            ),
          ),
      ],
    );
    final body = onRefresh == null
        ? scroll
        : RefreshIndicator(
            onRefresh: onRefresh!,
            color: context.colors.brandText,
            backgroundColor: context.colors.surface,
            child: scroll,
          );
    return Scaffold(
      appBar: title == null && actions == null
          ? null
          : AppBar(
              title: title == null
                  ? null
                  : Text(title!, maxLines: 2, textAlign: TextAlign.center),
              actions: actions,
            ),
      body: SafeArea(
        child: onNearEnd == null
            ? body
            : NotificationListener<ScrollNotification>(
                onNotification: (notice) {
                  if (notice.metrics.extentAfter < 600) onNearEnd!();
                  return false;
                },
                child: body,
              ),
      ),
    );
  }
}

/// A section title followed by its content.
class AppSection extends StatelessWidget {
  const AppSection({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.md),
        ...children,
      ],
    ),
  );
}
