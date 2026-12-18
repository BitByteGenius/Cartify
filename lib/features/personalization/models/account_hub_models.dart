import 'package:intl/intl.dart';

final NumberFormat _inrFmt = NumberFormat('#,##0', 'en_IN');

enum ImageQualityMode {
  auto,
  hd,
  dataSaver;

  static ImageQualityMode parse(dynamic raw) {
    switch ('${raw ?? ''}'.toLowerCase().trim()) {
      case 'hd':
        return ImageQualityMode.hd;
      case 'datasaver':
      case 'data_saver':
        return ImageQualityMode.dataSaver;
      default:
        return ImageQualityMode.auto;
    }
  }

  String get apiValue {
    switch (this) {
      case ImageQualityMode.hd:
        return 'hd';
      case ImageQualityMode.dataSaver:
        return 'dataSaver';
      case ImageQualityMode.auto:
        return 'auto';
    }
  }

  String get label {
    switch (this) {
      case ImageQualityMode.hd:
        return 'HD';
      case ImageQualityMode.dataSaver:
        return 'Data Saver';
      case ImageQualityMode.auto:
        return 'Auto';
    }
  }

  /// Scales target [memCacheWidth] based on user's selected quality mode.
  int scaleCachePx(int basePx) {
    switch (this) {
      case ImageQualityMode.hd:
        return (basePx * 1.25).round().clamp(48, 960);
      case ImageQualityMode.dataSaver:
        return (basePx * 0.65).round().clamp(48, 420);
      case ImageQualityMode.auto:
        return basePx.clamp(48, 720);
    }
  }
}

class AccountProfileModel {
  const AccountProfileModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.avatarUrl = '',
    this.profileCompletionPct = 100,
    this.walletBalance = 0.0,
    this.activeOrdersCount = 0,
    this.activeCouponsCount = 0,
    this.savedAddressesCount = 0,
    this.memberBadge = '',
    this.vendorStatus = 'none',
    this.canListProducts = false,
    this.role = 'shopper',
    this.dob = '',
    this.formattedWallet = '₹0',
    this.formattedPhone = '',
    this.initials = 'OJ',
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String avatarUrl;
  final int profileCompletionPct;
  final double walletBalance;
  final int activeOrdersCount;
  final int activeCouponsCount;
  final int savedAddressesCount;
  final String memberBadge;
  final String vendorStatus;
  final bool canListProducts;
  final String role;
  final String dob;
  final String formattedWallet;
  final String formattedPhone;
  final String initials;

