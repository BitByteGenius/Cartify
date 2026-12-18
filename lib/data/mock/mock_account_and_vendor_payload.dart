/// Clean mock JSON payloads powering Account Hub, Preferences, Support &
/// Vendor Onboarding / Super Admin Approval Pipeline (`AppEnv.useMockApi == true`).
const Map<String, dynamic> mockAccountUiLabelsJson = {
  'headerTitle': 'Account',
  'guestTitle': 'Welcome to OjiKart',
  'guestSubtitle':
      'Sign in with your mobile number to track orders, wallet & addresses',
  'loginCta': 'Log In / Sign Up',
  'ordersLabel': 'Orders',
  'walletLabel': 'Wallet',
  'helpLabel': 'Need Help',
  'logoutLabel': 'Log Out',
  'logoutConfirmTitle': 'Confirm Logout',
  'logoutConfirmBody': 'Are you sure you want to log out of OjiKart?',
  'cancelLabel': 'Cancel',
  'editProfileTitle': 'Edit Profile',
  'paymentsTitle': 'Payments & Refunds',
  'notificationsTitle': 'Notification Preferences',
  'privacyTitle': 'Account Privacy & Data',
  'deleteAccountTitle': 'Delete Account',
  'themeStudioTitle': 'Theme & Appearance',
  'aboutTitle': 'About OjiKart',
};

const Map<String, dynamic> mockAccountProfileJson = {
  'id': 'usr_ojk_1042',
  'name': 'OjiKart Shopper',
  'phone': '+91 98765 43210',
  'email': 'shopper@ojikart.app',
  'avatarUrl': '',
  'profileCompletionPct': 92,
  'walletBalance': 450.0,
  'activeOrdersCount': 1,
  'activeCouponsCount': 4,
  'savedAddressesCount': 2,
  'memberBadge': 'OjiKart Club',
  'vendorStatus': 'none',
  'canListProducts': false,
  'role': 'shopper',
};

const List<Map<String, dynamic>> mockAccountMenuSectionsJson = [
  {
    'sectionKey': 'your_account',
    'title': 'Your Account',
    'order': 1,
    'items': [
      {
        'itemKey': 'saved_addresses',
        'sectionKey': 'your_account',
        'title': 'Saved Addresses',
        'subtitle': 'Home • 2 saved delivery locations',
        'iconKey': 'location',
        'route': 'addresses',
        'badgeText': '',
        'order': 1,
      },
      {
        'itemKey': 'payments_refunds',
        'sectionKey': 'your_account',
        'title': 'Payments & Refunds',
        'subtitle': 'Saved UPI IDs, cards & instant refunds',
        'iconKey': 'payments',
        'route': 'payments',
        'badgeText': 'UPI',
        'order': 2,
      },
      {
        'itemKey': 'coupons_rewards',
        'sectionKey': 'your_account',
        'title': 'Coupons & Rewards',
        'subtitle': 'Apply promo codes & cashback vouchers',
        'iconKey': 'local_offer',
        'route': 'coupons',
        'badgeText': '4',
        'order': 3,
      },
      {
        'itemKey': 'refer_earn',
        'sectionKey': 'your_account',
        'title': 'Refer & Earn',
        'subtitle': 'Invite friends & earn ₹100 OjiKart Cash',
        'iconKey': 'card_giftcard',
        'route': 'refer',
        'badgeText': '₹100',
        'featureFlag': 'enableReferAndEarn',
        'order': 4,
      },
      {
        'itemKey': 'notification_prefs',
        'sectionKey': 'your_account',
        'title': 'Notification Preferences',
        'subtitle': 'Order alerts, WhatsApp updates & offers',
        'iconKey': 'notifications',
        'route': 'notifications',
        'order': 5,
      },
    ],
  },
  {
    'sectionKey': 'appearance_preferences',
    'title': 'Appearance & Preferences',
    'order': 2,
    'items': [
      {
        'itemKey': 'theme_studio',
        'sectionKey': 'appearance_preferences',
        'title': 'Theme & Appearance',
        'subtitle': 'Light, Dark, Accent Colors & Text Comfort',
        'iconKey': 'palette',
        'route': 'theme_studio',
        'order': 1,
      },
      {
        'itemKey': 'location_pref',
        'sectionKey': 'appearance_preferences',
        'title': 'Location & Personalization',
        'subtitle': 'Hyperlocal dark-store inventory & 10-min ETA',
        'iconKey': 'gps',
        'route': 'toggle_location',
        'order': 2,
      },
      {
        'itemKey': 'image_quality',
        'sectionKey': 'appearance_preferences',
        'title': 'Image Quality / Data Saver',
        'subtitle': 'Control product photo resolution & cache size',
        'iconKey': 'image',
        'route': 'image_quality',
        'order': 3,
      },
      {
        'itemKey': 'language',
        'sectionKey': 'appearance_preferences',
        'title': 'Language',
        'subtitle': 'English (India)',
        'iconKey': 'language',
        'route': 'language',
        'featureFlag': 'enableMultiLanguage',
        'order': 4,
      },
    ],
  },
  {
    'sectionKey': 'support_safety',
    'title': 'Support, Legal & Account Safety',
    'order': 3,
    'items': [
      {
        'itemKey': 'help_support',
        'sectionKey': 'support_safety',
        'title': 'Help & Support',
        'subtitle': 'Instant order help, FAQs & support tickets',
        'iconKey': 'help',
        'route': 'help',
        'order': 1,
      },
      {
        'itemKey': 'account_privacy',
        'sectionKey': 'support_safety',
        'title': 'Account Privacy & Data',
        'subtitle': 'Privacy Policy, Terms & Delete Account',
        'iconKey': 'privacy',
        'route': 'privacy',
        'order': 2,
      },
      {
        'itemKey': 'share_app',
        'sectionKey': 'support_safety',
        'title': 'Share OjiKart',
        'subtitle': 'Share app link with family & neighbours',
        'iconKey': 'share',
        'route': 'share',
        'order': 3,
      },
      {
        'itemKey': 'about_app',
        'sectionKey': 'support_safety',
        'title': 'About OjiKart',
        'subtitle': 'Fresh groceries & essentials in minutes',
        'iconKey': 'info',
        'route': 'about',
        'order': 4,
      },
    ],
  },
];

