import 'package:flutter_test/flutter_test.dart';
import 'package:moodesk/app.dart';
import 'package:moodesk/core/moodesk_controller.dart';

void main() {
  testWidgets('Moodesk menampilkan splash screen saat pertama dibuka', (tester) async {
    await tester.pumpWidget(MoodeskApp(controller: MoodeskController()));

    expect(find.text('Moodesk'), findsOneWidget);
    expect(find.text('Smart Task Planner for Students'), findsOneWidget);
  });
}