  /// Formats Indian 10-digit or `+91`-prefixed mobile numbers as `+91 XXXXX XXXXX`.
  static String formatIndianPhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (digits.length == 12 && digits.startsWith('91')) {
      final local = digits.substring(2);
      return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
    }
    return trimmed;
  }

  static String _buildInitials(String rawName) {
    final parts = rawName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'OJ';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AccountProfileModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? avatarUrl,
    int? profileCompletionPct,
    double? walletBalance,
    int? activeOrdersCount,
    int? activeCouponsCount,
    int? savedAddressesCount,
    String? memberBadge,
    String? vendorStatus,
    bool? canListProducts,
    String? role,
    String? dob,
  }) {
    final nextName = name ?? this.name;
    final nextWallet = walletBalance ?? this.walletBalance;
    final nextPhone = phone ?? this.phone;
    return AccountProfileModel(
      id: id ?? this.id,
      name: nextName,
      phone: nextPhone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      profileCompletionPct: profileCompletionPct ?? this.profileCompletionPct,
      walletBalance: nextWallet,
      activeOrdersCount: activeOrdersCount ?? this.activeOrdersCount,
      activeCouponsCount: activeCouponsCount ?? this.activeCouponsCount,
      savedAddressesCount: savedAddressesCount ?? this.savedAddressesCount,
      memberBadge: memberBadge ?? this.memberBadge,
      vendorStatus: vendorStatus ?? this.vendorStatus,
      canListProducts: canListProducts ?? this.canListProducts,
      role: role ?? this.role,
      dob: dob ?? this.dob,
      formattedWallet: '₹${_inrFmt.format(nextWallet.round())}',
      formattedPhone: formatIndianPhone(nextPhone),
      initials: _buildInitials(nextName),
    );
  }

  factory AccountProfileModel.fromJson(Map<String, dynamic> json) {
    final nameStr = '${json['name'] ?? ''}'.trim();
    final wallet = double.tryParse('${json['walletBalance'] ?? 0}') ?? 0.0;
    final rawPhone = '${json['phone'] ?? json['phoneNumber'] ?? ''}'.trim();
    return AccountProfileModel(
      id: '${json['id'] ?? json['_id'] ?? ''}',
      name: nameStr,
      phone: rawPhone,
      email: '${json['email'] ?? ''}',
      avatarUrl: '${json['avatarUrl'] ?? json['profilePicture'] ?? ''}',
      profileCompletionPct:
          int.tryParse('${json['profileCompletionPct'] ?? 100}') ?? 100,
      walletBalance: wallet,
      activeOrdersCount:
          int.tryParse('${json['activeOrdersCount'] ?? 0}') ?? 0,
      activeCouponsCount:
          int.tryParse('${json['activeCouponsCount'] ?? 0}') ?? 0,
      savedAddressesCount:
          int.tryParse('${json['savedAddressesCount'] ?? 0}') ?? 0,
      memberBadge: '${json['memberBadge'] ?? ''}',
      vendorStatus: '${json['vendorStatus'] ?? 'none'}',
      canListProducts: json['canListProducts'] == true,
      role: '${json['role'] ?? 'shopper'}',
      dob: '${json['dob'] ?? ''}',
      formattedWallet: '₹${_inrFmt.format(wallet.round())}',
      formattedPhone: formatIndianPhone(rawPhone),
      initials: _buildInitials(nameStr),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'avatarUrl': avatarUrl,
        'profileCompletionPct': profileCompletionPct,
        'walletBalance': walletBalance,
        'activeOrdersCount': activeOrdersCount,
        'activeCouponsCount': activeCouponsCount,
        'savedAddressesCount': savedAddressesCount,
        'memberBadge': memberBadge,
        'vendorStatus': vendorStatus,
        'canListProducts': canListProducts,
        'role': role,
        'dob': dob,
      };
}

class AccountMenuItemModel {
  const AccountMenuItemModel({
    required this.itemKey,
    required this.sectionKey,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    required this.route,
    this.badgeText = '',
    this.featureFlag = '',
    this.order = 0,
  });

  final String itemKey;
  final String sectionKey;
  final String title;
  final String subtitle;
  final String iconKey;
  final String route;
  final String badgeText;
  final String featureFlag;
  final int order;

  factory AccountMenuItemModel.fromJson(Map<String, dynamic> json) {
    return AccountMenuItemModel(
      itemKey: '${json['itemKey'] ?? json['key'] ?? ''}',
      sectionKey: '${json['sectionKey'] ?? 'account'}',
      title: '${json['title'] ?? ''}',
      subtitle: '${json['subtitle'] ?? ''}',
      iconKey: '${json['iconKey'] ?? 'settings'}',
      route: '${json['route'] ?? ''}',
      badgeText: '${json['badgeText'] ?? ''}',
      featureFlag: '${json['featureFlag'] ?? ''}',
      order: int.tryParse('${json['order'] ?? 0}') ?? 0,
    );
  }
}

class AccountMenuSectionModel {
  const AccountMenuSectionModel({
    required this.sectionKey,
    required this.title,
    required this.order,
    required this.items,
  });

  final String sectionKey;
  final String title;
  final int order;
  final List<AccountMenuItemModel> items;

  factory AccountMenuSectionModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => AccountMenuItemModel.fromJson(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return AccountMenuSectionModel(
      sectionKey: '${json['sectionKey'] ?? ''}',
      title: '${json['title'] ?? ''}',
      order: int.tryParse('${json['order'] ?? 0}') ?? 0,
      items: rawItems,
    );
  }
}

class AccountPreferenceModel {
  const AccountPreferenceModel({
    this.geolocationEnabled = true,
    this.imageQualityMode = ImageQualityMode.auto,
    this.pushNotifications = true,
    this.whatsappUpdates = true,
    this.orderAlerts = true,
    this.promoAlerts = true,
    this.soundEnabled = true,
    this.languageCode = 'en',
    this.themePreference = const <String, dynamic>{},
  });

