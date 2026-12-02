import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/connection_store.dart';
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

typedef WallosClientFactory =
    WallosApiClient Function(WallosServerConfig config);

class WallosCalendarOccurrence {
  const WallosCalendarOccurrence({
    required this.subscription,
    required this.date,
    required this.convertedAmount,
  });

  final WallosSubscription subscription;
  final DateTime date;
  final double convertedAmount;
}

class WallosController extends ChangeNotifier {
  WallosController({
    ConnectionStore? store,
    WallosClientFactory? clientFactory,
    WallosIconSearchService? iconSearchService,
  }) : _store = store ?? SecureConnectionStore(),
       _clientFactory =
           clientFactory ??
           ((WallosServerConfig cfg) => WallosApiClient(config: cfg)),
       iconSearchService = iconSearchService ?? WallosIconSearchService(),
       _ownsIconService = iconSearchService == null;

  final ConnectionStore _store;
  final WallosClientFactory _clientFactory;
  final WallosIconSearchService iconSearchService;
  final bool _ownsIconService;

  WallosApiClient? _client;
  WallosServerConfig? serverConfig;
  String serverVersion = '';
  WallosUser? user;
  WallosSettings settings = const WallosSettings();
  ThemeMode themeMode = ThemeMode.system;
  String languageCode = 'en';

  AppStrings get l10n => AppStrings.of(languageCode);

  List<WallosCurrency> currencies = const <WallosCurrency>[];
  List<WallosCategory> categories = const <WallosCategory>[];
  List<WallosPaymentMethod> paymentMethods = const <WallosPaymentMethod>[];
  List<WallosHouseholdMember> household = const <WallosHouseholdMember>[];
  List<WallosSubscription> subscriptions = const <WallosSubscription>[];
  WallosMonthlyCost? currentMonthlyCost;
  WallosPeriodBudget? periodBudget;
  WallosFixerConfig? fixerConfig;
  WallosNotificationSummary? notificationSummary;
  WallosAdminSettings? adminSettings;
  IconSearchSource preferredIconSource = IconSearchSource.all;

  bool isInitializing = true;
  bool isConnecting = false;
  bool isRefreshing = false;
  bool isMutating = false;
  String? errorMessage;

  // Subscription list filters (mirrors Wallos subscriptions.php toolbar)
  String searchQuery = '';
  String sortBy = 'next_payment';
  int? filterState; // null: all, 0: active, 1: inactive
  int? filterCategoryId;
  int? filterPaymentMethodId;
  int? filterMemberId;

  bool get isConnected => serverConfig != null && user != null;

  Map<int, WallosCurrency> get currenciesById => <int, WallosCurrency>{
    for (final c in currencies) c.id: c,
  };

  Map<int, WallosCategory> get categoriesById => <int, WallosCategory>{
    for (final c in categories) c.id: c,
  };

  Map<int, WallosPaymentMethod> get paymentMethodsById =>
      <int, WallosPaymentMethod>{for (final pm in paymentMethods) pm.id: pm};

  Map<int, WallosHouseholdMember> get householdById =>
      <int, WallosHouseholdMember>{for (final m in household) m.id: m};

  int get mainCurrencyId =>
      user?.mainCurrencyId ?? (currencies.isNotEmpty ? currencies.first.id : 1);

  WallosCurrency? get mainCurrency => currenciesById[mainCurrencyId];

