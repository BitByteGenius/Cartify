import 'package:cartify/utils/constants/image_string.dart';

/// Structured mock JSON payload mirroring `GET /api/v1/config`.
const Map<String, dynamic> mockAppConfigJson = {
  'appName': 'OjiKart',
  'appTagline': 'Your Everyday Freshness Partner',
  'currencySymbol': '₹',
  'countryCode': '+91',
  'freeDeliveryThreshold': 499.0,
  'standardDeliveryFee': 40.0,
  'enableVoiceSearch': true,
  'enableGuestBrowsing': true,
  'enableLiveGps': true,
  'checkoutGateTitle': 'Sign in to complete checkout',
  'loginSubtitle': 'Log In or Sign Up',
  'skipLoginLabel': 'Skip login',
  'continueCtaLabel': 'Continue',
  'enterMobileHint': 'Enter mobile number',
  'invalidMobileMessage': 'Enter a valid 10-digit Indian mobile number',
  'byContinuingAgree': 'By continuing, you agree to our ',
  'termsTitle': 'Terms of service',
  'termsBody':
      'By using OjiKart, you agree to receive order updates, SMS OTPs for secure account access, and doorstep delivery terms applicable to your service PIN code.',
  'privacyTitle': 'Privacy policy',
  'privacyBody':
      'OjiKart uses your mobile number strictly to authenticate your account, coordinate deliveries, and protect your order history. We never sell personal contact details.',
  'otpVerificationTitle': 'OTP Verification',
  'otpSentMessage': 'We have sent a verification code to',
  'editPhoneLabel': 'Edit',
  'resendSmsLabel': 'Resend SMS',
  'resendSmsInPrefix': 'Resend SMS in',
  'didNotReceiveOtpText': "Didn't receive the code?",
  'sendingLabel': 'Sending...',
  'demoOtpPrefix': 'Demo verification code: ',
  'verifyAndContinueLabel': 'Verify & Continue',
  'invalidOtpMessage': 'Incorrect verification code. Please try again.',
  'onboardingSlides': [
    {
      'title': 'Chose your product',
      'subtitle':
          'We help you to chose your product from\nbest product variety',
      'imageUrl': TImage.onBoardingImage1,
    },
    {
      'title': 'Select payment method',
      'subtitle':
          'We provide multiple payment method.\nYou can chose anyone',
      'imageUrl': TImage.onBoardingImage2,
    },
    {
      'title': 'Deliver at your door step',
      'subtitle':
          'We deliver your product at your home\nat your convenient time',
      'imageUrl': TImage.onBoardingImage3,
    },
  ],
  'searchPrefix': 'Search ',
  'searchOverlayHint': 'Search for groceries...',
  'searchScreenTitle': 'Search Groceries',
  'searchScreenHint': 'Search apples, milk, rice, coffee...',
  'voiceListeningText': 'Listening... Speak a product or category',
  'popularSearchesTitle': 'Popular Searches',
  'rotatingSearchHints': [
    'Groceries',
    'Fruits',
    'Dairy',
    'Vegetables',
    'Snacks',
    'Beverages',
  ],
  'popularSearchQueries': [
    'Organic Vegetables',
    'Fresh Fruits',
    'Dairy & Milk',
    'Healthy Snacks',
  ],
  'noSearchResultsPrefix': 'No groceries matched your search',
  'resetFiltersLabel': 'Reset Filters',
  'locationTypes': ['Home', 'Office', 'Other'],
  'locationSheetTitle': 'Select Delivery Location',
  'locationSheetSubtitle':
      'Assign a label to your current address for faster checkout.',
  'saveAsLabel': 'Save As',
  'useCurrentGpsLabel': 'Use Current GPS Location',
  'detectingGpsLabel': 'Detecting Current GPS Location...',
  'addressFieldLabel': 'Street / Area Address',
  'addressFieldHint': 'e.g., Boring Road, Patna',
  'confirmLocationLabel': 'Confirm Location',
  'deliveringToLabel': 'Delivering to',
  'selectDeliveryAreaLabel': 'Select delivery area',
  'fetchingLocationText': 'Fetching current location...',
  'notificationsTitle': 'Notifications',
  'emptyNotificationsText': 'No notifications yet.',
  'notifications': [
    {
      'id': 'notif_harvest_deals',
      'title': 'Fresh Harvest Deals Ready',
      'message':
          'Express delivery is active in your area. Browse fresh organic staples now.',
      'iconKey': 'local_offer',
    },
  ],
  'backToTopLabel': 'Back to top',
  'viewAllLabel': 'View all',
  'retryLabel': 'Retry',
  'refreshLabel': 'Refresh',
  'errorGenericTitle': 'Unable to load storefront.',
  'errorGenericSubtitle': 'Please check your connection and try again.',
  'emptyStorefrontTitle': 'No storefront sections available right now.',
  'filtersTitle': 'Filters & Sort',
  'sortLabel': 'Sort',
  'quantityLabel': 'Quantity',
  'brandLabel': 'Brand',
  'priceLabel': 'Price',
  'shopByBrandsTitle': 'Shop by brands',
  'searchFiltersHint': 'Search across filters...',
  'clearFilterLabel': 'Clear Filter',
  'applyLabel': 'Apply',
  'noMatchingFiltersText': 'No matching filter options found.',
  'emptyCategoryTitle': 'No products match your filters',
  'emptyCategorySubtitle':
      'Try clearing one or more filters to browse all items in this category.',
  'clearFiltersLabel': 'Clear Filters',
  'addCtaLabel': 'ADD',
  'addedLabel': 'Added ',
  'addToCartLabel': 'Add to Cart',
  'frozenLabel': 'Frozen',
  'inStockLabel': 'In Stock',
  'outOfStockLabel': 'Out of Stock',
  'reviewsTitle': 'Reviews & Ratings',
  'reviewsSubtitle':
      'Ratings and reviews are verified from customers who ordered fresh items.',
  'noReviewsText': 'No customer reviews yet.',
  'descriptionTitle': 'Description',
  'statusLabel': 'Status',
  'cartTitle': 'Cart',
  'checkoutLabel': 'Checkout',
  'viewCartLabel': 'View Cart',
  'itemsSuffix': 'items',
  'accountTabLabel': 'Account',
  'webDeletionUrl': 'https://ojikart.app/account/delete',
  'appVersionLabel': '1.4.0 (24)',
  'enableVendorOnboarding': true,
  'enableReferAndEarn': true,
  'enableMultiLanguage': false,
  'emptyCartTitle': 'Your cart is empty',
  'emptyCartSubtitle':
      'Browse daily essentials and add items to get started.',
  'emptyOrdersTitle': 'No orders placed yet',
  'emptyOrdersSubtitle':
      'Your grocery orders and tracking details will appear here.',
  'myOrdersTitle': 'My Orders',
  'emptyWishlistTitle': 'Your wishlist is empty',
  'emptyWishlistSubtitle':
      'Tap the heart icon on any grocery item to save it for later.',
  'browseGroceriesLabel': 'Browse Groceries',
  'wishlistTitle': 'Wishlist',
  'orderReviewTitle': 'Order Review',
  'subtotalLabel': 'Subtotal',
  'deliveryFeeLabel': 'Delivery Fee',
  'freeLabel': 'Free',
  'couponDiscountLabel': 'Coupon Discount',
  'orderTotalLabel': 'Order Total',
  'paymentMethodTitle': 'Payment Method',
  'changeLabel': 'Change',
  'selectPaymentTitle': 'Select Payment Method',
  'shippingAddressTitle': 'Shipping Address',
  'deliveryAddressTitle': 'Delivery Address',
  'manageLabel': 'Manage',
  'tapAddAddressHint': 'Tap Add to select a delivery address',
  'promoHint': 'Promo code (e.g. FRESH10)',
  'enterPromoTitle': 'Enter Promo Code',
  'enterPromoMessage': 'Try FRESH10, GROCERY50, or CARTIFY100.',
  'orderPlacedTitle': 'Order Placed!',
  'orderPlacedSubtitle':
      'Fresh groceries are being packed and will arrive soon.',
  'payLabel': 'Pay',
  'storeTitle': 'Store',
  'featuredBrandsTitle': 'Featured Brands',
  'youMightLikeTitle': 'You Might Like',
  'brandsTitle': 'Brands',
  'trustedBrandsTitle': 'Trusted Brands',
  'noBrandsText': 'No brands available',
  'noCategoriesText': 'No categories found',
  'noBannersText': 'No Banners Found',
  'defaultProductFallbackDescription':
      'Farm-fresh organic produce carefully packed for rapid doorstep delivery.',
  'paymentOptions': [
    {'id': 'gpay', 'name': 'Google Pay', 'image': TImage.googlePay},
    {'id': 'paytm', 'name': 'Paytm UPI', 'image': TImage.paytm},
    {'id': 'card', 'name': 'Visa / Card', 'image': TImage.visa},
    {'id': 'cod', 'name': 'Cash on Delivery', 'image': TImage.creditCard},
  ],
  'catalogSortOptions': [
    'Popularity',
    'Lower Price',
    'Higher Price',
    'Sale',
    'Name',
  ],
  'marqueeRows': [
    [
      {
        'label': 'Fresh Bananas',
        'imageUrl':
            'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'eco',
        'accentColor': '#EAB308',
      },
      {
        'label': 'Baby Care',
        'imageUrl':
            'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'child_care',
        'accentColor': '#06B6D4',
      },
      {
        'label': 'Toor Dal',
        'imageUrl':
            'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'rice_bowl',
        'accentColor': '#16A34A',
      },
      {
        'label': 'Red Apples',
        'imageUrl':
            'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'apple',
        'accentColor': '#DC2626',
      },
      {
        'label': 'Farm Eggs',
        'imageUrl':
            'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'egg',
        'accentColor': '#D97706',
      },
      {
        'label': 'Fresh Milk',
        'imageUrl':
            'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'local_drink',
        'accentColor': '#2563EB',
      },
    ],
    [
      {
        'label': 'Basmati Rice',
        'imageUrl':
            'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'grain',
        'accentColor': '#EA580C',
      },
      {
        'label': 'Berry Treats',
        'imageUrl':
            'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'favorite',
        'accentColor': '#E11D48',
      },
      {
        'label': 'Vanilla Tub',
        'imageUrl':
            'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'icecream',
        'accentColor': '#0284C7',
      },
      {
        'label': 'Cooking Oil',
        'imageUrl':
            'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'water_drop',
        'accentColor': '#CA8A04',
      },
      {
        'label': 'Artisan Bread',
        'imageUrl':
            'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'bakery_dining',
        'accentColor': '#B45309',
      },
      {
        'label': 'Mixed Nuts',
        'imageUrl':
            'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'spa',
        'accentColor': '#92400E',
      },
    ],
    [
      {
        'label': 'Broccoli',
        'imageUrl':
            'https://images.unsplash.com/photo-1584270354949-c26b0d5b4a0c?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'park',
        'accentColor': '#15803D',
      },
      {
        'label': 'Classic Coffee',
        'imageUrl':
            'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'coffee',
        'accentColor': '#78350F',
      },
      {
        'label': 'Kitchen Tools',
        'imageUrl':
            'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'kitchen',
        'accentColor': '#D97706',
      },
      {
        'label': 'Avocados',
        'imageUrl':
            'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'eco_outlined',
        'accentColor': '#166534',
      },
      {
        'label': 'Tomatoes',
        'imageUrl':
            'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'local_florist',
        'accentColor': '#DC2626',
      },
      {
        'label': 'Spices',
        'imageUrl':
            'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'soup_kitchen',
        'accentColor': '#C2410C',
      },
    ],
    [
      {
        'label': 'Green Tea',
        'imageUrl':
            'https://images.unsplash.com/photo-1564890369478-c89ca6d9cde9?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'emoji_food_beverage',
        'accentColor': '#059669',
      },
      {
        'label': 'Chilled Soda',
        'imageUrl':
            'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'local_bar',
        'accentColor': '#E11D48',
      },
      {
        'label': 'Cookies',
        'imageUrl':
            'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'cookie',
        'accentColor': '#B45309',
      },
      {
        'label': 'Corn Flakes',
        'imageUrl':
            'https://images.unsplash.com/photo-1521483451569-e33803c0330c?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'breakfast_dining',
        'accentColor': '#DC2626',
      },
      {
        'label': 'Crisp Chips',
        'imageUrl':
            'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'fastfood',
        'accentColor': '#EA580C',
      },
      {
        'label': 'Orange Juice',
        'imageUrl':
            'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=240&q=80&auto=format&fit=crop',
        'iconKey': 'local_cafe',
        'accentColor': '#F59E0B',
      },
    ],
  ],
};
