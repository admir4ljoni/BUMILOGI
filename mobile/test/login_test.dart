import 'package:flutter_test/flutter_test.dart';
import 'package:guru/api.dart';
import 'package:guru/auth.dart';
import 'package:guru/screens/login.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> pumpLogin(WidgetTester tester, Api api) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: AuthState(api),
      child: const MaterialApp(home: LoginScreen()),
    ),
  );
}

Future<void> tapMasuk(WidgetTester tester) async {
  await tester.tap(find.text('Masuk').last);
  await tester.pump();
}

void main() {
  test('email and password checks', () {
    expect(validateEmail(''), 'Isi email Anda.');
    expect(validateEmail('guru@'), 'Alamat email tidak valid.');
    expect(validateEmail('guru @tk.id'), 'Alamat email tidak valid.');
    expect(validateEmail(' guru@tk.id '), isNull);
    expect(validatePassword(''), 'Isi kata sandi Anda.');
    expect(validateNewPassword('1234567'), 'Kata sandi minimal 8 karakter.');
    expect(validateNewPassword('12345678'), isNull);
  });

  testWidgets('an empty form shows errors under the fields and sends nothing', (tester) async {
    var requests = 0;
    await pumpLogin(tester, Api('http://test', client: MockClient((_) async {
      requests++;
      return http.Response('{}', 200);
    })));

    await tapMasuk(tester);

    expect(find.text('Isi email Anda.'), findsOneWidget);
    expect(find.text('Isi kata sandi Anda.'), findsOneWidget);
    expect(requests, 0);
  });

  testWidgets('a wrong password shows the server\'s answer in Indonesian', (tester) async {
    await pumpLogin(tester, Api('http://test', client: MockClient((_) async {
      return http.Response('{"message":"Invalid email or password","code":"INVALID_EMAIL_OR_PASSWORD"}', 401);
    })));

    await tester.enterText(find.byType(TextFormField).at(0), 'guru@tk.id');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
    await tapMasuk(tester);
    await tester.pump();

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });
}
