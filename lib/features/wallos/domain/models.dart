import 'package:wallos_mobile/core/theme/wallos_theme.dart';

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is bool) return value ? 1 : 0;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _asDouble(dynamic value, {double fallback = 0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  final raw = value?.toString().replaceAll(',', '.').trim() ?? '';
  return double.tryParse(raw) ?? fallback;
}

bool _asBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final raw = value?.toString().trim().toLowerCase() ?? '';
  if (raw == 'true' || raw == '1' || raw == 'yes') return true;
  if (raw == 'false' || raw == '0' || raw == 'no') return false;
  return fallback;
}

DateTime? _parseYmd(dynamic value) {
  final raw = value?.toString().trim() ?? '';
  if (raw.isEmpty) return null;
  final datePart = raw.split(' ').first.split('T').first;
  return DateTime.tryParse(datePart);
}

List<int> _asIntList(dynamic value) {
  if (value is List<dynamic>) {
    return value
        .map((dynamic e) => _asInt(e, fallback: -1))
        .where((int id) => id > 0)
        .toList();
  }
  return const <int>[];
}

List<String> _asStringList(dynamic value) {
  if (value is List<dynamic>) {
    return value
        .map((dynamic e) => e?.toString().trim() ?? '')
        .where((String s) => s.isNotEmpty)
        .toList();
  }
  return const <String>[];
}

String? resolveWallosAssetUrl(String baseUrl, String? relativeOrAbsolute) {
  final raw = relativeOrAbsolute?.trim() ?? '';
  if (raw.isEmpty) return null;
  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    return raw;
  }
  final cleanBase = baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
  final cleanPath = raw.startsWith('/') ? raw.substring(1) : raw;
  return '$cleanBase/$cleanPath';
}

DateTime computeNextPaymentDate({
  required DateTime startDate,
  required int cycle,
  required int frequency,
  DateTime? referenceToday,
}) {
  final start = DateTime(startDate.year, startDate.month, startDate.day);
  if (cycle == 5) return start;
  final now = referenceToday ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final safeFreq = frequency < 1 ? 1 : frequency;
  final anchorDay = start.day;

  var cursor = start;
  var guard = 0;
  do {
    switch (cycle) {
      case 1:
        cursor = cursor.add(Duration(days: safeFreq));
      case 2:
        cursor = cursor.add(Duration(days: 7 * safeFreq));
      case 4:
        final nextYear = cursor.year + safeFreq;
        final maxDay = DateTime(nextYear, cursor.month + 1, 0).day;
        cursor = DateTime(nextYear, cursor.month, anchorDay.clamp(1, maxDay));
      case 3:
      default:
        final totalMonths = cursor.year * 12 + (cursor.month - 1) + safeFreq;
        final nextYear = totalMonths ~/ 12;
        final nextMonth = (totalMonths % 12) + 1;
        final maxDay = DateTime(nextYear, nextMonth + 1, 0).day;
        cursor = DateTime(nextYear, nextMonth, anchorDay.clamp(1, maxDay));
    }
    guard++;
  } while (!cursor.isAfter(today) && guard < 1000);
  return cursor;
}

class WallosServerConfig {
  const WallosServerConfig({required this.baseUrl, required this.apiKey});

  final String baseUrl;
  final String apiKey;

  bool get isValid => baseUrl.trim().isNotEmpty && apiKey.trim().isNotEmpty;
}

class WallosUser {
  const WallosUser({
    required this.id,
    required this.username,
    required this.email,
    required this.mainCurrencyId,
    required this.avatar,
    required this.language,
    required this.budget,
  });

  final int id;
  final String username;
  final String email;
  final int mainCurrencyId;
  final String avatar;
  final String language;
  final double budget;

  factory WallosUser.fromJson(Map<String, dynamic> json) {
    return WallosUser(
      id: _asInt(json['id'], fallback: 1),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mainCurrencyId: _asInt(json['main_currency'], fallback: 1),
      avatar: json['avatar']?.toString() ?? '',
      language: json['language']?.toString() ?? 'en',
      budget: _asDouble(json['budget']),
    );
  }
}

