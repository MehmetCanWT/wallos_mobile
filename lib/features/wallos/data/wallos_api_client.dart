import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

class WallosApiException implements Exception {
  const WallosApiException(
    this.title, [
    this.details,
    this.code,
    this.statusCode,
  ]);

  final String title;
  final String? details;
  final String? code;
  final int? statusCode;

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
    var text = error
        .toString()
        .replaceAll(
          RegExp(
            r'(api_?key|x-api-key|password|current_password|token)=([^&\s)]+)',
            caseSensitive: false,
          ),
          r'$1=***',
        )
        .replaceAll(
          RegExp(
            r'"(api_?key|password|current_password|token)"\s*:\s*"[^"]*"',
            caseSensitive: false,
          ),
          r'"$1":"***"',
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

  static Future<http.Response> _runStaticWithRetry(
    Future<http.Response> Function() send, {
    int maxAttempts = 3,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    Object? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await send().timeout(timeout);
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

  static Map<String, dynamic> _decodeStaticResponse(http.Response response) {
    if (response.statusCode == 404) {
      throw const WallosApiException(
        'Endpoint not found (404)',
        'Check your Wallos server URL or version.',
        null,
        404,
      );
    }
    final bodyText = utf8.decode(response.bodyBytes).trim();
    if (bodyText.isEmpty) {
      throw WallosApiException(
        'Server returned an empty response (${response.statusCode})',
        null,
        null,
        response.statusCode,
      );
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(bodyText);
    } catch (_) {
      throw WallosApiException(
        'Server returned an unexpected non-JSON response (${response.statusCode})',
        null,
        null,
        response.statusCode,
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const WallosApiException('Invalid JSON object');
    }
    if (decoded['success'] != true) {
      final title = decoded['title']?.toString().trim();
      final message = decoded['message']?.toString().trim();
      final code = decoded['code']?.toString().trim();
      final notes = decoded['notes'];
      final noteMsg = notes is List<dynamic> && notes.isNotEmpty
          ? notes.first.toString()
          : null;
      throw WallosApiException(
        (title != null && title.isNotEmpty) ? title : 'API Error',
        message?.isNotEmpty == true ? message : noteMsg,
        (code != null && code.isNotEmpty) ? code : null,
        response.statusCode,
      );
    }
    return decoded;
  }

  static Future<WallosLoginOptions?> fetchLoginOptions(
    String rawBaseUrl, {
    http.Client? httpClient,
  }) async {
    final baseUrl = normalizeBaseUrl(rawBaseUrl);
    final client = httpClient ?? http.Client();
    final owns = httpClient == null;
    try {
      final uri = Uri.parse('$baseUrl/api/users/login_options.php');
      final response = await _runStaticWithRetry(
        () => client.get(
          uri,
          headers: const <String, String>{
            'Accept': 'application/json',
            'Connection': 'close',
          },
        ),
        maxAttempts: 2,
        timeout: const Duration(seconds: 10),
      );
      if (response.statusCode == 404) return null;
      final data = _decodeStaticResponse(response);
      return WallosLoginOptions.fromJson(data);
    } on WallosApiException {
      return null;
    } finally {
      if (owns) {
        client.close();
      }
    }
  }

  static Future<WallosLoginResult> loginWithPassword({
    required String rawBaseUrl,
    required String username,
    required String password,
    String totpCode = '',
    http.Client? httpClient,
  }) async {
    final baseUrl = normalizeBaseUrl(rawBaseUrl);
    final client = httpClient ?? http.Client();
    final owns = httpClient == null;
    try {
      final uri = Uri.parse('$baseUrl/api/users/login.php');
      final body = <String, dynamic>{
        'username': username.trim(),
        'password': password,
        if (totpCode.trim().isNotEmpty) 'totp_code': totpCode.trim(),
      };
      final response = await _runStaticWithRetry(
        () => client.post(
          uri,
          headers: const <String, String>{
            'Accept': 'application/json',
            'Content-Type': 'application/json; charset=UTF-8',
            'Connection': 'close',
          },
          body: jsonEncode(body),
        ),
        maxAttempts: 1,
        timeout: const Duration(seconds: 15),
      );
      final data = _decodeStaticResponse(response);
      final apiKey = data['api_key']?.toString().trim() ?? '';
      final loggedUser = data['username']?.toString().trim() ?? '';
      if (apiKey.isEmpty) {
        throw const WallosApiException(
          'Login failed',
          'Server did not return an API key.',
        );
      }
      return WallosLoginResult(apiKey: apiKey, username: loggedUser);
    } finally {
      if (owns) {
        client.close();
      }
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? queryParameters,
    Duration timeout = const Duration(seconds: 15),
  ]) async {
    final baseUri = Uri.parse('${config.baseUrl}$path');
    final params = <String, String>{
      'api_key': config.apiKey,
      ...?queryParameters,
    };
    final uri = baseUri.replace(queryParameters: params);
    final response = await _runStaticWithRetry(
      () => _http.get(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          'Connection': 'close',
          'X-API-Key': config.apiKey,
        },
      ),
      maxAttempts: 3,
      timeout: timeout,
    );
    return _decodeStaticResponse(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> fields, {
    bool apiKeyInHeaderOnly = false,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final uri = Uri.parse('${config.baseUrl}$path');
    final payload = apiKeyInHeaderOnly
        ? fields
        : <String, String>{'api_key': config.apiKey, ...fields};
    final response = await _runStaticWithRetry(
      () => _http.post(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          'Connection': 'close',
          'X-API-Key': config.apiKey,
        },
        body: payload,
      ),
      maxAttempts: 1,
      timeout: timeout,
    );
    return _decodeStaticResponse(response);
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body, {
    bool apiKeyInHeaderOnly = false,
    bool includeApiKeyInBody = false,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final uri = Uri.parse('${config.baseUrl}$path');
    final payload = (!apiKeyInHeaderOnly && includeApiKeyInBody)
        ? <String, dynamic>{'api_key': config.apiKey, ...body}
        : body;
    final response = await _runStaticWithRetry(
      () => _http.post(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
          'Connection': 'close',
          'X-API-Key': config.apiKey,
        },
        body: jsonEncode(payload),
      ),
      maxAttempts: 1,
      timeout: timeout,
    );
    return _decodeStaticResponse(response);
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

  Future<void> setProfile({
    String? firstname,
    String? lastname,
    String? email,
    String? language,
    int? mainCurrencyId,
    String? avatar,
    String? password,
    String? confirmPassword,
    String? currentPassword,
  }) async {
    final fields = <String, String>{
      if (firstname != null) 'firstname': firstname.trim(),
      if (lastname != null) 'lastname': lastname.trim(),
      if (email != null) 'email': email.trim(),
      if (language != null && language.isNotEmpty) 'language': language.trim(),
      if (mainCurrencyId != null && mainCurrencyId > 0)
        'main_currency': mainCurrencyId.toString(),
      if (avatar != null && avatar.isNotEmpty) 'avatar': avatar.trim(),
      if (password != null && password.isNotEmpty) 'password': password,
      if (confirmPassword != null && confirmPassword.isNotEmpty)
        'confirm_password': confirmPassword,
      if (currentPassword != null && currentPassword.isNotEmpty)
        'current_password': currentPassword,
    };
    await _post('/api/users/set_profile.php', fields);
  }

  Future<String> regenerateApiKey() async {
    final data = await _post(
      '/api/users/regenerate_api_key.php',
      const <String, String>{},
    );
    final key = data['apiKey']?.toString().trim() ?? '';
    if (key.isEmpty) {
      throw const WallosApiException(
        'API Error',
        'Server did not return a new API key.',
      );
    }
    return key;
  }

  Future<String> getCalendarToken() async {
    final data = await _get('/api/users/get_calendar_token.php');
    return data['token']?.toString().trim() ?? '';
  }

  Future<Map<String, dynamic>> exportUserData({
    bool includeImages = false,
  }) async {
    final data = await _post('/api/data/export_data.php', <String, String>{
      'images': includeImages ? '1' : '0',
    }, timeout: const Duration(seconds: 30));
    final exported = data['data'];
    if (exported is Map<String, dynamic>) {
      return exported;
    }
    return data;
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
    int? budgetPeriodSecondDay,
    bool? useCustomPeriod,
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
    if (budgetPeriodSecondDay != null) {
      fields['budget_period_second_day'] = budgetPeriodSecondDay.toString();
    }
    if (useCustomPeriod != null) {
      fields['use_custom_period'] = useCustomPeriod ? '1' : '0';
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

  Future<void> editCurrency({
    required int id,
    required String name,
    required String symbol,
    required String code,
    required double rate,
  }) async {
    await _post('/api/currencies/set_currencies.php', <String, String>{
      'action': 'edit',
      'id': id.toString(),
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

  Future<String> updateCurrencyRates() async {
    final data = await _post(
      '/api/currencies/update_rates.php',
      const <String, String>{},
      timeout: const Duration(seconds: 30),
    );
    return data['message']?.toString() ?? 'Rates updated.';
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

  Future<void> toggleNotificationChannel({
    required String channel,
    required bool enabled,
  }) async {
    await _postJson(
      '/api/notifications/set_notification_settings.php',
      <String, dynamic>{'channel': channel, 'enabled': enabled ? 1 : 0},
    );
  }

  Future<void> saveNotificationChannel({
    required String channel,
    required Map<String, dynamic> fields,
  }) async {
    await _postJson(
      '/api/notifications/set_notification_settings.php',
      <String, dynamic>{'channel': channel, ...fields},
    );
  }

  Future<String> testNotificationChannel({
    required String channel,
    required Map<String, dynamic> fields,
  }) async {
    final data = await _postJson(
      '/api/notifications/test_notification.php',
      <String, dynamic>{'channel': channel, ...fields},
      timeout: const Duration(seconds: 25),
    );
    return data['message']?.toString() ?? 'Test notification sent.';
  }

  Future<List<WallosFolder>> getFolders() async {
    final data = await _get('/api/folders/get_folders.php');
    final list = data['folders'];
    if (list is! List<dynamic>) return const <WallosFolder>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosFolder.fromJson)
        .toList();
  }

  Future<void> addFolder({
    required String name,
    String color = '#657ff1',
  }) async {
    await _post('/api/folders/set_folders.php', <String, String>{
      'action': 'add',
      'name': name.trim(),
      'color': color.trim(),
    });
  }

  Future<void> editFolder({
    required int id,
    required String name,
    String? color,
  }) async {
    await _post('/api/folders/set_folders.php', <String, String>{
      'action': 'edit',
      'id': id.toString(),
      'name': name.trim(),
      if (color != null && color.trim().isNotEmpty) 'color': color.trim(),
    });
  }

  Future<void> deleteFolder(int id) async {
    await _post('/api/folders/set_folders.php', <String, String>{
      'action': 'delete',
      'id': id.toString(),
    });
  }

  Future<void> sortFolders(List<int> ids) async {
    await _post('/api/folders/set_folders.php', <String, String>{
      'action': 'sort',
      'ids': ids.join(','),
    });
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

  Future<void> editCategory({required int id, required String name}) async {
    await _post('/api/categories/set_categories.php', <String, String>{
      'action': 'edit',
      'id': id.toString(),
      'name': name.trim(),
    });
  }

  Future<void> deleteCategory(int id) async {
    await _post('/api/categories/set_categories.php', <String, String>{
      'action': 'delete',
      'id': id.toString(),
    });
  }

  Future<void> sortCategories(List<int> ids) async {
    await _post('/api/categories/set_categories.php', <String, String>{
      'action': 'sort',
      'ids': ids.join(','),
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

  Future<void> editPaymentMethod({
    required int id,
    String? name,
    String? iconUrl,
    bool? enabled,
  }) async {
    await _post(
      '/api/payment_methods/set_payment_methods.php',
      <String, String>{
        'action': 'edit',
        'id': id.toString(),
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (enabled != null) 'enabled': enabled ? '1' : '0',
        if (iconUrl != null && iconUrl.trim().isNotEmpty)
          'icon_url': iconUrl.trim(),
      },
    );
  }

  Future<void> togglePaymentMethod({
    required int id,
    required bool enabled,
  }) async {
    await editPaymentMethod(id: id, enabled: enabled);
  }

  Future<void> deletePaymentMethod(int id) async {
    await _post(
      '/api/payment_methods/set_payment_methods.php',
      <String, String>{'action': 'delete', 'id': id.toString()},
    );
  }

  Future<void> sortPaymentMethods(List<int> ids) async {
    final fields = <String, String>{};
    for (var i = 0; i < ids.length; i++) {
      fields['paymentMethodIds[$i]'] = ids[i].toString();
    }
    await _post('/api/payment_methods/sort_payment_methods.php', fields);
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

  Future<void> editHouseholdMember({
    required int id,
    required String name,
    String email = '',
  }) async {
    await _post('/api/household/set_household.php', <String, String>{
      'action': 'edit',
      'id': id.toString(),
      'name': name.trim(),
      'email': email.trim(),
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

  Future<int?> cloneSubscription(int id) async {
    final data = await _post('/api/subscriptions/clone.php', <String, String>{
      'id': id.toString(),
    });
    final idRaw = data['subscriptionId'];
    return idRaw is num ? idRaw.toInt() : int.tryParse(idRaw?.toString() ?? '');
  }

  Future<void> renewSubscription(int id) async {
    await _post('/api/subscriptions/renew.php', <String, String>{
      'id': id.toString(),
    });
  }

  Future<void> markPaid(int id) async {
    await _post('/api/subscriptions/mark_paid.php', <String, String>{
      'id': id.toString(),
    });
  }

  Future<void> unmarkPaid(int id) async {
    await _post('/api/subscriptions/unmark_paid.php', <String, String>{
      'id': id.toString(),
    });
  }

  Future<int> bulkEditSubscriptions({
    required List<int> ids,
    required String action,
    String? value,
  }) async {
    final data = await _post(
      '/api/subscriptions/bulk_edit.php',
      <String, String>{'ids': ids.join(','), 'action': action, 'value': ?value},
    );
    final rawCount = data['count'];
    return rawCount is num
        ? rawCount.toInt()
        : int.tryParse(rawCount?.toString() ?? '') ?? ids.length;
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

  // AI Endpoints
  Future<WallosAiState?> getAiState() async {
    try {
      final data = await _get('/api/ai/get_ai.php');
      return WallosAiState.fromApiResponse(data);
    } on WallosApiException {
      return null;
    }
  }

  Future<List<String>> fetchAiModels({
    required String type,
    String? apiKey,
    String? ollamaHost,
  }) async {
    final data = await _postJson(
      '/api/ai/get_models.php',
      <String, dynamic>{
        'type': type,
        if (apiKey != null && apiKey.trim().isNotEmpty)
          'api_key': apiKey.trim(),
        if (ollamaHost != null && ollamaHost.trim().isNotEmpty)
          'ollama_host': ollamaHost.trim(),
      },
      apiKeyInHeaderOnly: true,
      timeout: const Duration(seconds: 25),
    );
    final raw = data['models'];
    if (raw is List<dynamic>) {
      return raw
          .map((dynamic e) {
            if (e is Map) {
              return e['id']?.toString() ?? e['name']?.toString() ?? '';
            }
            return e?.toString() ?? '';
          })
          .where((String s) => s.trim().isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  Future<void> saveAiSettings({
    required bool enabled,
    required String runSchedule,
    required int activeProvider,
    required List<Map<String, dynamic>> providers,
  }) async {
    await _postJson('/api/ai/set_ai_settings.php', <String, dynamic>{
      'ai_enabled': enabled,
      'ai_run_schedule': runSchedule,
      'active_provider': activeProvider,
      'providers': providers,
    }, apiKeyInHeaderOnly: true);
  }

  Future<List<WallosAiRecommendation>> generateAiRecommendations() async {
    final data = await _postJson(
      '/api/ai/generate_recommendations.php',
      const <String, dynamic>{},
      timeout: const Duration(seconds: 180),
    );
    final raw = data['recommendations'];
    if (raw is List<dynamic>) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(WallosAiRecommendation.fromJson)
          .toList();
    }
    return const <WallosAiRecommendation>[];
  }

  Future<void> deleteAiRecommendation(int id) async {
    await _postJson('/api/ai/delete_recommendation.php', <String, dynamic>{
      'id': id,
    });
  }

  // Logos Endpoints
  Future<bool> getLogoSearchSettings() async {
    try {
      final data = await _get('/api/logos/get_search_settings.php');
      final raw = data['google_configured'];
      return raw == true || raw == 1 || raw?.toString() == '1';
    } on WallosApiException {
      return false;
    }
  }

  Future<void> setGoogleSearchKey(String serpApiKey) async {
    await _post('/api/logos/set_google_search_key.php', <String, String>{
      'api_key': serpApiKey.trim(),
    }, apiKeyInHeaderOnly: true);
  }

  Future<List<WallosIconCandidate>> searchServerLogos({
    required String query,
    String source = 'web',
  }) async {
    final data = await _get('/api/logos/search_logos.php', <String, String>{
      'search': query.trim(),
      'source': source,
    }, const Duration(seconds: 20));
    final list = data['results'];
    if (list is! List<dynamic>) return const <WallosIconCandidate>[];
    final out = <WallosIconCandidate>[];
    for (final item in list) {
      if (item is Map<String, dynamic>) {
        final imageUrl =
            item['image']?.toString().trim() ??
            item['url']?.toString().trim() ??
            item['thumbnail']?.toString().trim() ??
            '';
        final title =
            item['title']?.toString().trim() ??
            item['name']?.toString().trim() ??
            query.trim();
        if (imageUrl.isNotEmpty) {
          out.add(
            WallosIconCandidate(
              name: title,
              url: imageUrl,
              source: source == 'google' ? 'google' : 'web',
            ),
          );
        }
      } else if (item is String && item.trim().isNotEmpty) {
        out.add(
          WallosIconCandidate(
            name: query.trim(),
            url: item.trim(),
            source: source == 'google' ? 'google' : 'web',
          ),
        );
      }
    }
    return out;
  }

  // Admin Endpoints
  Future<WallosAdminSettings?> getAdminSettings() async {
    try {
      final data = await _get('/api/admin/get_admin_settings.php');
      if (data['admin_settings'] is! Map<String, dynamic>) return null;
      return WallosAdminSettings.fromApiResponse(data);
    } on WallosApiException {
      return null;
    }
  }

  Future<void> setAdminSettings(Map<String, String> fields) async {
    await _post('/api/admin/set_admin_settings.php', fields);
  }

  Future<String> testAdminSmtp(Map<String, String> fields) async {
    final data = await _post(
      '/api/admin/test_smtp.php',
      fields,
      timeout: const Duration(seconds: 25),
    );
    return data['message']?.toString() ?? 'Test email sent.';
  }

  Future<List<WallosAdminUser>> getAdminUsers() async {
    final data = await _get('/api/admin/get_users.php');
    final list = data['users'];
    if (list is! List<dynamic>) return const <WallosAdminUser>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(WallosAdminUser.fromJson)
        .toList();
  }

  Future<void> addAdminUser({
    required String username,
    required String email,
    required String password,
    required String currentPassword,
  }) async {
    await _postJson('/api/admin/add_user.php', <String, dynamic>{
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
      'current_password': currentPassword,
    });
  }

  Future<void> deleteAdminUser({
    required int userId,
    required String currentPassword,
  }) async {
    await _postJson('/api/admin/delete_user.php', <String, dynamic>{
      'userId': userId,
      'current_password': currentPassword,
    });
  }

  Future<WallosOidcSettings?> getOidcSettings() async {
    try {
      final data = await _get('/api/admin/get_oidc_settings.php');
      if (data['oidc_settings'] is! Map<String, dynamic>) return null;
      return WallosOidcSettings.fromApiResponse(data);
    } on WallosApiException {
      return null;
    }
  }

  Future<void> setOidcSettings(Map<String, String> fields) async {
    await _post('/api/admin/set_oidc_settings.php', fields);
  }

  Future<void> setDisablePasswordLogin(bool disable) async {
    await _post('/api/admin/set_disable_password_login.php', <String, String>{
      'disable': disable ? '1' : '0',
    });
  }

  Future<String> runAdminJob(String job) async {
    final data = await _post('/api/admin/run_job.php', <String, String>{
      'job': job,
    }, timeout: const Duration(seconds: 120));
    return data['output']?.toString() ?? '';
  }

  Future<int> deleteUnusedLogos() async {
    final data = await _post(
      '/api/admin/delete_unused_logos.php',
      const <String, String>{},
    );
    final raw = data['count'];
    return raw is num ? raw.toInt() : int.tryParse(raw?.toString() ?? '') ?? 0;
  }
}
