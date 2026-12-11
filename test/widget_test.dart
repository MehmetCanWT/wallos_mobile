import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallos_mobile/features/wallos/data/connection_store.dart';
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';
import 'package:wallos_mobile/main.dart';

class _InMemoryStore implements ConnectionStore {
  WallosServerConfig? _config;
  ThemeMode _themeMode = ThemeMode.light;
  String _languageCode = 'en';

  @override
  Future<void> clearConfig() async => _config = null;

  @override
  Future<WallosServerConfig?> loadConfig() async => _config;

  @override
  Future<String> loadLanguageCode() async => _languageCode;

  @override
  Future<ThemeMode> loadThemeMode() async => _themeMode;

  @override
  Future<void> saveConfig(WallosServerConfig config) async => _config = config;

  @override
  Future<void> saveLanguageCode(String code) async => _languageCode = code;

  @override
  Future<ThemeMode> saveThemeMode(ThemeMode mode) async => _themeMode = mode;
}

http.Response _jsonResp(Map<String, dynamic> data) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(data)),
    200,
    headers: const <String, String>{
      'content-type': 'application/json; charset=utf-8',
    },
  );
}

MockClient _buildMockWallosHttp({int userId = 1}) {
  var loginAttempt = 0;
  return MockClient((http.Request req) async {
    final p = req.url.path;
    if (p.endsWith('/api/users/login_options.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'password_login': true,
        'sso_name': null,
      });
    }
    if (p.endsWith('/api/users/login.php')) {
      loginAttempt++;
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      if (loginAttempt == 1 && (body['totp_code']?.toString() ?? '').isEmpty) {
        return _jsonResp(<String, dynamic>{
          'success': false,
          'code': 'totp_required',
          'title': 'Two-factor code required',
          'message': 'Enter authenticator code.',
        });
      }
      return _jsonResp(<String, dynamic>{
        'success': true,
        'api_key': 'test-api-key-1',
        'username': userId == 1 ? 'TestAdmin' : 'TestMember',
      });
    }
    if (p.endsWith('/api/status/version.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'version': 'v2.45.0',
      });
    }
    if (p.endsWith('/api/users/get_user.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'user': <String, dynamic>{
          'id': userId,
          'username': userId == 1 ? 'TestAdmin' : 'TestMember',
          'firstname': 'Test',
          'lastname': userId == 1 ? 'Admin' : 'User',
          'email': 'test@example.test',
          'main_currency': 1,
          'avatar': '',
          'language': 'en',
          'budget': 1000.0,
          'totp_enabled': 1,
        },
      });
    }
    if (p.endsWith('/api/settings/get_settings.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'settings': <String, dynamic>{
          'dark_theme': 0,
          'color_theme': 'blue',
          'monthly_price': 0,
          'convert_currency': 1,
          'show_subscription_progress': 1,
        },
      });
    }
    if (p.endsWith('/api/currencies/get_currencies.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'currencies': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'name': 'Turkish Lira',
            'symbol': '₺',
            'code': 'TRY',
            'rate': 35.0,
          },
          <String, dynamic>{
            'id': 2,
            'name': 'US Dollar',
            'symbol': r'$',
            'code': 'USD',
            'rate': 1.0,
          },
        ],
      });
    }
    if (p.endsWith('/api/categories/get_categories.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'categories': <Map<String, dynamic>>[
          <String, dynamic>{'id': 1, 'name': 'Cloud', 'order': 1},
        ],
      });
    }
    if (p.endsWith('/api/payment_methods/get_payment_methods.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'payment_methods': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'name': 'TestCard',
            'icon': '',
            'enabled': 1,
            'order': 1,
          },
        ],
      });
    }
    if (p.endsWith('/api/household/get_household.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'household': <Map<String, dynamic>>[
          <String, dynamic>{'id': 1, 'name': 'Test Member'},
        ],
      });
    }
    if (p.endsWith('/api/folders/get_folders.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'folders': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'name': 'Work Tools',
            'color': '#2563eb',
            'order': 1,
            'count': 1,
          },
        ],
      });
    }
    if (p.endsWith('/api/subscriptions/get_monthly_cost.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'monthly_cost': '350.00',
        'currency_code': 'TRY',
        'currency_symbol': '₺',
      });
    }
    if (p.endsWith('/api/subscriptions/get_period_budget.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'period_budget': 1000.0,
        'amount_needed_full_period': 350.0,
        'period_label': 'December 2026',
        'budget_period_type': 'monthly',
        'currency_code': 'TRY',
        'currency_symbol': '₺',
      });
    }
    if (p.endsWith('/api/fixer/get_fixer.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'fixer': <String, dynamic>{
          'provider': 2,
          'provider_name': 'Frankfurter',
          'api_key': '',
        },
      });
    }
    if (p.endsWith('/api/notifications/get_notification_settings.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'notification_settings': <String, dynamic>{
          'days': 1,
          'email_notifications': <String, dynamic>{'enabled': 1},
          'discord_notifications': <String, dynamic>{
            'enabled': 0,
            'webhook_url': 'https://discord.example.test/hook',
          },
        },
      });
    }
    if (p.endsWith('/api/ai/get_ai.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'providers': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'type': 'gemini',
            'model': 'gemini-2.5-flash',
            'enabled': 1,
            'run_schedule': 'weekly',
            'selected': 1,
            'api_key': '********',
          },
        ],
        'recommendations': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'title': 'Review annual billing',
            'description': 'Switch to yearly billing for savings.',
          },
        ],
      });
    }
    if (p.endsWith('/api/logos/get_search_settings.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'google_configured': false,
      });
    }
    if (p.endsWith('/api/admin/get_admin_settings.php')) {
      if (userId != 1) {
        return _jsonResp(<String, dynamic>{
          'success': false,
          'title': 'Invalid user',
        });
      }
      return _jsonResp(<String, dynamic>{
        'success': true,
        'current_version': 'v2.45.0',
        'unused_logos': 2,
        'managed_fields': <String, String>{},
        'admin_settings': <String, dynamic>{
          'registrations_open': 1,
          'max_users': 25,
          'require_email_verification': 0,
          'server_url': 'https://wallos.example.test',
          'smtp_address': 'smtp.example.test',
          'smtp_port': 587,
          'encryption': 'tls',
          'login_disabled': 0,
          'update_notification': 1,
          'oidc_oauth_enabled': 0,
        },
      });
    }
    if (p.endsWith('/api/admin/get_users.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'users': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'username': 'TestAdmin',
            'email': 'test@example.test',
          },
          <String, dynamic>{
            'id': 2,
            'username': 'TestMember',
            'email': 'member@example.test',
          },
        ],
      });
    }
    if (p.endsWith('/api/admin/get_oidc_settings.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'oidc_enabled': 0,
        'managed_fields': <String, String>{},
        'oidc_settings': <String, dynamic>{
          'name': 'TestOIDC',
          'client_id': 'client-1',
          'auth_style': 'auto',
        },
      });
    }
    if (p.endsWith('/api/subscriptions/get_subscriptions.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'subscriptions': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'name': 'Acme Cloud Pro',
            'logo': '',
            'price': 10.0,
            'currency_id': 2,
            'start_date': '2026-01-01',
            'next_payment': '2026-12-20',
            'cycle': 3,
            'frequency': 1,
            'auto_renew': 1,
            'folder_id': 1,
            'category_id': 1,
            'category_name': 'Cloud',
            'payment_method_id': 1,
            'payment_method_name': 'TestCard',
            'payer_user_id': 1,
            'payer_user_name': 'Test Member',
            'inactive': 0,
          },
        ],
      });
    }
    return _jsonResp(<String, dynamic>{'success': true});
  });
}