class WallosSettings {
  const WallosSettings({
    this.darkTheme = 2,
    this.monthlyPrice = false,
    this.convertCurrency = false,
    this.removeBackground = false,
    this.colorTheme = 'blue',
    this.hideDisabled = false,
    this.disabledToBottom = false,
    this.showOriginalPrice = false,
    this.mobileNav = true,
    this.showSubscriptionProgress = false,
    this.weekStartsSunday = false,
    this.upcomingPaymentsLimit = 5,
    this.squareIcons = false,
    this.customColors,
    this.customCss = '',
  });

  final int darkTheme; // 0 = light, 1 = dark, 2 = automatic
  final bool monthlyPrice;
  final bool convertCurrency;
  final bool removeBackground;
  final String colorTheme;
  final bool hideDisabled;
  final bool disabledToBottom;
  final bool showOriginalPrice;
  final bool mobileNav;
  final bool showSubscriptionProgress;
  final bool weekStartsSunday;
  final int upcomingPaymentsLimit;
  final bool squareIcons;
  final WallosCustomColors? customColors;
  final String customCss;

  factory WallosSettings.fromJson(Map<String, dynamic> json) {
    final customRaw = json['custom_colors'];
    final customCssRaw = json['custom_css'];
    return WallosSettings(
      darkTheme: _asInt(json['dark_theme'], fallback: 2),
      monthlyPrice: _asBool(json['monthly_price']),
      convertCurrency: _asBool(json['convert_currency']),
      removeBackground: _asBool(json['remove_background']),
      colorTheme: (json['color_theme']?.toString().trim().isNotEmpty ?? false)
          ? json['color_theme'].toString().trim().toLowerCase()
          : 'blue',
      hideDisabled: _asBool(json['hide_disabled']),
      disabledToBottom: _asBool(json['disabled_to_bottom']),
      showOriginalPrice: _asBool(json['show_original_price']),
      mobileNav: _asBool(json['mobile_nav'], fallback: true),
      showSubscriptionProgress: _asBool(json['show_subscription_progress']),
      weekStartsSunday: _asBool(json['week_starts_sunday']),
      upcomingPaymentsLimit: _asInt(
        json['upcoming_payments_limit'],
        fallback: 5,
      ),
      squareIcons: _asBool(json['square_icons']),
      customColors: customRaw is Map<String, dynamic>
          ? WallosCustomColors.fromJson(customRaw)
          : null,
      customCss: customCssRaw is Map<String, dynamic>
          ? (customCssRaw['css']?.toString() ?? '')
          : '',
    );
  }

  WallosSettings copyWith({
    int? darkTheme,
    bool? monthlyPrice,
    bool? convertCurrency,
    bool? removeBackground,
    String? colorTheme,
    bool? hideDisabled,
    bool? disabledToBottom,
    bool? showOriginalPrice,
    bool? mobileNav,
    bool? showSubscriptionProgress,
    bool? weekStartsSunday,
    int? upcomingPaymentsLimit,
    bool? squareIcons,
    WallosCustomColors? customColors,
    String? customCss,
  }) {
    return WallosSettings(
      darkTheme: darkTheme ?? this.darkTheme,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      convertCurrency: convertCurrency ?? this.convertCurrency,
      removeBackground: removeBackground ?? this.removeBackground,
      colorTheme: colorTheme ?? this.colorTheme,
      hideDisabled: hideDisabled ?? this.hideDisabled,
      disabledToBottom: disabledToBottom ?? this.disabledToBottom,
      showOriginalPrice: showOriginalPrice ?? this.showOriginalPrice,
      mobileNav: mobileNav ?? this.mobileNav,
      showSubscriptionProgress:
          showSubscriptionProgress ?? this.showSubscriptionProgress,
      weekStartsSunday: weekStartsSunday ?? this.weekStartsSunday,
      upcomingPaymentsLimit:
          upcomingPaymentsLimit ?? this.upcomingPaymentsLimit,
      squareIcons: squareIcons ?? this.squareIcons,
      customColors: customColors ?? this.customColors,
      customCss: customCss ?? this.customCss,
    );
  }
}

