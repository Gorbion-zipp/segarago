import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fastboat_sanur_penida/main.dart';

void main() {
  testWidgets('User biasa tidak melihat fitur CRUD Admin',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FastBoatApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Demo Domestik'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demo Domestik'));
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Kapal Cepat'), findsOneWidget);
    expect(find.text('Tambah Jadwal'), findsNothing);
  });

  testWidgets('Admin dapat login dan melihat fitur CRUD Jadwal',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FastBoatApp(showSplash: false));
    await tester.pumpAndSettle();

    final adminBtn = find.text('Masuk sebagai Admin (CRUD Jadwal & Tiket)');
    await tester.ensureVisible(adminBtn);
    await tester.pumpAndSettle();
    await tester.tap(adminBtn);
    await tester.pumpAndSettle();

    expect(find.text('Kelola Jadwal'), findsWidgets);
    expect(find.text('Tambah Jadwal'), findsOneWidget);
  });
}
