import 'package:cartify/app.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/phone_auth_repository.dart';
import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:cartify/features/authentication/screens/login/widgets/product_marquee_wall.dart';
import 'package:cartify/features/authentication/screens/otp/otp_verification_screen.dart';
import 'package:cartify/utils/constants/text_string.dart';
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
      'OjiKartLoginScreen renders 4-row marquee, OjiKart logo, tagline, +91 input, Skip pill, and legal footer',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var skipped = false;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: OjiKartLoginScreen(
          authRepository: MockAuthRepository(simulatedLatency: Duration.zero),
          onSkipLogin: () => skipped = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));

    // 4 animated marquee rows inside ProductMarqueeWall
    expect(find.byType(ProductMarqueeWall), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('marquee_row_$i')), findsOneWidget);
    }

    // OjiKart logo, official tagline & subtitle
    expect(find.byKey(const Key('ojikart_brand_logo')), findsOneWidget);
    expect(find.text(TTexts.appTagline), findsOneWidget);
    expect(find.text(TTexts.logInOrSignUp), findsOneWidget);

    // Flag box & +91 phone input
    expect(find.byKey(const Key('phone_flag_box')), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
    expect(find.text(TTexts.enterMobileNumber), findsOneWidget);

    // Floating Skip login pill
    final skipPill = find.byKey(const Key('skip_login_pill_button'));
    expect(skipPill, findsOneWidget);
    await tester.tap(skipPill);
    await tester.pump();
    expect(skipped, isTrue);

    // Legal footer
    expect(
      find.textContaining('By continuing, you agree to our'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Phone input validates Indian mobile rules, enables Continue CTA, navigates to OTP screen & verifies 123456',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var verified = false;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: OjiKartLoginScreen(
          authRepository: MockAuthRepository(simulatedLatency: Duration.zero),
          onVerifiedSuccess: () => verified = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final phoneField = find.byKey(const Key('phone_number_text_field'));
    AnimatedContainer continueContainer() => tester.widget<AnimatedContainer>(
          find.byKey(const Key('continue_cta_container')),
        );

    // Initially disabled (#9CA3AF)
    expect(
      (continueContainer().decoration as BoxDecoration).color,
      const Color(0xFF9CA3AF),
    );

    // Invalid number starting with 5 -> shows inline error and stays disabled
    await tester.enterText(phoneField, '5123456789');
    await tester.pump();
    expect(find.byKey(const Key('phone_error_text')), findsOneWidget);
    expect(
      (continueContainer().decoration as BoxDecoration).color,
      const Color(0xFF9CA3AF),
    );

    // Tap clear button -> clears digits and error
    await tester.tap(find.byKey(const Key('phone_clear_button')));
    await tester.pump();
    expect(find.byKey(const Key('phone_error_text')), findsNothing);

    // Enter valid 10-digit Indian mobile -> enables CTA in OjiKart primary color
    await tester.enterText(phoneField, '9876543210');
    await tester.pump();
    expect(
      (continueContainer().decoration as BoxDecoration).color,
      AppColors.primary,
    );

    // Tap Continue -> transitions to OtpVerificationScreen
    await tester.tap(find.byKey(const Key('continue_cta_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(OtpVerificationScreen), findsOneWidget);
    expect(find.text('+91 9876543210'), findsOneWidget);
    expect(find.text('Resend SMS in 00:30'), findsOneWidget);

    // Enter invalid OTP -> shows error message without navigating
    final otpField = find.byKey(const Key('otp_pin_hidden_input'));
    await tester.enterText(otpField, '111111');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('otp_error_text')), findsOneWidget);
    expect(verified, isFalse);

    // Enter valid demo OTP 123456 -> auto-submits and invokes verified callback
    await tester.enterText(otpField, '123456');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(verified, isTrue);
  });

  testWidgets(
      'OjiKartLoginScreen handles compact 360px & keyboard open state without RenderFlex overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            viewInsets: EdgeInsets.only(bottom: 240),
          ),
          child: OjiKartLoginScreen(
            authRepository: MockAuthRepository(simulatedLatency: Duration.zero),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const Key('ojikart_brand_logo')), findsOneWidget);
    expect(find.byKey(const Key('phone_number_text_field')), findsOneWidget);
    expect(find.byKey(const Key('continue_cta_button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