class WallosFixerConfig {
  const WallosFixerConfig({
    required this.provider,
    required this.providerName,
    required this.hasApiKey,
  });

  final int
  provider; // 0: Fixer.io, 1: APILayer, 2: Frankfurter, 3: AllRatesToday
  final String providerName;
  final bool hasApiKey;

  factory WallosFixerConfig.fromJson(Map<String, dynamic> json) {
    final keyRaw = json['api_key']?.toString().trim() ?? '';
    return WallosFixerConfig(
      provider: _asInt(json['provider']),
      providerName: json['provider_name']?.toString() ?? 'Fixer.io',
      hasApiKey: keyRaw.isNotEmpty,
    );
  }
}

class WallosNotificationSummary {
  const WallosNotificationSummary({
    required this.days,
    required this.enabledChannels,
  });

  final int days;
  final List<String> enabledChannels;

  factory WallosNotificationSummary.fromJson(Map<String, dynamic> json) {
    const channelKeys = <(String, String)>[
      ('email_notifications', 'Email'),
      ('discord_notifications', 'Discord'),
      ('telegram_notifications', 'Telegram'),
      ('ntfy_notifications', 'ntfy'),
      ('gotify_notifications', 'Gotify'),
      ('pushover_notifications', 'Pushover'),
      ('webhook_notifications', 'Webhook'),
      ('mattermost_notifications', 'Mattermost'),
      ('serverchan_notifications', 'ServerChan'),
    ];
    final active = <String>[];
    for (final (String key, String label) in channelKeys) {
      final raw = json[key];
      if (raw is Map<String, dynamic> && _asBool(raw['enabled'])) {
        active.add(label);
      }
    }
    return WallosNotificationSummary(
      days: _asInt(json['days'], fallback: 1),
      enabledChannels: active,
    );
  }
}

class WallosAdminSettings {
  const WallosAdminSettings({
    required this.registrationsOpen,
    required this.maxUsers,
    required this.requireEmailVerification,
    required this.serverUrl,
    required this.loginDisabled,
    required this.updateNotification,
    required this.oidcOauthEnabled,
  });

  final bool registrationsOpen;
  final int maxUsers;
  final bool requireEmailVerification;
  final String serverUrl;
  final bool loginDisabled;
  final bool updateNotification;
  final bool oidcOauthEnabled;

  factory WallosAdminSettings.fromJson(Map<String, dynamic> json) {
    return WallosAdminSettings(
      registrationsOpen: _asBool(json['registrations_open']),
      maxUsers: _asInt(json['max_users'], fallback: 100),
      requireEmailVerification: _asBool(json['require_email_verification']),
      serverUrl: json['server_url']?.toString() ?? '',
      loginDisabled: _asBool(json['login_disabled']),
      updateNotification: _asBool(json['update_notification'], fallback: true),
      oidcOauthEnabled: _asBool(json['oidc_oauth_enabled']),
    );
  }

  WallosAdminSettings copyWith({
    bool? registrationsOpen,
    int? maxUsers,
    bool? requireEmailVerification,
    String? serverUrl,
    bool? loginDisabled,
    bool? updateNotification,
    bool? oidcOauthEnabled,
  }) {
    return WallosAdminSettings(
      registrationsOpen: registrationsOpen ?? this.registrationsOpen,
      maxUsers: maxUsers ?? this.maxUsers,
      requireEmailVerification:
          requireEmailVerification ?? this.requireEmailVerification,
      serverUrl: serverUrl ?? this.serverUrl,
      loginDisabled: loginDisabled ?? this.loginDisabled,
      updateNotification: updateNotification ?? this.updateNotification,
      oidcOauthEnabled: oidcOauthEnabled ?? this.oidcOauthEnabled,
    );
  }
}