  final bool geolocationEnabled;
  final ImageQualityMode imageQualityMode;
  final bool pushNotifications;
  final bool whatsappUpdates;
  final bool orderAlerts;
  final bool promoAlerts;
  final bool soundEnabled;
  final String languageCode;
  final Map<String, dynamic> themePreference;

  AccountPreferenceModel copyWith({
    bool? geolocationEnabled,
    ImageQualityMode? imageQualityMode,
    bool? pushNotifications,
    bool? whatsappUpdates,
    bool? orderAlerts,
    bool? promoAlerts,
    bool? soundEnabled,
    String? languageCode,
    Map<String, dynamic>? themePreference,
  }) {
    return AccountPreferenceModel(
      geolocationEnabled: geolocationEnabled ?? this.geolocationEnabled,
      imageQualityMode: imageQualityMode ?? this.imageQualityMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      whatsappUpdates: whatsappUpdates ?? this.whatsappUpdates,
      orderAlerts: orderAlerts ?? this.orderAlerts,
      promoAlerts: promoAlerts ?? this.promoAlerts,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      languageCode: languageCode ?? this.languageCode,
      themePreference: themePreference ?? this.themePreference,
    );
  }

  factory AccountPreferenceModel.fromJson(Map<String, dynamic> json) {
    final themeRaw = json['themePreference'];
    return AccountPreferenceModel(
      geolocationEnabled: json['geolocationEnabled'] != false,
      imageQualityMode: ImageQualityMode.parse(json['imageQualityMode']),
      pushNotifications: json['pushNotifications'] != false,
      whatsappUpdates: json['whatsappUpdates'] != false,
      orderAlerts: json['orderAlerts'] != false,
      promoAlerts: json['promoAlerts'] != false,
      soundEnabled: json['soundEnabled'] != false,
      languageCode: '${json['languageCode'] ?? 'en'}',
      themePreference: themeRaw is Map
          ? Map<String, dynamic>.from(themeRaw)
          : const <String, dynamic>{},
    );
  }

  Map<String, dynamic> toJson() => {
        'geolocationEnabled': geolocationEnabled,
        'imageQualityMode': imageQualityMode.apiValue,
        'pushNotifications': pushNotifications,
        'whatsappUpdates': whatsappUpdates,
        'orderAlerts': orderAlerts,
        'promoAlerts': promoAlerts,
        'soundEnabled': soundEnabled,
        'languageCode': languageCode,
        'themePreference': themePreference,
      };
}

class SupportFaqModel {
  const SupportFaqModel({
    required this.id,
    required this.question,
    required this.answer,
    this.category = 'General',
  });

  final String id;
  final String question;
  final String answer;
  final String category;

  factory SupportFaqModel.fromJson(Map<String, dynamic> json) => SupportFaqModel(
        id: '${json['id'] ?? ''}',
        question: '${json['question'] ?? ''}',
        answer: '${json['answer'] ?? ''}',
        category: '${json['category'] ?? 'General'}',
      );
}

class SupportTicketModel {
  const SupportTicketModel({
    required this.id,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAtLabel,
  });

  final String id;
  final String subject;
  final String message;
  final String status;
  final String createdAtLabel;

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) =>
      SupportTicketModel(
        id: '${json['id'] ?? ''}',
        subject: '${json['subject'] ?? ''}',
        message: '${json['message'] ?? ''}',
        status: '${json['status'] ?? 'Open'}',
        createdAtLabel: '${json['createdAtLabel'] ?? 'Just now'}',
      );
}

class AccountDeletionResult {
  const AccountDeletionResult({
    required this.referenceId,
    required this.deletionTimeline,
    required this.retainedNotice,
    required this.webDeletionUrl,
  });

  final String referenceId;
  final String deletionTimeline;
  final String retainedNotice;
  final String webDeletionUrl;

