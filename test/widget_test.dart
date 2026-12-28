import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_games/main.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/app_progress_bar.dart';
import 'package:lazy_games/widgets/app_skeleton.dart';

void main() {
  testWidgets('Splash screen renders brand wordmark and boot progress bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LazyGamesApp());

    expect(find.text('Lazy Games'), findsOneWidget);
    expect(find.text('13 mind and board games'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsOneWidget);

    // Advance timers cleanly so no pending timer assertion fires.
    await tester.pump(const Duration(milliseconds: 2000));
  });

  testWidgets('Skeleton loader and progress bar render without overflow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme,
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
                  spacing: 4,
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
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