class WallosCurrency {
  const WallosCurrency({
    required this.id,
    required this.name,
    required this.symbol,
    required this.code,
    required this.rate,
    this.inUse = false,
  });

  final int id;
  final String name;
  final String symbol;
  final String code;
  final double rate;
  final bool inUse;

  factory WallosCurrency.fromJson(Map<String, dynamic> json) {
    return WallosCurrency(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      symbol: json['symbol']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      rate: _asDouble(json['rate'], fallback: 1.0),
      inUse: _asBool(json['in_use']),
    );
  }
}

class WallosCategory {
  const WallosCategory({
    required this.id,
    required this.name,
    required this.order,
    this.inUse = false,
  });

  final int id;
  final String name;
  final int order;
  final bool inUse;

  factory WallosCategory.fromJson(Map<String, dynamic> json) {
    return WallosCategory(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      order: _asInt(json['order']),
      inUse: _asBool(json['in_use']),
    );
  }
}

class WallosPaymentMethod {
  const WallosPaymentMethod({
    required this.id,
    required this.name,
    required this.icon,
    required this.enabled,
    required this.order,
    this.inUse = false,
  });

  final int id;
  final String name;
  final String icon;
  final bool enabled;
  final int order;
  final bool inUse;

  factory WallosPaymentMethod.fromJson(Map<String, dynamic> json) {
    return WallosPaymentMethod(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString() ?? '',
      enabled: _asBool(json['enabled'], fallback: true),
      order: _asInt(json['order']),
      inUse: _asBool(json['in_use']),
    );
  }
}

class WallosHouseholdMember {
  const WallosHouseholdMember({
    required this.id,
    required this.name,
    this.email = '',
    this.inUse = false,
  });

  final int id;
  final String name;
  final String email;
  final bool inUse;

  factory WallosHouseholdMember.fromJson(Map<String, dynamic> json) {
    return WallosHouseholdMember(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      inUse: _asBool(json['in_use']),
    );
  }
}

class WallosMonthlyCost {
  const WallosMonthlyCost({
    required this.title,
    required this.monthlyCost,
    required this.localizedMonthlyCost,
    required this.currencyCode,
    required this.currencySymbol,
  });

  final String title;
  final double monthlyCost;
  final String localizedMonthlyCost;
  final String currencyCode;
  final String currencySymbol;

  factory WallosMonthlyCost.fromJson(Map<String, dynamic> json) {
    return WallosMonthlyCost(
      title: json['title']?.toString() ?? '',
      monthlyCost: _asDouble(json['monthly_cost']),
      localizedMonthlyCost: json['localized_monthly_cost']?.toString() ?? '',
      currencyCode: json['currency_code']?.toString() ?? '',
      currencySymbol: json['currency_symbol']?.toString() ?? '',
    );
  }
}

class WallosPeriodBudget {
  const WallosPeriodBudget({
    required this.periodBudget,
    required this.amountNeededThisPeriod,
    required this.amountNeededFullPeriod,
    required this.amountRemainingThisPeriod,
    required this.amountOverBudget,
    required this.isOverBudget,
    required this.useCustomPeriod,
    required this.periodLabel,
    required this.periodStart,
    required this.periodEnd,
    required this.currencyCode,
    required this.currencySymbol,
  });

  final double periodBudget;
  final double amountNeededThisPeriod;
  final double amountNeededFullPeriod;
  final double amountRemainingThisPeriod;
  final double amountOverBudget;
  final bool isOverBudget;
  final bool useCustomPeriod;
  final String periodLabel;
  final String periodStart;
  final String periodEnd;
  final String currencyCode;
  final String currencySymbol;

