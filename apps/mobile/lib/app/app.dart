import 'package:material_ui/material_ui.dart';

/// Application root. Themes and navigation are added in Sprint 2.
class BeyondDiaryApp extends StatelessWidget {
  const BeyondDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Beyond Diary',
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Beyond Diary'),
                  Text(
                    "Don't Just Record Life. Relive It.",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
