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

class WallosLoginOptions {
  const WallosLoginOptions({
    this.passwordLogin = true,
    this.ssoName,
    this.registration = false,
    this.passwordReset = false,
  });

  final bool passwordLogin;
  final String? ssoName;
  final bool registration;
  final bool passwordReset;

  factory WallosLoginOptions.fromJson(Map<String, dynamic> json) {
    final rawSso = json['sso_name']?.toString().trim();
    return WallosLoginOptions(
      passwordLogin: _asBool(json['password_login'], fallback: true),
      ssoName: (rawSso != null && rawSso.isNotEmpty) ? rawSso : null,
      registration: _asBool(json['registration']),
      passwordReset: _asBool(json['password_reset']),
    );
  }
}

class WallosLoginResult {
  const WallosLoginResult({required this.apiKey, required this.username});

  final String apiKey;
  final String username;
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
    this.firstname = '',
    this.lastname = '',
    this.totpEnabled = false,
  });

  final int id;
  final String username;
  final String email;
  final int mainCurrencyId;
  final String avatar;
  final String language;
  final double budget;
  final String firstname;
  final String lastname;
  final bool totpEnabled;

  bool get isAdmin => id == 1;

  String get displayName {
    final full = '$firstname $lastname'.trim();
    if (full.isNotEmpty) return full;
    return username;
  }

  factory WallosUser.fromJson(Map<String, dynamic> json) {
    return WallosUser(
      id: _asInt(json['id'], fallback: 1),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mainCurrencyId: _asInt(json['main_currency'], fallback: 1),
      avatar: json['avatar']?.toString() ?? '',
      language: json['language']?.toString() ?? 'en',
      budget: _asDouble(json['budget']),
      firstname: json['firstname']?.toString() ?? '',
      lastname: json['lastname']?.toString() ?? '',
      totpEnabled: _asBool(json['totp_enabled']),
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
    this.periodSummaryAtPeriodStart = false,
    this.channels = const <String, Map<String, dynamic>>{},
  });

  final int days;
  final List<String> enabledChannels;
  final bool periodSummaryAtPeriodStart;
  final Map<String, Map<String, dynamic>> channels;

  bool isChannelEnabled(String channel) {
    final map = channels[channel];
    if (map == null) return false;
    return _asBool(map['enabled']);
  }

  Map<String, dynamic> channelMap(String channel) =>
      channels[channel] ?? const <String, dynamic>{};

  static const List<(String, String, String)> channelRegistry =
      <(String, String, String)>[
        ('email', 'email_notifications', 'Email'),
        ('discord', 'discord_notifications', 'Discord'),
        ('telegram', 'telegram_notifications', 'Telegram'),
        ('ntfy', 'ntfy_notifications', 'ntfy'),
        ('gotify', 'gotify_notifications', 'Gotify'),
        ('pushover', 'pushover_notifications', 'Pushover'),
        ('webhook', 'webhook_notifications', 'Webhook'),
        ('mattermost', 'mattermost_notifications', 'Mattermost'),
        ('pushplus', 'pushplus_notifications', 'PushPlus'),
        ('serverchan', 'serverchan_notifications', 'ServerChan'),
        ('push', 'push_notifications', 'Push'),
      ];

  factory WallosNotificationSummary.fromJson(Map<String, dynamic> json) {
    final active = <String>[];
    final parsedChannels = <String, Map<String, dynamic>>{};
    for (final (String shortKey, String jsonKey, String label)
        in channelRegistry) {
      final raw = json[jsonKey];
      if (raw is Map<String, dynamic>) {
        final copy = Map<String, dynamic>.from(raw);
        parsedChannels[shortKey] = copy;
        if (_asBool(raw['enabled'])) {
          active.add(label);
        }
      }
    }
    return WallosNotificationSummary(
      days: _asInt(json['days'], fallback: 1),
      enabledChannels: active,
      periodSummaryAtPeriodStart: _asBool(
        json['period_summary_at_period_start'],
      ),
      channels: parsedChannels,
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
    this.smtpAddress = '',
    this.smtpPort = 587,
    this.smtpUsername = '',
    this.smtpPasswordSet = false,
    this.fromEmail = '',
    this.encryption = 'none',
    this.latestVersion = '',
    this.localWebhookAllowlist = '',
    this.allowStandardUsersLocalWebhooks = false,
    this.telegramBotTokenSet = false,
    this.ntfyServer = '',
    this.ntfyHeadersSet = false,
    this.gotifyServer = '',
    this.pushoverTokenSet = false,
    this.managedFields = const <String, String>{},
    this.currentVersion = '',
    this.unusedLogos = 0,
    this.notes = const <String>[],
  });

  final bool registrationsOpen;
  final int maxUsers;
  final bool requireEmailVerification;
  final String serverUrl;
  final bool loginDisabled;
  final bool updateNotification;
  final bool oidcOauthEnabled;
  final String smtpAddress;
  final int smtpPort;
  final String smtpUsername;
  final bool smtpPasswordSet;
  final String fromEmail;
  final String encryption;
  final String latestVersion;
  final String localWebhookAllowlist;
  final bool allowStandardUsersLocalWebhooks;
  final bool telegramBotTokenSet;
  final String ntfyServer;
  final bool ntfyHeadersSet;
  final String gotifyServer;
  final bool pushoverTokenSet;
  final Map<String, String> managedFields;
  final String currentVersion;
  final int unusedLogos;
  final List<String> notes;

  bool isManaged(String field) => managedFields.containsKey(field);

  String? managedBy(String field) => managedFields[field];

  factory WallosAdminSettings.fromJson(
    Map<String, dynamic> json, {
    Map<String, String> managedFields = const <String, String>{},
    String currentVersion = '',
    int unusedLogos = 0,
    List<String> notes = const <String>[],
  }) {
    final smtpPass = json['smtp_password']?.toString().trim() ?? '';
    final tgToken = json['telegram_bot_token']?.toString().trim() ?? '';
    final ntfyHdr = json['ntfy_headers']?.toString().trim() ?? '';
    final pushToken = json['pushover_token']?.toString().trim() ?? '';
    final encRaw = (json['encryption']?.toString().trim().toLowerCase() ?? '');
    final enc = (encRaw == 'tls' || encRaw == 'ssl') ? encRaw : 'none';
    return WallosAdminSettings(
      registrationsOpen: _asBool(json['registrations_open']),
      maxUsers: _asInt(json['max_users'], fallback: 100),
      requireEmailVerification: _asBool(json['require_email_verification']),
      serverUrl: json['server_url']?.toString() ?? '',
      loginDisabled: _asBool(json['login_disabled']),
      updateNotification: _asBool(json['update_notification'], fallback: true),
      oidcOauthEnabled: _asBool(json['oidc_oauth_enabled']),
      smtpAddress: json['smtp_address']?.toString() ?? '',
      smtpPort: _asInt(json['smtp_port'], fallback: 587),
      smtpUsername: json['smtp_username']?.toString() ?? '',
      smtpPasswordSet: smtpPass.isNotEmpty,
      fromEmail: json['from_email']?.toString() ?? '',
      encryption: enc,
      latestVersion: json['latest_version']?.toString() ?? '',
      localWebhookAllowlist:
          json['local_webhook_notifications_allowlist']?.toString() ?? '',
      allowStandardUsersLocalWebhooks: _asBool(
        json['allow_standard_users_local_webhooks'],
      ),
      telegramBotTokenSet: tgToken.isNotEmpty,
      ntfyServer: json['ntfy_server']?.toString() ?? '',
      ntfyHeadersSet: ntfyHdr.isNotEmpty,
      gotifyServer: json['gotify_server']?.toString() ?? '',
      pushoverTokenSet: pushToken.isNotEmpty,
      managedFields: managedFields,
      currentVersion: currentVersion,
      unusedLogos: unusedLogos,
      notes: notes,
    );
  }

  factory WallosAdminSettings.fromApiResponse(Map<String, dynamic> data) {
    final raw = data['admin_settings'];
    final settingsMap = raw is Map<String, dynamic>
        ? raw
        : const <String, dynamic>{};
    final managedRaw = data['managed_fields'];
    final managed = <String, String>{};
    if (managedRaw is Map) {
      for (final entry in managedRaw.entries) {
        final key = entry.key.toString();
        final val = entry.value?.toString() ?? '';
        if (key.isNotEmpty && val.isNotEmpty) {
          managed[key] = val;
        }
      }
    }
    return WallosAdminSettings.fromJson(
      settingsMap,
      managedFields: managed,
      currentVersion: data['current_version']?.toString() ?? '',
      unusedLogos: _asInt(data['unused_logos']),
      notes: _asStringList(data['notes']),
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
    String? smtpAddress,
    int? smtpPort,
    String? smtpUsername,
    bool? smtpPasswordSet,
    String? fromEmail,
    String? encryption,
    String? latestVersion,
    String? localWebhookAllowlist,
    bool? allowStandardUsersLocalWebhooks,
    bool? telegramBotTokenSet,
    String? ntfyServer,
    bool? ntfyHeadersSet,
    String? gotifyServer,
    bool? pushoverTokenSet,
    Map<String, String>? managedFields,
    String? currentVersion,
    int? unusedLogos,
    List<String>? notes,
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
      smtpAddress: smtpAddress ?? this.smtpAddress,
      smtpPort: smtpPort ?? this.smtpPort,
      smtpUsername: smtpUsername ?? this.smtpUsername,
      smtpPasswordSet: smtpPasswordSet ?? this.smtpPasswordSet,
      fromEmail: fromEmail ?? this.fromEmail,
      encryption: encryption ?? this.encryption,
      latestVersion: latestVersion ?? this.latestVersion,
      localWebhookAllowlist:
          localWebhookAllowlist ?? this.localWebhookAllowlist,
      allowStandardUsersLocalWebhooks:
          allowStandardUsersLocalWebhooks ??
          this.allowStandardUsersLocalWebhooks,
      telegramBotTokenSet: telegramBotTokenSet ?? this.telegramBotTokenSet,
      ntfyServer: ntfyServer ?? this.ntfyServer,
      ntfyHeadersSet: ntfyHeadersSet ?? this.ntfyHeadersSet,
      gotifyServer: gotifyServer ?? this.gotifyServer,
      pushoverTokenSet: pushoverTokenSet ?? this.pushoverTokenSet,
      managedFields: managedFields ?? this.managedFields,
      currentVersion: currentVersion ?? this.currentVersion,
      unusedLogos: unusedLogos ?? this.unusedLogos,
      notes: notes ?? this.notes,
    );
  }
}