  factory WallosPeriodBudget.fromJson(Map<String, dynamic> json) {
    return WallosPeriodBudget(
      periodBudget: _asDouble(json['period_budget']),
      amountNeededThisPeriod: _asDouble(json['amount_needed_this_period']),
      amountNeededFullPeriod: _asDouble(json['amount_needed_full_period']),
      amountRemainingThisPeriod: _asDouble(
        json['amount_remaining_this_period'],
      ),
      amountOverBudget: _asDouble(json['amount_over_budget']),
      isOverBudget: _asBool(json['is_over_budget']),
      useCustomPeriod: _asBool(json['use_custom_period']),
      periodLabel: json['period_label']?.toString() ?? '',
      periodStart: json['period_start']?.toString() ?? '',
      periodEnd: json['period_end']?.toString() ?? '',
      currencyCode: json['currency_code']?.toString() ?? '',
      currencySymbol: json['currency_symbol']?.toString() ?? '',
    );
  }
}

class WallosSubscription {
  const WallosSubscription({
    required this.id,
    required this.name,
    required this.logo,
    required this.price,
    required this.currencyId,
    required this.cycle,
    required this.frequency,
    required this.autoRenew,
    required this.inactive,
    this.startDate,
    this.nextPayment,
    this.notes = '',
    this.paymentMethodId = 0,
    this.paymentMethodName = '',
    this.payerUserId = 0,
    this.payerUserIds = const <int>[],
    this.payerUserName = '',
    this.payerUserNames = const <String>[],
    this.categoryId = 0,
    this.categoryIds = const <int>[],
    this.categoryName = '',
    this.categoryNames = const <String>[],
    this.notify = false,
    this.notifyDaysBefore = 1,
    this.url = '',
    this.cancellationDate,
    this.paidAt,
    this.originalPrice,
    this.originalCurrencyId,
  });

  final int id;
  final String name;
  final String logo;
  final double price;
  final int currencyId;
  final DateTime? startDate;
  final DateTime? nextPayment;
  final int cycle; // 1: days, 2: weeks, 3: months, 4: years, 5: one-time
  final int frequency;
  final bool autoRenew;
  final String notes;
  final int paymentMethodId;
  final String paymentMethodName;
  final int payerUserId;
  final List<int> payerUserIds;
  final String payerUserName;
  final List<String> payerUserNames;
  final int categoryId;
  final List<int> categoryIds;
  final String categoryName;
  final List<String> categoryNames;
  final bool notify;
  final int notifyDaysBefore;
  final String url;
  final bool inactive;
  final DateTime? cancellationDate;
  final DateTime? paidAt;
  final double? originalPrice;
  final int? originalCurrencyId;

  bool get isOneTime => cycle == 5;

  int get cycleDays {
    final safeFreq = frequency < 1 ? 1 : frequency;
    return switch (cycle) {
      1 => 1 * safeFreq,
      2 => 7 * safeFreq,
      3 => 30 * safeFreq,
      4 => 365 * safeFreq,
      _ => 0,
    };
  }

  String billingCycleLabel({String lang = 'en'}) {
    final safeFreq = frequency < 1 ? 1 : frequency;
    if (lang == 'tr') {
      return switch (cycle) {
        1 => safeFreq == 1 ? 'Günlük' : '$safeFreq günde bir',
        2 => safeFreq == 1 ? 'Haftalık' : '$safeFreq haftada bir',
        3 => safeFreq == 1 ? 'Aylık' : '$safeFreq ayda bir',
        4 => safeFreq == 1 ? 'Yıllık' : '$safeFreq yılda bir',
        5 => 'Tek Seferlik',
        _ => 'Aylık',
      };
    }
    return switch (cycle) {
      1 => safeFreq == 1 ? 'Daily' : 'Every $safeFreq days',
      2 => safeFreq == 1 ? 'Weekly' : 'Every $safeFreq weeks',
      3 => safeFreq == 1 ? 'Monthly' : 'Every $safeFreq months',
      4 => safeFreq == 1 ? 'Yearly' : 'Every $safeFreq years',
      5 => 'One-time',
      _ => 'Monthly',
    };
  }

