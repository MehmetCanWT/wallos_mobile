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
  Future<void> saveThemeMode(ThemeMode mode) async => _themeMode = mode;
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

MockClient _buildMockWallosHttp() {
  return MockClient((http.Request req) async {
    final p = req.url.path;
    if (p.endsWith('/api/status/version.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'version': 'v2.42.1',
      });
    }
    if (p.endsWith('/api/users/get_user.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'user': <String, dynamic>{
          'id': 1,
          'username': 'TestUser',
          'email': 'test@example.test',
          'main_currency': 1,
          'avatar': '',
          'language': 'tr',
          'budget': 1000.0,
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
            'rate': 1.0,
          },
        ],
      });
    }
    if (p.endsWith('/api/categories/get_categories.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'categories': <Map<String, dynamic>>[
          <String, dynamic>{'id': 1, 'name': 'Yazılım', 'order': 1},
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
    if (p.endsWith('/api/subscriptions/get_monthly_cost.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'monthly_cost': '149.90',
        'currency_code': 'TRY',
        'currency_symbol': '₺',
      });
    }
    if (p.endsWith('/api/subscriptions/get_period_budget.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'period_budget': 1000.0,
        'amount_needed_full_period': 149.9,
        'period_label': 'Aralık 2026',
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
        },
      });
    }
    if (p.endsWith('/api/admin/get_admin_settings.php')) {
      return _jsonResp(<String, dynamic>{
        'success': true,
        'admin_settings': <String, dynamic>{
          'registrations_open': 1,
          'max_users': 25,
          'require_email_verification': 0,
          'server_url': 'https://wallos.example.test',
          'login_disabled': 0,
          'update_notification': 1,
          'oidc_oauth_enabled': 0,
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
            'price': 149.90,
            'currency_id': 1,
            'start_date': '2026-01-01',
            'next_payment': '2026-12-20',
            'cycle': 3,
            'frequency': 1,
            'auto_renew': 1,
            'category_id': 1,
            'category_name': 'Yazılım',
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
    'Wallos defaults to English, toggles dark mode and Turkish i18n, and navigates all 5 tabs cleanly at 360x780',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = _InMemoryStore();
      final mockHttp = _buildMockWallosHttp();
      final iconService = WallosIconSearchService(httpClient: mockHttp);
      final controller = WallosController(
        store: store,
        clientFactory: (WallosServerConfig cfg) =>
            WallosApiClient(config: cfg, httpClient: mockHttp),
        iconSearchService: iconService,
      );
      addTearDown(controller.dispose);
      await controller.initialize();

      await tester.pumpWidget(WallosApp(controller: controller));
      await tester.pumpAndSettle();

      // Connect screen initially in English (default)
      expect(controller.languageCode, 'en');
      expect(find.text('Connect to Self-Hosted Wallos'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'https://wallos.example.test',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'test-api-key-1',
      );
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();

      expect(controller.errorMessage, isNull);
      expect(controller.isConnected, isTrue);
      // Dashboard Tab
      expect(find.text('Hello, TestUser'), findsOneWidget);
      expect(find.text('Acme Cloud Pro'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Dashboard tab');

      // Toggle Dark Mode from Header
      await tester.tap(find.byTooltip('Dark Mode'));
      await tester.pumpAndSettle();
      expect(controller.themeMode, ThemeMode.dark);
      expect(tester.takeException(), isNull, reason: 'Dark mode toggle');

      // Subscriptions Tab
      await tester.tap(find.text('Subscriptions'));
      await tester.pumpAndSettle();
      expect(find.text('Acme Cloud Pro'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Subscriptions tab');

      // Calendar Tab
      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Statistics'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Calendar tab');

      // Stats Tab
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Overall Statistics'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Stats tab');

      // Settings Tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance & Theme'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Settings tab');

      // Switch Language -> Türkçe -> English at top of Settings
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
      expect(await store.loadLanguageCode(), 'en');
      expect(find.text('Dashboard'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Icon & Logo Settings'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Icon & Logo Settings'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Admin Settings'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Admin Settings'), findsOneWidget);

      // Dashboard + Add Subscription modal (auto next date + icon search)
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add Subscription'));
      await tester.pumpAndSettle();
      expect(find.text('Add Subscription'), findsOneWidget);
      expect(find.text('Auto Calculate'), findsOneWidget);
      expect(find.text('Find Icon'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Subscription form');
    },
  );
}