class WallosAdminUser {
  const WallosAdminUser({
    required this.id,
    required this.username,
    required this.email,
  });

  final int id;
  final String username;
  final String email;

  bool get isAdmin => id == 1;

  factory WallosAdminUser.fromJson(Map<String, dynamic> json) {
    return WallosAdminUser(
      id: _asInt(json['id']),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class WallosOidcSettings {
  const WallosOidcSettings({
    this.enabled = false,
    this.name = '',
    this.clientId = '',
    this.clientSecretSet = false,
    this.clientSecret = '',
    this.authorizationUrl = '',
    this.tokenUrl = '',
    this.userInfoUrl = '',
    this.redirectUrl = '',
    this.logoutUrl = '',
    this.userIdentifierField = 'sub',
    this.scopes = 'openid email profile',
    this.authStyle = 'auto',
    this.autoCreateUser = false,
    this.passwordLoginDisabled = false,
    this.requireEmailVerified = false,
    this.managedFields = const <String, String>{},
  });

  final bool enabled;
  final String name;
  final String clientId;
  final bool clientSecretSet;
  final String clientSecret;
  final String authorizationUrl;
  final String tokenUrl;
  final String userInfoUrl;
  final String redirectUrl;
  final String logoutUrl;
  final String userIdentifierField;
  final String scopes;
  final String authStyle;
  final bool autoCreateUser;
  final bool passwordLoginDisabled;
  final bool requireEmailVerified;
  final Map<String, String> managedFields;

  bool isManaged(String field) => managedFields.containsKey(field);

  factory WallosOidcSettings.fromApiResponse(Map<String, dynamic> data) {
    final raw = data['oidc_settings'];
    final map = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
    final managedRaw = data['managed_fields'];
    final managed = <String, String>{};
    if (managedRaw is Map) {
      for (final entry in managedRaw.entries) {
        final key = entry.key.toString();
        final val = entry.value?.toString() ?? '';
        if (key.isNotEmpty && val.isNotEmpty) {
          managed[key] = val;
        }
      }
    }
    final rawSecret = map['client_secret']?.toString().trim() ?? '';
    final rawAuthStyle = (map['auth_style']?.toString().trim() ?? '');
    final authStyle = (rawAuthStyle == 'header' || rawAuthStyle == 'params')
        ? rawAuthStyle
        : 'auto';
    return WallosOidcSettings(
      enabled: _asBool(data['oidc_enabled']),
      name: map['name']?.toString() ?? '',
      clientId: map['client_id']?.toString() ?? '',
      clientSecretSet: rawSecret.isNotEmpty,
      clientSecret: rawSecret == '********' ? '' : rawSecret,
      authorizationUrl: map['authorization_url']?.toString() ?? '',
      tokenUrl: map['token_url']?.toString() ?? '',
      userInfoUrl: map['user_info_url']?.toString() ?? '',
      redirectUrl: map['redirect_url']?.toString() ?? '',
      logoutUrl: map['logout_url']?.toString() ?? '',
      userIdentifierField:
          (map['user_identifier_field']?.toString().trim().isNotEmpty ?? false)
          ? map['user_identifier_field'].toString().trim()
          : 'sub',
      scopes: (map['scopes']?.toString().trim().isNotEmpty ?? false)
          ? map['scopes'].toString().trim()
          : 'openid email profile',
      authStyle: authStyle,
      autoCreateUser: _asBool(map['auto_create_user']),
      passwordLoginDisabled: _asBool(map['password_login_disabled']),
      requireEmailVerified: _asBool(map['require_email_verified']),
      managedFields: managed,
    );
  }
}

class WallosFolder {
  const WallosFolder({
    required this.id,
    required this.name,
    this.color = '#657ff1',
    this.order = 0,
    this.count = 0,
  });

  final int id;
  final String name;
  final String color;
  final int order;
  final int count;

  factory WallosFolder.fromJson(Map<String, dynamic> json) {
    final rawColor = json['color']?.toString().trim() ?? '';
    return WallosFolder(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      color: rawColor.isNotEmpty ? rawColor : '#657ff1',
      order: _asInt(json['order']),
      count: _asInt(json['count']),
    );
  }
}

class WallosAiProvider {
  const WallosAiProvider({
    this.id = 0,
    this.type = 'chatgpt',
    this.model = '',
    this.url = '',
    this.enabled = false,
    this.runSchedule = 'manual',
    this.selected = false,
    this.hasApiKey = false,
    this.lastSuccessfulRun = '',
  });

  final int id;
  final String type;
  final String model;
  final String url;
  final bool enabled;
  final String runSchedule;
  final bool selected;
  final bool hasApiKey;
  final String lastSuccessfulRun;

  factory WallosAiProvider.fromJson(Map<String, dynamic> json) {
    final key = json['api_key']?.toString().trim() ?? '';
    return WallosAiProvider(
      id: _asInt(json['id']),
      type: (json['type']?.toString().trim().isNotEmpty ?? false)
          ? json['type'].toString().trim()
          : 'chatgpt',
      model: json['model']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      enabled: _asBool(json['enabled']),
      runSchedule: (json['run_schedule']?.toString().trim().isNotEmpty ?? false)
          ? json['run_schedule'].toString().trim()
          : 'manual',
      selected: _asBool(json['selected']),
      hasApiKey: key.isNotEmpty,
      lastSuccessfulRun: json['last_successful_run']?.toString() ?? '',
    );
  }
}

class WallosAiRecommendation {
  const WallosAiRecommendation({
    required this.id,
    required this.title,
    required this.description,
    this.savings = '',
  });

  final int id;
  final String title;
  final String description;
  final String savings;

  factory WallosAiRecommendation.fromJson(Map<String, dynamic> json) {
    return WallosAiRecommendation(
      id: _asInt(json['id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      savings: json['savings']?.toString() ?? '',
    );
  }
}

class WallosAiState {
  const WallosAiState({
    this.providers = const <WallosAiProvider>[],
    this.recommendations = const <WallosAiRecommendation>[],
  });

  final List<WallosAiProvider> providers;
  final List<WallosAiRecommendation> recommendations;

  bool get isEnabled => providers.any((WallosAiProvider p) => p.enabled);

  String get runSchedule {
    for (final p in providers) {
      if (p.runSchedule.isNotEmpty) return p.runSchedule;
    }
    return 'manual';
  }

  factory WallosAiState.fromApiResponse(Map<String, dynamic> data) {
    final provRaw = data['providers'];
    final recRaw = data['recommendations'];
    return WallosAiState(
      providers: provRaw is List<dynamic>
          ? provRaw
                .whereType<Map<String, dynamic>>()
                .map(WallosAiProvider.fromJson)
                .toList()
          : const <WallosAiProvider>[],
      recommendations: recRaw is List<dynamic>
          ? recRaw
                .whereType<Map<String, dynamic>>()
                .map(WallosAiRecommendation.fromJson)
                .toList()
          : const <WallosAiRecommendation>[],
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
    this.budgetPeriodType = 'monthly',
    this.budgetPeriodAnchorDate = '',
    this.budgetPeriodSecondDay = 15,
    this.referenceDate = '',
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
  final String budgetPeriodType;
  final String budgetPeriodAnchorDate;
  final int budgetPeriodSecondDay;
  final String referenceDate;

  factory WallosPeriodBudget.fromJson(Map<String, dynamic> json) {
    final rawType = json['budget_period_type']?.toString().trim() ?? '';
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
      budgetPeriodType: rawType.isNotEmpty ? rawType : 'monthly',
      budgetPeriodAnchorDate:
          json['budget_period_anchor_date']?.toString() ?? '',
      budgetPeriodSecondDay: _asInt(
        json['budget_period_second_day'],
        fallback: 15,
      ),
      referenceDate: json['reference_date']?.toString() ?? '',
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
    this.folderId,
    this.replacementSubscriptionId,
    this.logoVariant = '',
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
  final int? folderId;
  final int? replacementSubscriptionId;
  final String logoVariant;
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
      folderId: json['folder_id'] == null
          ? null
          : (_asInt(json['folder_id']) > 0 ? _asInt(json['folder_id']) : null),
      replacementSubscriptionId: json['replacement_subscription_id'] == null
          ? null
          : (_asInt(json['replacement_subscription_id']) > 0
                ? _asInt(json['replacement_subscription_id'])
                : null),
      logoVariant: json['logo_variant']?.toString() ?? '',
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
    this.payerUserIds = const <int>[],
    this.categoryId,
    this.categoryIds = const <int>[],
    this.folderId,
    this.includeFolderId = false,
    this.replacementSubscriptionId,
    this.notes = '',
    this.url = '',
    this.notify = false,
    this.notifyDaysBefore = 1,
    this.inactive = false,
    this.logoUrl,
    this.removeLogo = false,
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
  final List<int> payerUserIds;
  final int? categoryId;
  final List<int> categoryIds;
  final int? folderId;
  final bool includeFolderId;
  final int? replacementSubscriptionId;
  final String notes;
  final String url;
  final bool notify;
  final int notifyDaysBefore;
  final bool inactive;
  final String? logoUrl;
  final bool removeLogo;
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
    if (payerUserIds.isNotEmpty) {
      fields['payer_user_id'] = payerUserIds.join(',');
    } else if (payerUserId != null && payerUserId! > 0) {
      fields['payer_user_id'] = payerUserId.toString();
    }
    if (categoryIds.isNotEmpty) {
      fields['category_id'] = categoryIds.join(',');
    } else if (categoryId != null && categoryId! > 0) {
      fields['category_id'] = categoryId.toString();
    }
    if (folderId != null && folderId! > 0) {
      fields['folder_id'] = folderId.toString();
    } else if (includeFolderId) {
      fields['folder_id'] = '';
    }
    if (replacementSubscriptionId != null && replacementSubscriptionId! > 0) {
      fields['replacement_subscription_id'] = replacementSubscriptionId
          .toString();
    }
    if (logoUrl != null && logoUrl!.trim().isNotEmpty) {
      fields['logo_url'] = logoUrl!.trim();
    } else if (removeLogo) {
      fields['remove_logo'] = '1';
    }
    return fields;
  }
}