  factory AccountDeletionResult.fromJson(Map<String, dynamic> json) =>
      AccountDeletionResult(
        referenceId: '${json['referenceId'] ?? 'DEL-1049'}',
        deletionTimeline:
            '${json['deletionTimeline'] ?? 'Account scheduled for permanent deletion within 7 days.'}',
        retainedNotice:
            '${json['retainedNotice'] ?? 'GST tax invoices & statutory order ledgers are retained as required by Indian tax law.'}',
        webDeletionUrl:
            '${json['webDeletionUrl'] ?? 'https://ojikart.app/account/delete'}',
      );
}

class AccountUiLabels {
  const AccountUiLabels({
    this.headerTitle = 'Account',
    this.guestTitle = 'Welcome to OjiKart',
    this.guestSubtitle =
        'Sign in with your mobile number to track orders, wallet & addresses',
    this.loginCta = 'Log In / Sign Up',
    this.ordersLabel = 'Orders',
    this.walletLabel = 'Wallet',
    this.helpLabel = 'Need Help',
    this.logoutLabel = 'Log Out',
    this.logoutConfirmTitle = 'Confirm Logout',
    this.logoutConfirmBody = 'Are you sure you want to log out of OjiKart?',
    this.cancelLabel = 'Cancel',
    this.editProfileTitle = 'Edit Profile',
    this.paymentsTitle = 'Payments & Refunds',
    this.notificationsTitle = 'Notification Preferences',
    this.privacyTitle = 'Account Privacy & Data',
    this.deleteAccountTitle = 'Delete Account',
    this.themeStudioTitle = 'Theme & Appearance',
    this.aboutTitle = 'About OjiKart',
  });

  final String headerTitle;
  final String guestTitle;
  final String guestSubtitle;
  final String loginCta;
  final String ordersLabel;
  final String walletLabel;
  final String helpLabel;
  final String logoutLabel;
  final String logoutConfirmTitle;
  final String logoutConfirmBody;
  final String cancelLabel;
  final String editProfileTitle;
  final String paymentsTitle;
  final String notificationsTitle;
  final String privacyTitle;
  final String deleteAccountTitle;
  final String themeStudioTitle;
  final String aboutTitle;

  factory AccountUiLabels.fromJson(Map<String, dynamic> json) {
    String s(String k, String fallback) {
      final v = json[k]?.toString() ?? '';
      return v.isNotEmpty ? v : fallback;
    }

    return AccountUiLabels(
      headerTitle: s('headerTitle', 'Account'),
      guestTitle: s('guestTitle', 'Welcome to OjiKart'),
      guestSubtitle: s(
        'guestSubtitle',
        'Sign in with your mobile number to track orders, wallet & addresses',
      ),
      loginCta: s('loginCta', 'Log In / Sign Up'),
      ordersLabel: s('ordersLabel', 'Orders'),
      walletLabel: s('walletLabel', 'Wallet'),
      helpLabel: s('helpLabel', 'Need Help'),
      logoutLabel: s('logoutLabel', 'Log Out'),
      logoutConfirmTitle: s('logoutConfirmTitle', 'Confirm Logout'),
      logoutConfirmBody:
          s('logoutConfirmBody', 'Are you sure you want to log out of OjiKart?'),
      cancelLabel: s('cancelLabel', 'Cancel'),
      editProfileTitle: s('editProfileTitle', 'Edit Profile'),
      paymentsTitle: s('paymentsTitle', 'Payments & Refunds'),
      notificationsTitle:
          s('notificationsTitle', 'Notification Preferences'),
      privacyTitle: s('privacyTitle', 'Account Privacy & Data'),
      deleteAccountTitle: s('deleteAccountTitle', 'Delete Account'),
      themeStudioTitle: s('themeStudioTitle', 'Theme & Appearance'),
      aboutTitle: s('aboutTitle', 'About OjiKart'),
    );
  }
}

class AccountHubMenuResponse {
  const AccountHubMenuResponse({
    required this.sections,
    required this.uiLabels,
    required this.faqs,
    required this.savedPayments,
  });

  final List<AccountMenuSectionModel> sections;
  final AccountUiLabels uiLabels;
  final List<SupportFaqModel> faqs;
  final List<Map<String, dynamic>> savedPayments;
}