void main() {
  testWidgets(
    'Password+TOTP login, full 5-tab navigation, Settings hubs, and 5-tab Admin panel work cleanly at 360x780',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = _InMemoryStore();
      final mockHttp = _buildMockWallosHttp(userId: 1);
      final iconService = WallosIconSearchService(httpClient: mockHttp);
      final controller = WallosController(
        store: store,
        clientFactory: (WallosServerConfig cfg) =>
            WallosApiClient(config: cfg, httpClient: mockHttp),
        iconSearchService: iconService,
        authHttpClient: mockHttp,
      );
      addTearDown(controller.dispose);
      await controller.initialize();

      await tester.pumpWidget(WallosApp(controller: controller));
      await tester.pumpAndSettle();

      // Connect screen defaults to English + Password sign-in mode
      expect(controller.languageCode, 'en');
      expect(find.text('Connect to Self-Hosted Wallos'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('connect_url_field')),
        'https://wallos.example.test',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('connect_username_field')),
        'TestAdmin',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('connect_password_field')),
        'test-pass-1',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('connect_submit_button')),
      );
      await tester.pumpAndSettle();

      // Server asks for 2FA TOTP code
      expect(controller.requiresTotp, isTrue);
      expect(
        find.byKey(const ValueKey<String>('connect_totp_field')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('connect_totp_field')),
        '123456',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('connect_submit_button')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('connect_submit_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.errorMessage, isNull);
      expect(controller.isConnected, isTrue);
      expect(controller.isAdmin, isTrue);

      // Dashboard Tab + single conversion check (10 USD -> 350.00 ₺, not 12250!)
      expect(find.text('Hello, TestAdmin'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Acme Cloud Pro'), findsOneWidget);
      expect(find.text('350.00 ₺'), findsWidgets);
      expect(tester.takeException(), isNull, reason: 'Dashboard tab');

      // Toggle Dark Mode from Header
      await tester.tap(find.byTooltip('Dark Mode'));
      await tester.pumpAndSettle();
      expect(controller.themeMode, ThemeMode.dark);
      expect(tester.takeException(), isNull, reason: 'Dark mode toggle');

      // Subscriptions Tab + Folders + Bulk Select toggle
      await tester.tap(find.text('Subscriptions'));
      await tester.pumpAndSettle();
      expect(find.text('Acme Cloud Pro'), findsOneWidget);
      expect(find.text('Work Tools (1)'), findsOneWidget);
      await tester.tap(find.byTooltip('Bulk Select'));
      await tester.pumpAndSettle();
      expect(find.text('0 selected'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Subscriptions tab');

      // Calendar Tab
      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Statistics'), findsOneWidget);
      expect(find.byTooltip('Copy iCal Feed URL'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Calendar tab');

      // Stats Tab
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Overall Statistics'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Stats tab');

      // Settings Tab + Admin Settings Card + Sub-Screens
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Account'), findsOneWidget);
      expect(find.text('Admin Settings'), findsOneWidget);

      // Open Profile Screen & back
      await tester.tap(find.text('Profile & Account'));
      await tester.pumpAndSettle();
      expect(find.text('API Key Management'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Notifications Screen & back
      await tester.tap(find.text('Notification Settings'));
      await tester.pumpAndSettle();
      expect(find.text('General Notification Rules'), findsOneWidget);
      expect(find.text('Discord'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open AI Screen & back
      await tester.tap(find.text('AI Recommendations'));
      await tester.pumpAndSettle();
      expect(find.text('AI Providers'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Full Admin Panel & inspect all 5 Admin Tabs
      await tester.scrollUntilVisible(
        find.text('Open Full Admin Panel'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Open Full Admin Panel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Full Admin Panel'));
      await tester.pumpAndSettle();
      expect(find.text('Allow New User Registrations'), findsOneWidget);

      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();
      expect(find.text('TestMember'), findsOneWidget);

      await tester.tap(find.text('SMTP'));
      await tester.pumpAndSettle();
      expect(find.text('Send Test Email'), findsOneWidget);

      await tester.ensureVisible(find.text('OIDC / SSO'));
      await tester.tap(find.text('OIDC / SSO'));
      await tester.pumpAndSettle();
      expect(find.text('Enable OIDC / SSO Login'), findsOneWidget);

      await tester.ensureVisible(find.text('Maintenance'));
      await tester.tap(find.text('Maintenance'));
      await tester.pumpAndSettle();
      expect(find.text('checkforupdates'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Admin panel tabs');

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Switch Language -> Türkçe -> English in Settings
      await tester.scrollUntilVisible(
        find.text('Türkçe'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Türkçe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Türkçe'));
      await tester.pumpAndSettle();
      expect(controller.languageCode, 'tr');
      expect(await store.loadLanguageCode(), 'tr');
      expect(find.text('Ayarlar'), findsOneWidget);
      expect(find.text('Panel'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Turkish language switch');

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(controller.languageCode, 'en');
    },
  );

  testWidgets(
    'Non-admin user connects via API Key and does NOT see Admin Settings',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = _InMemoryStore();
      final mockHttp = _buildMockWallosHttp(userId: 2);
      final iconService = WallosIconSearchService(httpClient: mockHttp);
      final controller = WallosController(
        store: store,
        clientFactory: (WallosServerConfig cfg) =>
            WallosApiClient(config: cfg, httpClient: mockHttp),
        iconSearchService: iconService,
        authHttpClient: mockHttp,
      );
      addTearDown(controller.dispose);
      await controller.initialize();

      await tester.pumpWidget(WallosApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('connect_mode_apikey')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('connect_url_field')),
        'https://wallos.example.test',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('connect_apikey_field')),
        'test-api-key-1',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('connect_submit_button')),
      );
      await tester.pumpAndSettle();

      expect(controller.isConnected, isTrue);
      expect(controller.isAdmin, isFalse);
      expect(find.text('Hello, TestMember'), findsOneWidget);
      expect(find.text('Admin'), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Admin Settings'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