const List<Map<String, dynamic>> mockSavedPaymentsJson = [
  {
    'id': 'pay_upi_1',
    'type': 'UPI',
    'title': 'shopper@okicici',
    'subtitle': 'Verified • Instant Refunds Enabled',
    'isDefault': true,
  },
  {
    'id': 'pay_card_1',
    'type': 'Card',
    'title': 'HDFC Millennia •••• 4821',
    'subtitle': 'Expires 08/29 • Tokenized',
    'isDefault': false,
  },
];

const List<Map<String, dynamic>> mockSupportFaqsJson = [
  {
    'id': 'faq_1',
    'category': 'Orders & Delivery',
    'question': 'What if an item is missing or damaged on delivery?',
    'answer':
        'Open My Orders, select the order and raise an instant replacement or refund request. Refunds to OjiKart Wallet or UPI process within minutes.',
  },
  {
    'id': 'faq_2',
    'category': 'Payments & Refunds',
    'question': 'How long do UPI / bank refunds take?',
    'answer':
        'OjiKart Cash wallet refunds are instant. Source UPI and card refunds settle in 2–4 business days.',
  },
  {
    'id': 'faq_3',
    'category': 'Vendor Partnership',
    'question': 'Who can apply to sell on OjiKart?',
    'answer':
        'Registered brands, local grocery stores, dairies, bakeries, and Farmer Producer Organizations (FPOs) with valid PAN, GSTIN, and FSSAI (for food items).',
  },
];

const List<Map<String, dynamic>> mockSupportTicketsJson = [
  {
    'id': '#SUP-418',
    'subject': 'Delivery slot preference for morning milk',
    'message': 'Please deliver before 7:30 AM at the main gate.',
    'status': 'Resolved',
    'createdAtLabel': '2 days ago',
  },
];

