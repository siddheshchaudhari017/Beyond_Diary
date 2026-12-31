import 'package:beyond_diary/core/design/app_art.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:flutter/widgets.dart';

/// Honest stand-in for a section that a later sprint delivers.
class SectionPendingPage extends StatelessWidget {
  const SectionPendingPage({
    required this.title,
    required this.art,
    required this.heading,
    required this.body,
    super.key,
  });

  final String title;
  final AppArt art;
  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    children: [AppStatusView.empty(art: art, title: heading, body: body)],
  );
}
