import 'package:flutter_test/flutter_test.dart';
import 'package:guru/screens/splash.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the splash plays over the first screen, then leaves it in place', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: Splash(child: Text('Kelas saya'))));
      await Future<void>.delayed(const Duration(milliseconds: 200)); // let the logo decode
    });
    await tester.pump();
    expect(find.bySemanticsLabel('BUMILOGI'), findsOneWidget);
    expect(find.text('Kelas saya'), findsOneWidget); // built underneath from the start

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump();
    expect(find.bySemanticsLabel('BUMILOGI'), findsNothing);
    expect(find.text('Kelas saya'), findsOneWidget);
  });
}
