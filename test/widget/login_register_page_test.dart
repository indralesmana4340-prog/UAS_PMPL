import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_mini/views/login_register_page.dart';

void main() {
  testWidgets('shows the logo and password visibility controls', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginRegisterPage()));
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsNothing);

    final passwordText = find.descendant(
      of: find.byKey(const ValueKey('password-field')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(passwordText).obscureText, isTrue);
    await tester.tap(find.byTooltip('Tampilkan password'));
    await tester.pump();
    expect(tester.widget<EditableText>(passwordText).obscureText, isFalse);

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pump();
    expect(find.text('Konfirmasi Password'), findsOneWidget);
  });

  testWidgets('validates empty and mismatched confirmation passwords', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginRegisterPage()));
    await tester.pump();
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pump();

    await tester.tap(find.text('Daftar'));
    await tester.pump();
    expect(find.text('Konfirmasi password wajib diisi.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('email-field')),
      'reader@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password-field')),
      'different123',
    );
    final registerButton = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(registerButton);
    await tester.pump();
    await tester.tap(registerButton);
    await tester.pump();

    expect(find.text('Konfirmasi password tidak cocok.'), findsOneWidget);
    expect(find.text('Konfirmasi password wajib diisi.'), findsNothing);
  });
}
