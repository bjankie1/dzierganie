import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pracownia_raglanu/main.dart';
import 'package:pracownia_raglanu/ui/patterns_list_view.dart';

void main() {
  test('formatPolishDateTime formats timestamps as dd.MM.yyyy, HH:mm', () {
    expect(formatPolishDateTime(null), 'Przed chwilą');
    final dt = DateTime(2026, 12, 5, 9, 7);
    expect(formatPolishDateTime(dt), '05.12.2026, 09:07');
  });

  testWidgets('PracowniaRaglanuApp renders studio tabs without login wall on desktop', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PracowniaRaglanuApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Pracownia Raglanu'), findsOneWidget);
    expect(find.text('Nazwa i zarządzanie wzorem'), findsOneWidget);
    expect(find.text('Gotowe projekty startowe'), findsOneWidget);
    expect(find.text('Podsumowanie przeliczenia'), findsOneWidget);
    expect(find.text('7/7 OK'), findsOneWidget);

    // Switch to 3D & 2D Visualizer tab
    await tester.tap(find.text('Podgląd 3D'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Schemat krawiecki 2D'), findsOneWidget);

    // Switch to Step-by-step tab
    await tester.tap(find.text('Instrukcja'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Następny rząd'), findsOneWidget);
    expect(find.text('Tryb bez logowania — postęp nie zapisuje się w bazie'), findsOneWidget);

    // Switch to Verifier & Assistant tab
    await tester.tap(find.text('Weryfikator'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Weryfikator Oczek i Detektyw Błędów'), findsOneWidget);
    expect(find.text('Asystent Dziewiarski'), findsOneWidget);
  });

  testWidgets('PracowniaRaglanuApp renders all 4 tabs cleanly on mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PracowniaRaglanuApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Pracownia Raglanu'), findsOneWidget);
    expect(find.text('Nazwa i zarządzanie wzorem'), findsOneWidget);
    expect(find.text('Gotowe projekty startowe'), findsOneWidget);

    // Open Patterns List on mobile (unauthenticated state)
    await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Lista wzorów — wymagane logowanie'), findsOneWidget);
    await tester.tap(find.text('Wróć do aktualnego wzoru'));
    await tester.pump(const Duration(milliseconds: 200));

    // Navigate across all 4 NavigationBar destinations
    final navBar = find.byType(NavigationBar);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Podgląd 3D')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Schemat krawiecki 2D'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Instrukcja')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Następny rząd'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Weryfikator')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Weryfikator Oczek i Detektyw Błędów'), findsOneWidget);
    expect(find.text('Asystent Dziewiarski'), findsOneWidget);
  });

  testWidgets('Guest can rename pattern, view login-gated list, return intact, and create new pattern', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PracowniaRaglanuApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Rename pattern in memory
    final titleField = find.widgetWithText(TextField, 'Nazwa wzoru');
    expect(titleField, findsOneWidget);
    await tester.enterText(titleField, 'Mój zimowy kardigan');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Mój zimowy kardigan'), findsWidgets);

    // Go to Lista wzorów -> verify login gate -> return intact
    await tester.tap(find.byKey(const Key('appbar_patterns_list_btn')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Lista wzorów — wymagane logowanie'), findsOneWidget);
    expect(find.text('Wróć do aktualnego wzoru'), findsOneWidget);
    await tester.tap(find.text('Wróć do aktualnego wzoru'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Mój zimowy kardigan'), findsWidgets);

    // Create a new pattern in guest mode
    await tester.tap(find.text('+ Nowy wzór'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Nowy wzór'), findsOneWidget);

    final dlgField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dlgField, 'Czapka dla córki');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Czapka raglanowa'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Utwórz wzór'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Czapka dla córki'), findsWidgets);
    // Check steps show 0 completed rows
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Instrukcja'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('0 / '), findsOneWidget);
  });
}
