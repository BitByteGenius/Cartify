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
      'LoginScreen renders premium brand mark with top pull gesture and no Skip/arrow on small screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var explored = false;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(onExplore: () => explored = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Skip'), findsNothing);
    expect(find.text('CARTIFY MARKET'), findsNothing);
    expect(find.text('Welcome Back,'), findsOneWidget);

    final gestureFinder = find.byKey(const Key('auth_browse_gesture'));
    expect(gestureFinder, findsOneWidget);

    await tester.drag(gestureFinder, const Offset(0, 90));
    await tester.pump(const Duration(milliseconds: 200));
    expect(explored, isTrue);
  });

  testWidgets(
      'Pulling down at the top of LoginScreen scroll area opens Home callback',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var explored = false;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(onExplore: () => explored = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 160));
    await tester.pump(const Duration(milliseconds: 200));
    expect(explored, isTrue);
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
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('auth_browse_gesture')), findsOneWidget);

    final createAccountButton = find.widgetWithText(ElevatedButton, 'Create Account');
    await tester.ensureVisible(createAccountButton);
    await tester.pump(const Duration(milliseconds: 200));
    expect(createAccountButton, findsOneWidget);
  });
}
