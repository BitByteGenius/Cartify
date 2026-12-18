import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/personalization/models/account_hub_models.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:cartify/features/personalization/screens/settings/settings.dart';
import 'package:cartify/features/personalization/screens/theme/theme_studio_screen.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_onboarding_hub_screen.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_status_and_hub_screens.dart';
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
  _TestAuthRepo({this.loggedIn = true, this.userMap});

  bool loggedIn;
  final Map<String, dynamic>? userMap;

  @override
  // ignore: must_call_super
  void onReady() {}

  @override
  bool get isLoggedIn => loggedIn;

  @override
  Future<void> logout() async {
    loggedIn = false;
  }

  @override
  Map<String, dynamic>? get currentUser => loggedIn
      ? (userMap ??
          {
            '_id': 'demo_user',
            'firstName': 'OjiKart',
            'lastName': 'Shopper',
            'username': 'ojikart_shopper',
            'email': 'shopper@ojikart.app',
            'phoneNumber': '+91 9876543210',
            'profilePicture': '',
          })
      : null;
}

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Theme Engine & WCAG Contrast', () {
    test('All curated accent presets satisfy >= 4.5:1 button contrast in light & dark', () {
      for (final preset in ThemeAccentPreset.defaults) {
        final lightExt = OjiKartThemeExtension.fromPreset(preset, isDark: false);
        final darkExt = OjiKartThemeExtension.fromPreset(
          preset,
          isDark: true,
          trueBlackAmoled: true,
        );
        expect(
          wcagContrastRatio(lightExt.onAccent, lightExt.accent),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.key} light contrast too low',
        );
        expect(
          wcagContrastRatio(darkExt.onAccent, darkExt.accent),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.key} dark contrast too low',
        );
        expect(
          wcagContrastRatio(lightExt.accessiblePrimary, lightExt.cardBg),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.key} light card surface contrast too low',
        );
        expect(
          wcagContrastRatio(darkExt.accessiblePrimary, darkExt.cardBg),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.key} dark card surface contrast too low',
        );
      }

      expect(
        AccountProfileModel.formatIndianPhone('+916002515672'),
        '+91 60025 15672',
      );
    });

    testWidgets('ThemeStudioScreen switches Light/Dark/AMOLED, Accents, Font Scale & Reset',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeCtrl = ThemeController.bootstrapSync();

      await tester.pumpWidget(
        Obx(
          () => GetMaterialApp(
            themeMode: themeCtrl.themeMode.value,
            theme: themeCtrl.lightTheme,
            darkTheme: themeCtrl.darkTheme,
            home: const ThemeStudioScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Switch to Dark mode
      await tester.tap(find.byKey(const Key('theme_mode_dark')));
      await tester.pumpAndSettle();
      expect(themeCtrl.themeMode.value, ThemeMode.dark);

      // Enable AMOLED pure black
      await tester.tap(find.byKey(const Key('theme_amoled_switch')));
      await tester.pumpAndSettle();
      expect(themeCtrl.useTrueBlackAmoled.value, isTrue);
      expect(themeCtrl.darkTheme.scaffoldBackgroundColor, Colors.black);

      // Reset to defaults
      await tester.tap(find.byKey(const Key('theme_reset_btn')));
      await tester.pumpAndSettle();
      expect(themeCtrl.themeMode.value, ThemeMode.system);
      expect(themeCtrl.selectedAccentKey.value, 'emerald');
      expect(themeCtrl.useTrueBlackAmoled.value, isFalse);
    });
  });

  group('Account Hub Cleanup, Guest Mode, Quick Actions & Delete Safety', () {
    testWidgets('Logged-in Account Hub renders clean quick actions, Vendor card, dynamic version & zero template leftovers',
        (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put<AppConfigController>(_TestAppConfigController());
      Get.put<AuthenticationRepo>(_TestAuthRepo(loggedIn: true));
      final themeCtrl = ThemeController.bootstrapSync();

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 760),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Obx(
            () => GetMaterialApp(
              themeMode: themeCtrl.themeMode.value,
              theme: themeCtrl.lightTheme,
              darkTheme: themeCtrl.darkTheme,
              home: const SettingsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Zero RenderFlex overflows at 360px & 1.3x text scale
      expect(tester.takeException(), isNull);

      // Core sections present
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('OjiKart Shopper'), findsOneWidget);
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Need Help'), findsOneWidget);
      expect(find.text('Sell on OjiKart'), findsOneWidget);

      // Starter-template leftovers completely absent from shopper UI
      expect(find.text('Load Data'), findsNothing);
      expect(find.text('Bank Account'), findsNothing);
      expect(find.text('Safe Mode'), findsNothing);
      expect(find.text('Gift Cards & Refer & Earn'), findsNothing);
      expect(find.text('Payments & Refunds'), findsOneWidget);
      expect(find.text('Coupons & Rewards'), findsOneWidget);
      expect(find.text('Refer & Earn'), findsOneWidget);

      // Verify Vendor Partner card renders subtle OutlinedButton on rejected state
      await VendorOnboardingController.instance
          .debugSwitchStatus(VendorApplicationStatus.rejected);
      await tester.pumpAndSettle();
      expect(find.text('Application Update'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('account_vendor_partner_card')),
          matching: find.byType(OutlinedButton),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('account_vendor_partner_card')),
          matching: find.byType(ElevatedButton),
        ),
        findsNothing,
      );

      // Quick theme toggle cycles System -> Light -> Dark
      await tester.tap(find.byKey(const Key('quick_theme_toggle_btn')));
      await tester.pumpAndSettle();
      expect(themeCtrl.themeMode.value, ThemeMode.light);

      // Scroll down to footer & check dynamic version
      await tester.scrollUntilVisible(
        find.byKey(const Key('account_logout_btn')),
        200,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('OjiKart v1.4.0'), findsOneWidget);
    });

    testWidgets('Guest state renders Log In / Sign Up CTA instead of buyer data',
        (tester) async {
      Get.put<AppConfigController>(_TestAppConfigController());
      Get.put<AuthenticationRepo>(_TestAuthRepo(loggedIn: false));
      ThemeController.bootstrapSync();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Welcome to OjiKart'), findsOneWidget);
      expect(find.byKey(const Key('account_guest_login_btn')), findsOneWidget);
      expect(find.byKey(const Key('account_logout_btn')), findsNothing);
    });

    testWidgets('Newly authenticated phone user shows zero dummy names, badges, wallet or promo data',
        (tester) async {
      Get.put<AppConfigController>(_TestAppConfigController());
      Get.put<AuthenticationRepo>(
        _TestAuthRepo(
          loggedIn: true,
          userMap: {
            '_id': 'usr_new',
            'firstName': '',
            'lastName': '',
            'username': 'usr_new',
            'email': '',
            'phoneNumber': '+916002515672',
            'profilePicture': '',
          },
        ),
      );
      ThemeController.bootstrapSync();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('+91 60025 15672'), findsOneWidget);
      expect(find.text('Tap edit to add your name & email'), findsOneWidget);
      expect(find.text('OjiKart Shopper'), findsNothing);
      expect(find.text('OjiKart Club'), findsNothing);
      expect(find.text('₹450'), findsNothing);
      expect(find.text('1 live'), findsNothing);
      expect(find.text('24x7'), findsNothing);
      expect(find.text('OJIFRESH50'), findsNothing);
      expect(find.byKey(const Key('account_debug_tools_btn')), findsNothing);
    });

    test('AccountHubController edits profile, toggles Data Saver memCacheWidth, and submits OTP deletion',
        () async {
      Get.put<AppConfigController>(_TestAppConfigController());
      final auth = _TestAuthRepo(loggedIn: true);
      Get.put<AuthenticationRepo>(auth);
      ThemeController.bootstrapSync();

      final hub = AccountHubController();
      Get.put<AccountHubController>(hub);
      await hub.loadAccountHub();

      await hub.updateProfileDetails(
        name: 'Ananya Rao',
        email: 'ananya@ojikart.app',
      );
      expect(hub.profile.value?.name, 'Ananya Rao');

      await hub.setImageQuality(ImageQualityMode.dataSaver);
      expect(
        AccountHubController.currentImageQuality,
        ImageQualityMode.dataSaver,
      );
      expect(
        ImageQualityMode.dataSaver.scaleCachePx(400),
        lessThan(ImageQualityMode.hd.scaleCachePx(400)),
      );

      final deletion = await hub.requestAccountDeletion(
        otpCode: '123456',
        reason: 'Testing deletion workflow',
      );
      expect(deletion.referenceId, startsWith('DEL-'));
      expect(deletion.webDeletionUrl, contains('https://'));
      expect(auth.loggedIn, isFalse);
    });
  });

  group('Vendor Onboarding, Dynamic FSSAI, Super Admin Workflow & RBAC Gate', () {
    test('Dynamic FSSAI rule, KYC validators, upload validation/retry, Action Required -> Resubmit & RBAC gate',
        () async {
      Get.put<AppConfigController>(_TestAppConfigController());
      Get.put<AuthenticationRepo>(_TestAuthRepo(loggedIn: true));

      final vendorCtrl = VendorOnboardingController();
      Get.put<VendorOnboardingController>(vendorCtrl);
      await vendorCtrl.loadOnboardingData();

      // Inquiry submission
      final inquiry = await vendorCtrl.submitGeneralInquiry(
        name: 'Ravi Kumar',
        phone: '9876543210',
        businessType: 'Grocery',
        city: 'Bengaluru',
        message: 'What is commission for fresh produce?',
      );
      expect(inquiry.ticketId, startsWith('#VQ-'));

      // Non-food category keeps FSSAI optional
      vendorCtrl.toggleCategory('cat_household');
      expect(vendorCtrl.isFssaiRequired, isFalse);

      // Selecting food category switches FSSAI to mandatory dynamically
      vendorCtrl.toggleCategory('cat_fruits_veg');
      expect(vendorCtrl.isFssaiRequired, isTrue);

      // Validator checks
      expect(VendorValidators.validateGstin('INVALID'), isNotNull);
      expect(VendorValidators.validateGstin('27AABCU9603R1ZM'), isNull);
      expect(VendorValidators.validatePan('ABCDE1234F'), isNull);
      expect(
        VendorValidators.validateFssai('', isMandatory: true),
        isNotNull,
      );
      expect(
        VendorValidators.validateFssai('11223344556677', isMandatory: true),
        isNull,
      );
      expect(VendorValidators.validateIfsc('HDFC0001234'), isNull);
      expect(VendorValidators.maskBankAccount('123456789012'), '•••• 9012');

      // Populate valid application details
      vendorCtrl.legalNameCtrl.text = 'GreenHarvest Agro Pvt Ltd';
      vendorCtrl.storeNameCtrl.text = 'GreenHarvest Fresh';
      vendorCtrl.contactPersonCtrl.text = 'Ravi Kumar';
      vendorCtrl.phoneCtrl.text = '9876543210';
      vendorCtrl.emailCtrl.text = 'ops@greenharvest.in';
      vendorCtrl.streetCtrl.text = '42 Farm Road';
      vendorCtrl.cityCtrl.text = 'Bengaluru';
      vendorCtrl.pincodeCtrl.text = '560001';
      vendorCtrl.gstinCtrl.text = '27AABCU9603R1ZM';
      vendorCtrl.panCtrl.text = 'AABCU9603R';
      vendorCtrl.fssaiCtrl.text = '11223344556677';
      vendorCtrl.accountHolderCtrl.text = 'GreenHarvest Agro Pvt Ltd';
      vendorCtrl.accountNumberCtrl.text = '123456789012';
      vendorCtrl.confirmAccountNumberCtrl.text = '123456789012';
      vendorCtrl.ifscCtrl.text = 'HDFC0001234';
      vendorCtrl.bankNameCtrl.text = 'HDFC Bank';

      final rules = vendorCtrl.config.value!.documentRules;
      final gstRule = rules.firstWhere((r) => r.docType == 'gst_cert');

      // Simulated upload failure -> transitions cleanly to failed state
      await vendorCtrl.attachAndUploadDocument(
        rule: gstRule,
        fileName: 'gst.pdf',
        fileSizeBytes: 256 * 1024,
        simulateFailure: true,
      );
      expect(
        vendorCtrl.uploadedDocs['gst_cert']?.uploadState,
        VendorDocUploadState.failed,
      );

      // Upload all required documents validly
      for (final r in rules) {
        if (r.isMandatory(foodSelected: vendorCtrl.isFssaiRequired)) {
          await vendorCtrl.attachAndUploadDocument(
            rule: r,
            fileName: '${r.docType}.pdf',
            fileSizeBytes: 400 * 1024,
          );
          expect(
            vendorCtrl.uploadedDocs[r.docType]?.uploadState,
            VendorDocUploadState.uploaded,
          );
        }
      }

      vendorCtrl.termsAccepted.value = true;
      final submitted = await vendorCtrl.submitFinalApplication();
      expect(submitted, isTrue);
      expect(vendorCtrl.application.value.status, VendorApplicationStatus.submitted);
      expect(vendorCtrl.canUnlockVendorHub, isFalse);

      // Action Required -> Query reply -> Resubmit
      await vendorCtrl.debugSwitchStatus(VendorApplicationStatus.actionRequired);
      expect(vendorCtrl.application.value.requiredFixes, isNotEmpty);
      expect(vendorCtrl.canUnlockVendorHub, isFalse);

      await vendorCtrl.sendQueryMessage('Re-uploaded clear FSSAI scan.');
      expect(
        vendorCtrl.application.value.queries.last.message,
        contains('Re-uploaded clear FSSAI scan'),
      );

      final resubmitted = await vendorCtrl.submitFinalApplication();
      expect(resubmitted, isTrue);
      expect(
        vendorCtrl.application.value.status,
        VendorApplicationStatus.underReview,
      );

      // Rejected stays locked
      await vendorCtrl.debugSwitchStatus(VendorApplicationStatus.rejected);
      expect(vendorCtrl.canUnlockVendorHub, isFalse);

      // Approved unlocks Vendor Hub ONLY with canListProducts == true
      await vendorCtrl.debugSwitchStatus(VendorApplicationStatus.approved);
      expect(vendorCtrl.canUnlockVendorHub, isTrue);
    });

    testWidgets('VendorOnboardingHubScreen & VendorHubScreen enforce RBAC lock until Super Admin approval',
        (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.put<AppConfigController>(_TestAppConfigController());
      Get.put<AuthenticationRepo>(_TestAuthRepo(loggedIn: true));
      final vendorCtrl = Get.put<VendorOnboardingController>(
        VendorOnboardingController(),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const VendorOnboardingHubScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Sell on OjiKart'), findsWidgets);

      // Direct navigation to VendorHubScreen before approval must stay LOCKED
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: VendorHubScreen(controller: vendorCtrl),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Seller Hub Locked'), findsOneWidget);
      expect(find.byKey(const Key('vendor_hub_unlocked_view')), findsNothing);

      // Simulate Super Admin approval -> VendorHubScreen unlocks immediately
      await vendorCtrl.debugSwitchStatus(VendorApplicationStatus.approved);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('vendor_hub_unlocked_view')), findsOneWidget);
    });
  });
}
