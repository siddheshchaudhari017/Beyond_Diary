import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/features/insights/living_robot.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/harness.dart';

void main() {
  LivingRobotState robot(WidgetTester tester) =>
      tester.state(find.byType(LivingRobot));

  testWidgets('does what its buttons say', (tester) async {
    await pumpThemed(tester, const LivingRobot(buttons: true));
    for (final (label, action) in const [
      ('Wave', RobotAction.wave),
      ('Dance', RobotAction.dance),
      ('Jump', RobotAction.jump),
      ('Spin', RobotAction.spin),
      ('Send love', RobotAction.love),
    ]) {
      await tester.tap(find.text(label));
      await tester.pump(const Duration(milliseconds: 400));
      expect(robot(tester).action, action);
      await tester.pumpAndSettle();
      expect(robot(tester).action, isNull);
    }
  });

  testWidgets('a new wish replaces the one it is busy with', (tester) async {
    await pumpThemed(tester, const LivingRobot(buttons: true));
    await tester.tap(find.text('Dance'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Jump'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(robot(tester).action, RobotAction.jump);
    await tester.pumpAndSettle();
    expect(robot(tester).action, isNull);
  });

  testWidgets('a touch makes it play, each time differently', (tester) async {
    await pumpThemed(tester, const LivingRobot());
    final seen = <RobotAction?>{};
    for (var i = 0; i < RobotAction.values.length; i++) {
      await tester.tap(find.byType(LivingRobot));
      await tester.pump(const Duration(milliseconds: 200));
      seen.add(robot(tester).action);
      await tester.pumpAndSettle();
    }
    expect(seen, RobotAction.values.toSet());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('its eyes follow the mouse and then wander again', (
    tester,
  ) async {
    AppMotion.endless = true;
    addTearDown(() => AppMotion.endless = false);
    await pumpThemed(tester, const LivingRobot());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    Future<void> lookAt(Offset place) async {
      await mouse.moveTo(place);
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    final centre = tester.getCenter(find.byType(LivingRobot));
    await lookAt(centre + const Offset(-300, 200));
    expect(robot(tester).eyes.dx, lessThan(-0.8));
    expect(robot(tester).eyes.dy, greaterThan(0.8));
    await lookAt(centre + const Offset(300, -250));
    expect(robot(tester).eyes.dx, greaterThan(0.8));
    expect(robot(tester).eyes.dy, lessThan(-0.8));
    await mouse.removePointer();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stands still when the user reduces motion', (tester) async {
    AppMotion.endless = true;
    addTearDown(() => AppMotion.endless = false);
    await pumpThemed(
      tester,
      const LivingRobot(buttons: true, greets: true),
      reduceMotion: true,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dance'));
    await tester.pumpAndSettle();
    expect(robot(tester).action, RobotAction.dance);
  });
}