const Map<String, dynamic> mockVendorOnboardingConfigJson = {
  'heroTitle': 'Sell on OjiKart',
  'heroSubtitle':
      'Partner with our hyperlocal dark stores and deliver directly to thousands of neighbourhood households.',
  'slaSummary': 'Super Admin verification typically completes in 24–48 hrs.',
  'termsTitle': 'OjiKart Vendor Partnership & Compliance Terms',
  'termsBody':
      'I confirm that all business registration, GSTIN, PAN, FSSAI (if applicable), and payout bank details submitted belong to our authorized entity and consent to Super Admin KYC verification.',
  'benefits': [
    'Zero storefront setup fee during launch',
    '48-hour settlement directly to verified bank account',
    '10–15 min hyperlocal dark-store dispatch network',
  ],
  'roadmapSteps': [
    {
      'step': 1,
      'title': 'Apply & Submit Docs',
      'subtitle': 'Share store KYC, categories & payout bank proof',
    },
    {
      'step': 2,
      'title': 'Super Admin Verification',
      'subtitle': 'Dedicated compliance review & query clarification',
    },
    {
      'step': 3,
      'title': 'Agreement & Catalog Setup',
      'subtitle': 'Digital partnership sign-off & SKU onboarding',
    },
    {
      'step': 4,
      'title': 'Go Live',
      'subtitle': 'Unlock Vendor Hub & start receiving orders',
    },
  ],
  'entityTypes': [
    'Proprietorship',
    'Partnership',
    'LLP',
    'Pvt Ltd',
    'Farmer / FPO',
    'Home Brand',
    'Other',
  ],
  'fulfillmentModes': [
    'Direct from Shop / Warehouse',
    'Dark Store Inwarding',
    'Both (Hybrid)',
  ],
  'categories': [
    {
      'id': 'cat_fruits_veg',
      'label': 'Fresh Fruits & Vegetables',
      'requiresFssai': true,
      'iconKey': 'eco',
    },
    {
      'id': 'cat_dairy_eggs',
      'label': 'Dairy, Ghee & Eggs',
      'requiresFssai': true,
      'iconKey': 'egg',
    },
    {
      'id': 'cat_bakery',
      'label': 'Bakery & Biscuits',
      'requiresFssai': true,
      'iconKey': 'bakery_dining',
    },
    {
      'id': 'cat_snacks',
      'label': 'Snacks & Beverages',
      'requiresFssai': true,
      'iconKey': 'cookie',
    },
    {
      'id': 'cat_household',
      'label': 'Household & Cleaning',
      'requiresFssai': false,
      'iconKey': 'kitchen',
    },
    {
      'id': 'cat_personal',
      'label': 'Personal & Baby Care',
      'requiresFssai': false,
      'iconKey': 'spa',
    },
  ],
  'documentRules': [
    {
      'docType': 'gst_cert',
      'title': 'GST Registration Certificate',
      'subtitle': 'PDF, JPG or PNG • Max 5 MB',
      'required': true,
      'requiredOnlyForFood': false,
      'maxSizeMb': 5,
    },
    {
      'docType': 'pan_card',
      'title': 'Business / Proprietor PAN Card',
      'subtitle': 'Clear front scan • Max 5 MB',
      'required': true,
      'requiredOnlyForFood': false,
      'maxSizeMb': 5,
    },
    {
      'docType': 'cancelled_cheque',
      'title': 'Cancelled Cheque / Bank Proof',
      'subtitle': 'Account number & IFSC must match Step 3',
      'required': true,
      'requiredOnlyForFood': false,
      'maxSizeMb': 5,
    },
    {
      'docType': 'fssai_cert',
      'title': 'FSSAI Licence / Registration Certificate',
      'subtitle': 'Mandatory when food or beverage categories are selected',
      'required': false,
      'requiredOnlyForFood': true,
      'maxSizeMb': 5,
    },
    {
      'docType': 'brand_auth',
      'title': 'Brand Authorization / Trademark Certificate',
      'subtitle': 'Optional for resellers & brand owners',
      'required': false,
      'requiredOnlyForFood': false,
      'maxSizeMb': 5,
    },
    {
      'docType': 'sample_catalog',
      'title': 'Sample Product Catalog',
      'subtitle': 'Optional SKU sheet (PDF/JPG/PNG)',
      'required': false,
      'requiredOnlyForFood': false,
      'maxSizeMb': 5,
    },
  ],
};
