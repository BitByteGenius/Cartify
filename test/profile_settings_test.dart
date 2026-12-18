import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/authentication/models/usermodel.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/screens/profile/widgets/profile.dart';
import 'package:cartify/features/personalization/screens/settings/settings.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _TestAppConfigController extends AppConfigController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _TestAuthRepo extends AuthenticationRepo {
  @override
  // ignore: must_call_super
  void onReady() {}

  @override
  bool get isLoggedIn => true;

  @override
  Map<String, dynamic>? get currentUser => {
        '_id': 'demo_user',
        'firstName': 'OjiKart',
        'lastName': 'Shopper',
        'username': 'ojikart_shopper',
        'email': 'shopper@ojikart.app',
        'phoneNumber': '+91 9876543210',
        'profilePicture': '',
      };
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'SettingsScreen and ProfileScreen render without Get.lazyPut / UserController not found errors',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put<AppConfigController>(_TestAppConfigController());
      Get.put<AuthenticationRepo>(_TestAuthRepo());

      // Do NOT pre-register UserController manually — screens must safely
      // resolve/register it without throwing GetX not-found errors.
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('OjiKart Shopper'), findsOneWidget);

      // Navigate into ProfileScreen directly
      await tester.tap(find.text('OjiKart Shopper'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('E-Mail'), findsOneWidget);
      expect(find.text('shopper@ojikart.app'), findsOneWidget);

      // Updating UserController.user updates ProfileScreen reactively
      UserController.instance.user(
        UserModel(
          id: 'demo_user',
          firstName: 'Aarav',
          lastName: 'Verma',
          email: 'shopper@ojikart.app',
          username: 'aarav_v',
          phoneNumber: '+91 9876543210',
          profilePicture: '',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aarav Verma'), findsOneWidget);
    },
  );
}
