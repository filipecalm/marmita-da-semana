import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:marmita_da_semana/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android startup, privacy and all main tabs', (tester) async {
    app.main();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    await binding.convertFlutterSurfaceToImage();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await binding.takeScreenshot('marmita-da-semana-home');

    await tester.tap(find.byTooltip('Privacidade'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('https://www.almeidatech.online/marmita-da-semana'),
        findsOneWidget);
    await tester.tap(find.text('Fechar'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.descendant(
        of: find.byType(BottomNavigationBar), matching: find.text('Semana')));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await binding.takeScreenshot('marmita-da-semana-tab-1');
    await tester.tap(find.descendant(
        of: find.byType(BottomNavigationBar), matching: find.text('Compras')));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await binding.takeScreenshot('marmita-da-semana-tab-2');
    await tester.tap(find.descendant(
        of: find.byType(BottomNavigationBar), matching: find.text('Plano')));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await binding.takeScreenshot('marmita-da-semana-tab-3');
    await tester.pumpWidget(const SizedBox());
  });
}
