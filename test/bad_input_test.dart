import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bookchaowalit_portfolio_mobile/data/project_data.dart';
import 'package:bookchaowalit_portfolio_mobile/main.dart';
import 'package:bookchaowalit_portfolio_mobile/screens/main_shell.dart';
import 'package:bookchaowalit_portfolio_mobile/screens/project_detail_screen.dart';
import 'package:bookchaowalit_portfolio_mobile/screens/projects_screen.dart';
import 'package:bookchaowalit_portfolio_mobile/services/favorites_service.dart';

Future<void> _openShell(WidgetTester tester, int? link) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MainShell(
        onThemeChanged: (_) {},
        onLanguageChanged: (_) {},
        currentThemeMode: ThemeMode.system,
        currentLanguage: 'en',
        initialDeepLinkProjectIndex: link,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await FavoritesService.init();
  });

  group('saved theme', () {
    test('a wrong or missing value falls back to the system theme', () {
      for (final saved in [null, -1, ThemeMode.values.length, 999]) {
        expect(themeModeFromSaved(saved), ThemeMode.system, reason: '$saved');
      }
    });

    test('every value the app saves is read back', () {
      for (final mode in ThemeMode.values) {
        expect(themeModeFromSaved(mode.index), mode);
      }
    });
  });

  group('deep link', () {
    testWidgets('to a project that exists opens it', (tester) async {
      await _openShell(tester, 0);
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
    });

    for (final link in [-1, ProjectData.allProjects.length, 999999]) {
      testWidgets('to missing project $link stays on the home page',
          (tester) async {
        await _openShell(tester, link);
        expect(tester.takeException(), isNull);
        expect(find.byType(ProjectDetailScreen), findsNothing);
        expect(find.byType(MainShell), findsOneWidget);
      });
    }
  });

  testWidgets('a search that matches nothing says so', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ProjectsScreen(onProjectTap: (_) {}))),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(TextField), r'zz (*[\ no such');
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('No projects match'), findsOneWidget);
  });
}
