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
    super.key,
  });

  final String? title;
  final List<Widget>? actions;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    Widget readable(Widget child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: child,
      ),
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
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.page),
              sliver: SliverToBoxAdapter(
                child: readable(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
            if (action != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      0,
                      AppSpacing.page,
                      AppSpacing.page,
                    ),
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