  Future<void> initialize() async {
    isInitializing = true;
    notifyListeners();
    try {
      themeMode = await _store.loadThemeMode();
      languageCode = await _store.loadLanguageCode();
      final saved = await _store.loadConfig();
      if (saved != null && saved.isValid) {
        serverConfig = WallosServerConfig(
          baseUrl: WallosApiClient.normalizeBaseUrl(saved.baseUrl),
          apiKey: saved.apiKey.trim(),
        );
        _resetClient();
        try {
          await refreshAll();
        } catch (e) {
          errorMessage = WallosApiClient.sanitizeErrorMessage(
            e,
            lang: languageCode,
          );
        }
      }
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> connect({
    required String baseUrl,
    required String apiKey,
  }) async {
    isConnecting = true;
    errorMessage = null;
    notifyListeners();
    try {
      final normalizedUrl = WallosApiClient.normalizeBaseUrl(baseUrl);
      final cleanKey = apiKey.trim();
      if (cleanKey.isEmpty) {
        throw WallosApiException(l10n.apiKeyEmptyError);
      }
      final nextConfig = WallosServerConfig(
        baseUrl: normalizedUrl,
        apiKey: cleanKey,
      );
      serverConfig = nextConfig;
      _resetClient();
      await refreshAll();
      await _store.saveConfig(nextConfig);
      return true;
    } catch (e) {
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      serverConfig = null;
      _client?.close();
      _client = null;
      user = null;
      return false;
    } finally {
      isConnecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    _client?.close();
    _client = null;
    serverConfig = null;
    serverVersion = '';
    user = null;
    settings = const WallosSettings();
    currencies = const <WallosCurrency>[];
    categories = const <WallosCategory>[];
    paymentMethods = const <WallosPaymentMethod>[];
    household = const <WallosHouseholdMember>[];
    subscriptions = const <WallosSubscription>[];
    currentMonthlyCost = null;
    periodBudget = null;
    fixerConfig = null;
    notificationSummary = null;
    adminSettings = null;
    errorMessage = null;
    resetFilters();
    await _store.clearConfig();
    notifyListeners();
  }

  Future<void> refreshAll() async {
    final client = _client;
    if (client == null) return;
    isRefreshing = true;
    errorMessage = null;
    notifyListeners();
    try {
      final now = DateTime.now();

      // Fetch in small batches so Docker PHP-FPM / Nginx won't drop sockets.
      final core = await Future.wait<dynamic>(<Future<dynamic>>[
        client.getVersion(),
        client.getUser(),
        client.getSettings(),
      ]);
      serverVersion = core[0] as String;
      user = core[1] as WallosUser;
      settings = core[2] as WallosSettings;

      final metaA = await Future.wait<dynamic>(<Future<dynamic>>[
        client.getCurrencies(),
        client.getCategories(),
      ]);
      currencies = metaA[0] as List<WallosCurrency>;
      categories = metaA[1] as List<WallosCategory>;

      final metaB = await Future.wait<dynamic>(<Future<dynamic>>[
        client.getPaymentMethods(),
        client.getHousehold(),
      ]);
      paymentMethods = metaB[0] as List<WallosPaymentMethod>;
      household = metaB[1] as List<WallosHouseholdMember>;

      final subsAndCost = await Future.wait<dynamic>(<Future<dynamic>>[
        client.getSubscriptions(
          sort: sortBy,
          disabledToBottom: settings.disabledToBottom,
          convertCurrency: settings.convertCurrency,
        ),
        client.getMonthlyCost(now.month, now.year),
      ]);
      subscriptions = subsAndCost[0] as List<WallosSubscription>;
      currentMonthlyCost = subsAndCost[1] as WallosMonthlyCost;

      periodBudget = await _safeOptional(client.getPeriodBudget);
      fixerConfig = await _safeOptional(client.getFixer);
      notificationSummary = await _safeOptional(client.getNotificationSettings);
      adminSettings = await _safeOptional(client.getAdminSettings);
    } catch (e) {
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      rethrow;
    } finally {
      isRefreshing = false;
      notifyListeners();
    }
  }

  Future<T?> _safeOptional<T>(Future<T?> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return null;
    }
  }

  void _resetClient() {
    _client?.close();
    final cfg = serverConfig;
    if (cfg != null) {
      _client = _clientFactory(cfg);
    }
  }

  Future<void> setThemeMode(
    ThemeMode mode, {
    bool syncWithServer = true,
  }) async {
    themeMode = mode;
    notifyListeners();
    await _store.saveThemeMode(mode);

    final darkCode = switch (mode) {
      ThemeMode.light => '0',
      ThemeMode.dark => '1',
      ThemeMode.system => '2',
    };
    settings = settings.copyWith(darkTheme: int.parse(darkCode));
    if (syncWithServer && _client != null) {
      try {
        await _client!.updateSettings(<String, String>{'dark_theme': darkCode});
      } catch (_) {
        // Keep local theme even if server rejects optional sync.
      }
    }
  }

  Future<void> setLanguageCode(String code) async {
    final normalized = code == 'tr' ? 'tr' : 'en';
    if (languageCode == normalized) return;
    languageCode = normalized;
    notifyListeners();
    await _store.saveLanguageCode(normalized);
  }

  Future<void> toggleLightDark() async {
    final next = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> updateColorTheme(String themeKey) async {
    final prev = settings.colorTheme;
    settings = settings.copyWith(colorTheme: themeKey);
    notifyListeners();
    final client = _client;
    if (client == null) return;
    try {
      await client.updateSettings(<String, String>{'color_theme': themeKey});
    } catch (e) {
      settings = settings.copyWith(colorTheme: prev);
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      notifyListeners();
    }
  }

  Future<void> updateBooleanSetting(String key, bool value) async {
    final prev = settings;
    settings = switch (key) {
      'monthly_price' => settings.copyWith(monthlyPrice: value),
      'convert_currency' => settings.copyWith(convertCurrency: value),
      'show_original_price' => settings.copyWith(showOriginalPrice: value),
      'show_subscription_progress' => settings.copyWith(
        showSubscriptionProgress: value,
      ),
      'hide_disabled' => settings.copyWith(hideDisabled: value),
      'disabled_to_bottom' => settings.copyWith(disabledToBottom: value),
      'week_starts_sunday' => settings.copyWith(weekStartsSunday: value),
      'square_icons' => settings.copyWith(squareIcons: value),
      'remove_background' => settings.copyWith(removeBackground: value),
      'mobile_nav' => settings.copyWith(mobileNav: value),
      _ => settings,
    };
    notifyListeners();

    final client = _client;
    if (client == null) return;
    try {
      await client.updateSettings(<String, String>{key: value ? '1' : '0'});
      if (key == 'convert_currency' || key == 'disabled_to_bottom') {
        await refreshAll();
      }
    } catch (e) {
      settings = prev;
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      notifyListeners();
    }
  }

  void setPreferredIconSource(IconSearchSource source) {
    preferredIconSource = source;
    notifyListeners();
  }

  Future<void> updateUpcomingPaymentsLimit(int limit) async {
    final prev = settings;
    settings = settings.copyWith(upcomingPaymentsLimit: limit);
    notifyListeners();
    final client = _client;
    if (client == null) return;
    try {
      await client.updateSettings(<String, String>{
        'upcoming_payments_limit': limit.toString(),
      });
    } catch (e) {
      settings = prev;
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      notifyListeners();
    }
  }

  Future<void> updateCustomColors({
    required String mainHex,
    required String accentHex,
    required String hoverHex,
  }) async {
    final prev = settings;
    settings = settings.copyWith(
      colorTheme: 'custom',
      customColors: WallosCustomColors(
        mainColor: mainHex,
        accentColor: accentHex,
        hoverColor: hoverHex,
      ),
    );
    notifyListeners();
    final client = _client;
    if (client == null) return;
    try {
      await client.updateSettings(<String, String>{
        'color_theme': 'custom',
        'main_color': mainHex.trim(),
        'accent_color': accentHex.trim(),
        'hover_color': hoverHex.trim(),
      });
    } catch (e) {
      settings = prev;
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      notifyListeners();
    }
  }

  Future<void> updateCustomCss(String css) async {
    final prev = settings;
    settings = settings.copyWith(customCss: css);
    notifyListeners();
    final client = _client;
    if (client == null) return;
    try {
      await client.updateSettings(<String, String>{'css': css});
    } catch (e) {
      settings = prev;
      errorMessage = WallosApiClient.sanitizeErrorMessage(
        e,
        lang: languageCode,
      );
      notifyListeners();
    }
  }

  Future<void> updateBudget({
    double? monthlyBudget,
    double? periodBudget,
    String? budgetPeriodType,
    String? budgetPeriodAnchorDate,
  }) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.setBudget(
        monthlyBudget: monthlyBudget,
        periodBudget: periodBudget,
        budgetPeriodType: budgetPeriodType,
        budgetPeriodAnchorDate: budgetPeriodAnchorDate,
      );
      await refreshAll();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> saveFixer({required int provider, String? apiKey}) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.setFixer(provider: provider, apiKey: apiKey);
      fixerConfig = await client.getFixer();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> addCurrency({
    required String name,
    required String symbol,
    required String code,
    double rate = 1.0,
  }) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.addCurrency(
        name: name,
        symbol: symbol,
        code: code,
        rate: rate,
      );
      currencies = await client.getCurrencies();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteCurrency(int id) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.deleteCurrency(id);
      currencies = await client.getCurrencies();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> addPaymentMethod({
    required String name,
    String? iconUrl,
    bool enabled = true,
  }) async {
    final client = _client;
    if (client == null || name.trim().isEmpty) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.addPaymentMethod(
        name: name,
        iconUrl: iconUrl,
        enabled: enabled,
      );
      paymentMethods = await client.getPaymentMethods();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> togglePaymentMethod({
    required int id,
    required bool enabled,
  }) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.togglePaymentMethod(id: id, enabled: enabled);
      paymentMethods = await client.getPaymentMethods();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deletePaymentMethod(int id) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.deletePaymentMethod(id);
      paymentMethods = await client.getPaymentMethods();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> updateAdminSetting(String key, String value) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.setAdminSettings(<String, String>{key: value});
      adminSettings = await client.getAdminSettings();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setSortBy(String nextSort) {
    sortBy = nextSort;
    notifyListeners();
  }

  void setFilters({
    int? state,
    int? categoryId,
    int? paymentMethodId,
    int? memberId,
  }) {
    filterState = state;
    filterCategoryId = categoryId;
    filterPaymentMethodId = paymentMethodId;
    filterMemberId = memberId;
    notifyListeners();
  }

  void resetFilters() {
    searchQuery = '';
    filterState = null;
    filterCategoryId = null;
    filterPaymentMethodId = null;
    filterMemberId = null;
    notifyListeners();
  }

  bool get hasActiveFilters =>
      filterState != null ||
      filterCategoryId != null ||
      filterPaymentMethodId != null ||
      filterMemberId != null;

  List<WallosSubscription> get filteredSubscriptions {
    final q = searchQuery.trim().toLowerCase();
    final filtered = subscriptions.where((WallosSubscription sub) {
      if (settings.hideDisabled && sub.inactive && filterState != 1) {
        return false;
      }
      if (filterState == 0 && sub.inactive) return false;
      if (filterState == 1 && !sub.inactive) return false;
      if (filterCategoryId != null &&
          sub.categoryId != filterCategoryId &&
          !sub.categoryIds.contains(filterCategoryId)) {
        return false;
      }
      if (filterPaymentMethodId != null &&
          sub.paymentMethodId != filterPaymentMethodId) {
        return false;
      }
      if (filterMemberId != null &&
          sub.payerUserId != filterMemberId &&
          !sub.payerUserIds.contains(filterMemberId)) {
        return false;
      }
      if (q.isNotEmpty) {
        final inName = sub.name.toLowerCase().contains(q);
        final inNotes = sub.notes.toLowerCase().contains(q);
        final inCat = sub.categoryName.toLowerCase().contains(q);
        if (!inName && !inNotes && !inCat) return false;
      }
      return true;
    }).toList();

    filtered.sort((WallosSubscription a, WallosSubscription b) {
      if (settings.disabledToBottom && a.inactive != b.inactive) {
        return a.inactive ? 1 : -1;
      }
      return switch (sortBy) {
        'name' => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        'price' =>
          b
              .monthlyEquivalentPrice(
                currenciesById: currenciesById,
                mainCurrencyId: mainCurrencyId,
              )
              .compareTo(
                a.monthlyEquivalentPrice(
                  currenciesById: currenciesById,
                  mainCurrencyId: mainCurrencyId,
                ),
              ),
        'category_id' => a.categoryName.toLowerCase().compareTo(
          b.categoryName.toLowerCase(),
        ),
        'payment_method_id' => a.paymentMethodName.toLowerCase().compareTo(
          b.paymentMethodName.toLowerCase(),
        ),
        'payer_user_id' => a.payerUserName.toLowerCase().compareTo(
          b.payerUserName.toLowerCase(),
        ),
        'inactive' => (a.inactive ? 1 : 0).compareTo(b.inactive ? 1 : 0),
        _ => (a.nextPayment ?? DateTime(2099)).compareTo(
          b.nextPayment ?? DateTime(2099),
        ),
      };
    });
    return filtered;
  }

  List<WallosSubscription> get activeSubscriptions =>
      subscriptions.where((WallosSubscription s) => !s.inactive).toList();

  List<WallosSubscription> get inactiveSubscriptions =>
      subscriptions.where((WallosSubscription s) => s.inactive).toList();

  double get totalMonthlySpend {
    return activeSubscriptions.fold<double>(
      0,
      (double sum, WallosSubscription s) =>
          sum +
          s.monthlyEquivalentPrice(
            currenciesById: currenciesById,
            mainCurrencyId: mainCurrencyId,
          ),
    );
  }

  double get totalMonthlySavings {
    return inactiveSubscriptions.fold<double>(
      0,
      (double sum, WallosSubscription s) =>
          sum +
          s.monthlyEquivalentPrice(
            currenciesById: currenciesById,
            mainCurrencyId: mainCurrencyId,
          ),
    );
  }

  List<WallosSubscription> get overdueSubscriptions {
    final today = _dateOnly(DateTime.now());
    return activeSubscriptions
        .where(
          (WallosSubscription s) =>
              !s.isOneTime &&
              s.nextPayment != null &&
              _dateOnly(s.nextPayment!).isBefore(today) &&
              !s.isPaidThisCycle(today),
        )
        .toList()
      ..sort(
        (WallosSubscription a, WallosSubscription b) =>
            a.nextPayment!.compareTo(b.nextPayment!),
      );
  }

  List<WallosSubscription> get upcomingSubscriptions {
    final today = _dateOnly(DateTime.now());
    final limit = settings.upcomingPaymentsLimit > 0
        ? settings.upcomingPaymentsLimit
        : 5;
    final items =
        activeSubscriptions
            .where(
              (WallosSubscription s) =>
                  s.nextPayment != null &&
                  !_dateOnly(s.nextPayment!).isBefore(today),
            )
            .toList()
          ..sort(
            (WallosSubscription a, WallosSubscription b) =>
                a.nextPayment!.compareTo(b.nextPayment!),
          );
    return items.take(limit).toList();
  }

  Map<int, List<WallosCalendarOccurrence>> paymentsForMonth(
    int year,
    int month,
  ) {
    final result = <int, List<WallosCalendarOccurrence>>{};
    final monthStart = DateTime(year, month, 1);
    final monthEnd = DateTime(year, month + 1, 0);

    for (final sub in activeSubscriptions) {
      final baseDate = sub.nextPayment ?? sub.startDate;
      if (baseDate == null) continue;
      final anchor = _dateOnly(baseDate);
      final converted =
          sub.convertedPrice(
            currenciesById: currenciesById,
            mainCurrencyId: mainCurrencyId,
            convertCurrency: true,
          ) ??
          sub.price;

      if (sub.isOneTime) {
        if (anchor.year == year && anchor.month == month) {
          result
              .putIfAbsent(anchor.day, () => <WallosCalendarOccurrence>[])
              .add(
                WallosCalendarOccurrence(
                  subscription: sub,
                  date: anchor,
                  convertedAmount: converted,
                ),
              );
        }
        continue;
      }

      final occurrences = _projectOccurrencesInRange(
        anchor: anchor,
        cycle: sub.cycle,
        frequency: sub.frequency < 1 ? 1 : sub.frequency,
        rangeStart: monthStart,
        rangeEnd: monthEnd,
      );
      for (final d in occurrences) {
        result
            .putIfAbsent(d.day, () => <WallosCalendarOccurrence>[])
            .add(
              WallosCalendarOccurrence(
                subscription: sub,
                date: d,
                convertedAmount: converted,
              ),
            );
      }
    }
    return result;
  }

  List<DateTime> _projectOccurrencesInRange({
    required DateTime anchor,
    required int cycle,
    required int frequency,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    final dates = <DateTime>[];
    if (anchor.isAfter(rangeEnd)) return dates;

    var cursor = anchor;
    var guard = 0;
    while (cursor.isBefore(rangeStart) && guard < 2000) {
      cursor = _stepCycle(cursor, cycle, frequency, anchor.day);
      guard++;
    }
    while (!cursor.isAfter(rangeEnd) && guard < 2500) {
      dates.add(cursor);
      cursor = _stepCycle(cursor, cycle, frequency, anchor.day);
      guard++;
    }
    return dates;
  }

  DateTime _stepCycle(
    DateTime current,
    int cycle,
    int frequency,
    int anchorDay,
  ) {
    switch (cycle) {
      case 1:
        return current.add(Duration(days: frequency));
      case 2:
        return current.add(Duration(days: 7 * frequency));
      case 4:
        final nextYear = current.year + frequency;
        final maxDay = DateTime(nextYear, current.month + 1, 0).day;
        return DateTime(nextYear, current.month, anchorDay.clamp(1, maxDay));
      case 3:
      default:
        final totalMonths = current.year * 12 + (current.month - 1) + frequency;
        final nextYear = totalMonths ~/ 12;
        final nextMonth = (totalMonths % 12) + 1;
        final maxDay = DateTime(nextYear, nextMonth + 1, 0).day;
        return DateTime(nextYear, nextMonth, anchorDay.clamp(1, maxDay));
    }
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  Future<void> addSubscription(WallosSubscriptionDraft draft) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.addSubscription(draft);
      await refreshAll();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> editSubscription(int id, WallosSubscriptionDraft draft) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.editSubscription(id, draft);
      await refreshAll();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> cloneSubscription(WallosSubscription sub) async {
    final draft = WallosSubscriptionDraft(
      name: l10n.cloneName(sub.name),
      price: sub.price,
      currencyId: sub.currencyId,
      cycle: sub.cycle,
      frequency: sub.frequency,
      nextPayment: sub.nextPayment != null
          ? _ymd(sub.nextPayment!)
          : _ymd(DateTime.now()),
      startDate: sub.startDate != null ? _ymd(sub.startDate!) : null,
      autoRenew: sub.autoRenew,
      paymentMethodId: sub.paymentMethodId > 0 ? sub.paymentMethodId : null,
      payerUserId: sub.payerUserId > 0 ? sub.payerUserId : null,
      categoryId: sub.categoryId > 0 ? sub.categoryId : null,
      notes: sub.notes,
      url: sub.url,
      notify: sub.notify,
      notifyDaysBefore: sub.notifyDaysBefore,
      inactive: sub.inactive,
    );
    await addSubscription(draft);
  }

  Future<void> deleteSubscription(int id) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.deleteSubscription(id);
      await refreshAll();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> markPaid(int id) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.markPaid(id);
      await refreshAll();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(String name) async {
    final client = _client;
    if (client == null || name.trim().isEmpty) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.addCategory(name);
      categories = await client.getCategories();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteCategory(int id) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.deleteCategory(id);
      categories = await client.getCategories();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> addHouseholdMember(String name, {String email = ''}) async {
    final client = _client;
    if (client == null || name.trim().isEmpty) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.addHouseholdMember(name, email: email);
      household = await client.getHousehold();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  Future<void> deleteHouseholdMember(int id) async {
    final client = _client;
    if (client == null) return;
    isMutating = true;
    notifyListeners();
    try {
      await client.deleteHouseholdMember(id);
      household = await client.getHousehold();
    } finally {
      isMutating = false;
      notifyListeners();
    }
  }

  String _ymd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  @override
  void dispose() {
    _client?.close();
    if (_ownsIconService) {
      iconSearchService.close();
    }
    super.dispose();
  }
}
