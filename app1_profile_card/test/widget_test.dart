
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_digital_id/main.dart';

void main() {
  testWidgets('Student profile displays correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentApp());

    expect(find.text('Student Digital ID'), findsOneWidget);
    expect(find.text('Obafusi Newness'), findsOneWidget);
    expect(find.text('Software Engineering'), findsOneWidget);
    expect(find.text('300 Level'), findsOneWidget);
    expect(find.text('Matric No: 24/10MSS087'), findsOneWidget);
  });

  testWidgets('Light and dark mode switching works',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StudentApp());

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });
}
