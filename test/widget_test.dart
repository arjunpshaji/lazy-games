import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_games/main.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';

void main() {
  testWidgets('Splash screen renders arcade mark and stepped boot progress bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LazyGamesApp());

    expect(find.text('LAZY GAMES'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
  });

  testWidgets('Rounded skeleton loader and progress bar render cleanly in both polarities', (
    WidgetTester tester,
  ) async {
    for (final t in [AppTheme.theme, AppTheme.lightTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: t,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  AppProgressBar(
                    value: 0.44,
                    label: 'Cells filled',
                    trailingText: '36 / 81',
                  ),
                  SizedBox(height: 16),
                  AppBoardSkeleton(
                    crossAxisCount: 4,
                    spacing: 2,
                    showToolbar: true,
                    keypadCount: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Cells filled'), findsOneWidget);
      expect(find.text('36 / 81'), findsOneWidget);
    }
  });
}