  String? resolvedLogoUrl(String baseUrl) {
    final clean = logo.trim();
    if (clean.isEmpty) return null;
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }
    if (clean.startsWith('images/')) {
      return resolveWallosAssetUrl(baseUrl, clean);
    }
    return resolveWallosAssetUrl(baseUrl, 'images/uploads/logos/$clean');
  }

  double? convertedPrice({
    required Map<int, WallosCurrency> currenciesById,
    required int mainCurrencyId,
    required bool convertCurrency,
  }) {
    if (!convertCurrency || currencyId == mainCurrencyId) {
      return price;
    }
    final source = currenciesById[currencyId];
    final target = currenciesById[mainCurrencyId];
    if (source == null || target == null || source.rate <= 0) {
      return price;
    }
    return price * (target.rate / source.rate);
  }

  double monthlyEquivalentPrice({
    required Map<int, WallosCurrency> currenciesById,
    required int mainCurrencyId,
    bool convertCurrency = true,
  }) {
    final effectivePrice =
        convertedPrice(
          currenciesById: currenciesById,
          mainCurrencyId: mainCurrencyId,
          convertCurrency: convertCurrency,
        ) ??
        price;
    final safeFreq = frequency < 1 ? 1 : frequency;
    return switch (cycle) {
      1 => effectivePrice * (30.0 / safeFreq),
      2 => effectivePrice * (4.33 / safeFreq),
      3 => effectivePrice / safeFreq,
      4 => effectivePrice / (12.0 * safeFreq),
      5 => 0,
      _ => effectivePrice / safeFreq,
    };
  }

  double progressPercent(DateTime now) {
    if (isOneTime || nextPayment == null) return 0;
    final days = cycleDays;
    if (days <= 0) return 0;

    final today = DateTime(now.year, now.month, now.day);
    final nextDay = DateTime(
      nextPayment!.year,
      nextPayment!.month,
      nextPayment!.day,
    );
    final diffDays = nextDay.difference(today).inDays;
    final cyclesBack = !today.isAfter(nextDay)
        ? ((diffDays / days).ceil()).clamp(1, 120)
        : 1;
    final lastPayment = nextDay.subtract(Duration(days: cyclesBack * days));
    final sinceLast = today.difference(lastPayment).inDays;
    return (sinceLast / days).clamp(0.0, 1.0);
  }

  bool isPaidThisCycle(DateTime now) {
    if (paidAt == null || isOneTime || nextPayment == null) return false;
    final days = cycleDays;
    if (days <= 0) return false;
    final today = DateTime(now.year, now.month, now.day);
    final nextDay = DateTime(
      nextPayment!.year,
      nextPayment!.month,
      nextPayment!.day,
    );
    final paidDay = DateTime(paidAt!.year, paidAt!.month, paidAt!.day);

    if (today.isAfter(nextDay)) {
      final cycleEnd = nextDay.add(Duration(days: days));
      return !paidDay.isBefore(nextDay) && !paidDay.isAfter(cycleEnd);
    }

    final diffDays = nextDay.difference(today).inDays;
    final cyclesBack = ((diffDays / days).ceil()).clamp(1, 120);
    final cycleStart = nextDay.subtract(Duration(days: cyclesBack * days));
    return !paidDay.isBefore(cycleStart) && !paidDay.isAfter(nextDay);
  }

  factory WallosSubscription.fromJson(Map<String, dynamic> json) {
    final catIds = _asIntList(json['category_ids']);
    final payerIds = _asIntList(json['payer_user_ids']);
    final catId = _asInt(json['category_id']);
    final payerId = _asInt(json['payer_user_id']);
    final origRaw = json['original_price'];

    return WallosSubscription(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      logo: json['logo']?.toString() ?? '',
      price: _asDouble(json['price']),
      currencyId: _asInt(json['currency_id'], fallback: 1),
      startDate: _parseYmd(json['start_date']),
      nextPayment: _parseYmd(json['next_payment']),
      cycle: _asInt(json['cycle'], fallback: 3),
      frequency: _asInt(json['frequency'], fallback: 1),
      autoRenew: _asBool(json['auto_renew'], fallback: true),
      notes: json['notes']?.toString() ?? '',
      paymentMethodId: _asInt(json['payment_method_id']),
      paymentMethodName: json['payment_method_name']?.toString() ?? '',
      payerUserId: payerId > 0
          ? payerId
          : (payerIds.isNotEmpty ? payerIds.first : 0),
      payerUserIds: payerIds.isNotEmpty
          ? payerIds
          : (payerId > 0 ? <int>[payerId] : const <int>[]),
      payerUserName: json['payer_user_name']?.toString() ?? '',
      payerUserNames: _asStringList(json['payer_user_names']),
      categoryId: catId > 0 ? catId : (catIds.isNotEmpty ? catIds.first : 0),
      categoryIds: catIds.isNotEmpty
          ? catIds
          : (catId > 0 ? <int>[catId] : const <int>[]),
      categoryName: json['category_name']?.toString() ?? '',
      categoryNames: _asStringList(json['category_names']),
      notify: _asBool(json['notify']),
      notifyDaysBefore: _asInt(json['notify_days_before'], fallback: 1),
      url: json['url']?.toString() ?? '',
      inactive: _asBool(json['inactive']),
      cancellationDate: _parseYmd(
        json['cancellation_date'] ?? json['cancelation_date'],
      ),
      paidAt: _parseYmd(json['paid_at']),
      originalPrice: origRaw == null ? null : _asDouble(origRaw),
      originalCurrencyId: json['original_currency_id'] == null
          ? null
          : _asInt(json['original_currency_id']),
    );
  }
}

