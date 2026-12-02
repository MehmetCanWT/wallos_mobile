import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class WallosApiException implements Exception {
  const WallosApiException(this.title, [this.details]);

  final String title;
  final String? details;

  @override
  String toString() =>
      details != null && details!.isNotEmpty ? '$title: $details' : title;
}

class WallosApiClient {
  WallosApiClient({required WallosServerConfig config, http.Client? httpClient})
    : config = WallosServerConfig(
        baseUrl: normalizeBaseUrl(config.baseUrl),
        apiKey: config.apiKey.trim(),
      ),
      _http = httpClient ?? http.Client(),
      _ownsClient = httpClient == null;

  final WallosServerConfig config;
  final http.Client _http;
  final bool _ownsClient;

  static String normalizeBaseUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const WallosApiException('Server URL cannot be empty');
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority || uri.host.trim().isEmpty) {
      throw const WallosApiException('Invalid server URL');
    }
    return trimmed;
  }

  static String sanitizeErrorMessage(Object error, {String lang = 'en'}) {
    final isTr = lang == 'tr';
    var text = error.toString().replaceAll(
      RegExp(r'(api_?key)=([^&\s)]+)', caseSensitive: false),
      r'$1=***',
    );
    final lower = text.toLowerCase();
    if (lower.contains('connection closed before full header') ||
        lower.contains('connection reset by peer') ||
        lower.contains('closed the connection early')) {
      return isTr
          ? 'Sunucu bağlantıyı erken kapattı; lütfen tekrar deneyin.'
          : 'Server closed the connection early; please try again.';
    }
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('could not reach server')) {
      return isTr
          ? 'Sunucuya ulaşılamadı. Adresi ve internet/VPN bağlantınızı kontrol edin.'
          : 'Could not reach server. Check the URL and your network/VPN connection.';
    }
    if (error is TimeoutException ||
        lower.contains('timeoutexception') ||
        lower.contains('timed out')) {
      return isTr
          ? 'Sunucu yanıt vermedi (zaman aşımı).'
          : 'Server did not respond (timed out).';
    }
    if (error is WallosApiException) return text;
    if (text.startsWith('ClientException:')) {
      text = text.replaceFirst(
        'ClientException:',
        isTr ? 'Bağlantı hatası:' : 'Connection error:',
      );
    }
    return text;
  }

  void close() {
    if (_ownsClient) {
      _http.close();
    }
  }

  Future<http.Response> _runWithRetry(
    Future<http.Response> Function() send, {
    int maxAttempts = 3,
  }) async {
    Object? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await send().timeout(const Duration(seconds: 15));
      } on http.ClientException catch (e) {
        lastError = e;
      } on SocketException catch (e) {
        lastError = e;
      } on HttpException catch (e) {
        lastError = e;
      } on TimeoutException catch (e) {
        lastError = e;
      }
      if (attempt < maxAttempts) {
        await Future<void>.delayed(Duration(milliseconds: 220 * attempt));
      }
    }
    if (lastError != null) {
      throw WallosApiException(sanitizeErrorMessage(lastError));
    }
    throw const WallosApiException('Could not connect to server');
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? queryParameters,
  ]) async {
    final baseUri = Uri.parse('${config.baseUrl}$path');
    final params = <String, String>{
      'api_key': config.apiKey,
      ...?queryParameters,
    };
    final uri = baseUri.replace(queryParameters: params);
    final response = await _runWithRetry(
      () => _http.get(
        uri,
        headers: const <String, String>{
          'Accept': 'application/json',
          'Connection': 'close',
        },
      ),
    );
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> fields,
  ) async {
    final uri = Uri.parse('${config.baseUrl}$path');
    final payload = <String, String>{'api_key': config.apiKey, ...fields};
    final response = await _runWithRetry(
      () => _http.post(
        uri,
        headers: const <String, String>{
          'Accept': 'application/json',
          'Connection': 'close',
        },
        body: payload,
      ),
      maxAttempts: 2,
    );
    return _decodeResponse(response);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode == 404) {
      throw const WallosApiException(
        'Endpoint not found (404)',
        'Check your Wallos server URL or version.',
      );
    }
    final bodyText = utf8.decode(response.bodyBytes).trim();
    if (bodyText.isEmpty) {
      throw WallosApiException(
        'Server returned an empty response (${response.statusCode})',
      );
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(bodyText);
    } catch (_) {
      throw WallosApiException(
        'Server returned an unexpected non-JSON response (${response.statusCode})',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const WallosApiException('Invalid JSON object');
    }
    if (decoded['success'] != true) {
      final title = decoded['title']?.toString().trim();
      final message = decoded['message']?.toString().trim();
      final notes = decoded['notes'];
      final noteMsg = notes is List<dynamic> && notes.isNotEmpty
          ? notes.first.toString()
          : null;
      throw WallosApiException(
        (title != null && title.isNotEmpty) ? title : 'API Error',
        message?.isNotEmpty == true ? message : noteMsg,
      );
    }
    return decoded;
  }

  Future<String> getVersion() async {
    final data = await _get('/api/status/version.php');
    return data['version']?.toString() ??
        data['version_number']?.toString() ??
        '';
  }

  Future<WallosUser> getUser() async {
    final data = await _get('/api/users/get_user.php');
    final userRaw = data['user'];
    if (userRaw is! Map<String, dynamic>) {
      throw const WallosApiException('Could not load user profile');
    }
    return WallosUser.fromJson(userRaw);
  }

  Future<WallosSettings> getSettings() async {
    final data = await _get('/api/settings/get_settings.php');
    final settingsRaw = data['settings'];
    if (settingsRaw is! Map<String, dynamic>) {
      return const WallosSettings();
    }
    return WallosSettings.fromJson(settingsRaw);
  }

  Future<void> updateSettings(Map<String, String> fields) async {
    await _post('/api/settings/set_settings.php', fields);
  }

  Future<void> setBudget({
    double? monthlyBudget,
    double? periodBudget,
    String? budgetPeriodType,
    String? budgetPeriodAnchorDate,
  }) async {
    final fields = <String, String>{};
    if (monthlyBudget != null) {
      fields['monthly_budget'] = monthlyBudget.toStringAsFixed(2);
    }
    if (periodBudget != null) {
      fields['period_budget'] = periodBudget.toStringAsFixed(2);
    }
    if (budgetPeriodType != null && budgetPeriodType.isNotEmpty) {
      fields['budget_period_type'] = budgetPeriodType;
    }
    if (budgetPeriodAnchorDate != null && budgetPeriodAnchorDate.isNotEmpty) {
      fields['budget_period_anchor_date'] = budgetPeriodAnchorDate;
    }
    await _post('/api/users/set_budget.php', fields);
  }

  Future<List<WallosCurrency>> getCurrencies() async {
    final data = await _get('/api/currencies/get_currencies.php');
    final list = data['currencies'];
    if (list is! List<dynamic>) return const <WallosCurrency>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosCurrency.fromJson)
        .toList();
  }

  Future<void> addCurrency({
    required String name,
    required String symbol,
    required String code,
    double rate = 1.0,
  }) async {
    await _post('/api/currencies/set_currencies.php', <String, String>{
      'action': 'add',
      'name': name.trim(),
      'symbol': symbol.trim(),
      'code': code.trim().toUpperCase(),
      'rate': rate.toString(),
    });
  }

  Future<void> deleteCurrency(int id) async {
    await _post('/api/currencies/set_currencies.php', <String, String>{
      'action': 'delete',
      'id': id.toString(),
    });
  }

  Future<WallosFixerConfig?> getFixer() async {
    try {
      final data = await _get('/api/fixer/get_fixer.php');
      final fixerRaw = data['fixer'];
      if (fixerRaw is! Map<String, dynamic>) return null;
      return WallosFixerConfig.fromJson(fixerRaw);
    } on WallosApiException {
      return null;
    }
  }

  Future<void> setFixer({required int provider, String? apiKey}) async {
    await _post('/api/fixer/set_fixer.php', <String, String>{
      'provider': provider.toString(),
      if (apiKey != null && apiKey.trim().isNotEmpty)
        'fixer_api_key': apiKey.trim(),
    });
  }

  Future<WallosNotificationSummary?> getNotificationSettings() async {
    try {
      final data = await _get(
        '/api/notifications/get_notification_settings.php',
      );
      final raw = data['notification_settings'];
      if (raw is! Map<String, dynamic>) return null;
      return WallosNotificationSummary.fromJson(raw);
    } on WallosApiException {
      return null;
    }
  }

  Future<WallosAdminSettings?> getAdminSettings() async {
    try {
      final data = await _get('/api/admin/get_admin_settings.php');
      final raw = data['admin_settings'];
      if (raw is! Map<String, dynamic>) return null;
      return WallosAdminSettings.fromJson(raw);
    } on WallosApiException {
      return null;
    }
  }

  Future<void> setAdminSettings(Map<String, String> fields) async {
    await _post('/api/admin/set_admin_settings.php', fields);
  }

  Future<List<WallosCategory>> getCategories() async {
    final data = await _get('/api/categories/get_categories.php');
    final list = data['categories'];
    if (list is! List<dynamic>) return const <WallosCategory>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosCategory.fromJson)
        .toList();
  }

  Future<void> addCategory(String name) async {
    await _post('/api/categories/set_categories.php', <String, String>{
      'action': 'add',
      'name': name.trim(),
    });
  }

  Future<void> deleteCategory(int id) async {
    await _post('/api/categories/set_categories.php', <String, String>{
      'action': 'delete',
      'id': id.toString(),
    });
  }

  Future<List<WallosPaymentMethod>> getPaymentMethods() async {
    final data = await _get('/api/payment_methods/get_payment_methods.php');
    final list = data['payment_methods'];
    if (list is! List<dynamic>) return const <WallosPaymentMethod>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosPaymentMethod.fromJson)
        .toList();
  }

  Future<void> addPaymentMethod({
    required String name,
    String? iconUrl,
    bool enabled = true,
  }) async {
    await _post(
      '/api/payment_methods/set_payment_methods.php',
      <String, String>{
        'action': 'add',
        'name': name.trim(),
        'enabled': enabled ? '1' : '0',
        if (iconUrl != null && iconUrl.trim().isNotEmpty)
          'icon_url': iconUrl.trim(),
      },
    );
  }

  Future<void> togglePaymentMethod({
    required int id,
    required bool enabled,
  }) async {
    await _post(
      '/api/payment_methods/set_payment_methods.php',
      <String, String>{
        'action': 'edit',
        'id': id.toString(),
        'enabled': enabled ? '1' : '0',
      },
    );
  }

  Future<void> deletePaymentMethod(int id) async {
    await _post(
      '/api/payment_methods/set_payment_methods.php',
      <String, String>{'action': 'delete', 'id': id.toString()},
    );
  }

  Future<List<WallosHouseholdMember>> getHousehold() async {
    final data = await _get('/api/household/get_household.php');
    final list = data['household'];
    if (list is! List<dynamic>) return const <WallosHouseholdMember>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosHouseholdMember.fromJson)
        .toList();
  }

  Future<void> addHouseholdMember(String name, {String email = ''}) async {
    await _post('/api/household/set_household.php', <String, String>{
      'action': 'add',
      'name': name.trim(),
      if (email.trim().isNotEmpty) 'email': email.trim(),
    });
  }

  Future<void> deleteHouseholdMember(int id) async {
    await _post('/api/household/set_household.php', <String, String>{
      'action': 'delete',
      'id': id.toString(),
    });
  }

  Future<List<WallosSubscription>> getSubscriptions({
    String sort = 'next_payment',
    bool disabledToBottom = false,
    bool convertCurrency = false,
    int? state,
    List<int>? categories,
    List<int>? members,
    List<int>? paymentMethods,
  }) async {
    final query = <String, String>{
      'sort': sort,
      'disabled_to_bottom': disabledToBottom ? 'true' : 'false',
      'convert_currency': convertCurrency ? 'true' : 'false',
      if (state != null) 'state': state.toString(),
      if (categories != null && categories.isNotEmpty)
        'category': categories.join(','),
      if (members != null && members.isNotEmpty) 'member': members.join(','),
      if (paymentMethods != null && paymentMethods.isNotEmpty)
        'payment': paymentMethods.join(','),
    };
    final data = await _get('/api/subscriptions/get_subscriptions.php', query);
    final list = data['subscriptions'];
    if (list is! List<dynamic>) return const <WallosSubscription>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosSubscription.fromJson)
        .toList();
  }

  Future<int?> addSubscription(WallosSubscriptionDraft draft) async {
    final data = await _post(
      '/api/subscriptions/set_subscriptions.php',
      <String, String>{'action': 'add', ...draft.toFormFields()},
    );
    final idRaw = data['subscriptionId'];
    return idRaw is num ? idRaw.toInt() : int.tryParse(idRaw?.toString() ?? '');
  }

  Future<void> editSubscription(int id, WallosSubscriptionDraft draft) async {
    await _post('/api/subscriptions/set_subscriptions.php', <String, String>{
      'action': 'edit',
      'id': id.toString(),
      ...draft.toFormFields(),
    });
  }

  Future<void> deleteSubscription(int id) async {
    await _post('/api/subscriptions/set_subscriptions.php', <String, String>{
      'action': 'delete',
      'id': id.toString(),
    });
  }

  Future<void> markPaid(int id) async {
    await _post('/api/subscriptions/mark_paid.php', <String, String>{
      'id': id.toString(),
    });
  }

  Future<WallosMonthlyCost> getMonthlyCost(int month, int year) async {
    final data = await _get(
      '/api/subscriptions/get_monthly_cost.php',
      <String, String>{'month': month.toString(), 'year': year.toString()},
    );
    return WallosMonthlyCost.fromJson(data);
  }

  Future<WallosPeriodBudget?> getPeriodBudget({String? referenceDate}) async {
    try {
      final data = await _get(
        '/api/subscriptions/get_period_budget.php',
        referenceDate != null && referenceDate.isNotEmpty
            ? <String, String>{'reference_date': referenceDate}
            : null,
      );
      return WallosPeriodBudget.fromJson(data);
    } on WallosApiException {
      return null;
    }
  }
}
