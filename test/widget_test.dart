import 'package:cartify/app.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/features/authentication/screens/login/login.dart';
import 'package:cartify/features/authentication/screens/signup/signup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('App renders initial loading indicator with Forest Green theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final theme = AppTheme.lightTheme;
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.secondary, AppColors.secondary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.appBarTheme.backgroundColor, AppColors.surface);
  });

  testWidgets(
      'LoginScreen renders on small screen with top-right Skip button and no overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var skipped = false;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(onSkip: () => skipped = true),
      ),
    );
    await tester.pumpAndSettle();

    final skipFinder = find.byKey(const Key('auth_skip_button'));
    expect(skipFinder, findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    final skipRect = tester.getRect(skipFinder);
    expect(skipRect.right, greaterThan(220));
    expect(skipRect.top, lessThan(80));

    await tester.tap(skipFinder);
    expect(skipped, isTrue);
  });

  testWidgets(
      'SignupScreen renders scrollable form on small screen without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const SignupScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth_skip_button')), findsOneWidget);

    final createAccountButton = find.widgetWithText(ElevatedButton, 'Create Account');
    await tester.ensureVisible(createAccountButton);
    await tester.pumpAndSettle();
    expect(createAccountButton, findsOneWidget);
  });
}