class WallosSubscriptionDraft {
  const WallosSubscriptionDraft({
    required this.name,
    required this.price,
    required this.currencyId,
    required this.cycle,
    required this.frequency,
    required this.nextPayment,
    this.startDate,
    this.autoRenew = true,
    this.paymentMethodId,
    this.payerUserId,
    this.categoryId,
    this.notes = '',
    this.url = '',
    this.notify = false,
    this.notifyDaysBefore = 1,
    this.inactive = false,
    this.logoUrl,
    this.cancellationDate,
  });

  final String name;
  final double price;
  final int currencyId;
  final int cycle;
  final int frequency;
  final String nextPayment;
  final String? startDate;
  final bool autoRenew;
  final int? paymentMethodId;
  final int? payerUserId;
  final int? categoryId;
  final String notes;
  final String url;
  final bool notify;
  final int notifyDaysBefore;
  final bool inactive;
  final String? logoUrl;
  final String? cancellationDate;

  Map<String, String> toFormFields() {
    final fields = <String, String>{
      'name': name.trim(),
      'price': price.toStringAsFixed(2),
      'currency_id': currencyId.toString(),
      'cycle': cycle.toString(),
      'frequency': frequency.toString(),
      'next_payment': nextPayment,
      'auto_renew': autoRenew ? '1' : '0',
      'notes': notes.trim(),
      'url': url.trim(),
      'notify': notify ? '1' : '0',
      'notify_days_before': notifyDaysBefore.toString(),
      'inactive': inactive ? '1' : '0',
    };
    if (startDate != null && startDate!.isNotEmpty) {
      fields['start_date'] = startDate!;
    }
    if (cancellationDate != null && cancellationDate!.isNotEmpty) {
      fields['cancellation_date'] = cancellationDate!;
    }
    if (paymentMethodId != null && paymentMethodId! > 0) {
      fields['payment_method_id'] = paymentMethodId.toString();
    }
    if (payerUserId != null && payerUserId! > 0) {
      fields['payer_user_id'] = payerUserId.toString();
    }
    if (categoryId != null && categoryId! > 0) {
      fields['category_id'] = categoryId.toString();
    }
    if (logoUrl != null && logoUrl!.trim().isNotEmpty) {
      fields['logo_url'] = logoUrl!.trim();
    }
    return fields;
  }
}
