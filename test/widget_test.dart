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

  @override
  Future<void> clearConfig() async => _config = null;

  @override
  Future<WallosServerConfig?> loadConfig() async => _config;

  @override
  Future<ThemeMode> loadThemeMode() async => _themeMode;

  @override
  Future<void> saveConfig(WallosServerConfig config) async => _config = config;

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
    'Wallos connects with API key, toggles dark mode, and navigates all 5 tabs cleanly at 360x780',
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

      // Connect screen initially
      expect(find.text('Self-Hosted Wallos Bağlantısı'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'https://wallos.example.test',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'test-api-key-1',
      );
      await tester.tap(find.text('Bağlan'));
      await tester.pumpAndSettle();

      expect(controller.errorMessage, isNull);
      expect(controller.isConnected, isTrue);
      // Dashboard Tab
      expect(find.text('Merhaba, TestUser'), findsOneWidget);
      expect(find.text('Acme Cloud Pro'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Dashboard tab');

      // Toggle Dark Mode from Header
      await tester.tap(find.byTooltip('Koyu Mod'));
      await tester.pumpAndSettle();
      expect(controller.themeMode, ThemeMode.dark);
      expect(tester.takeException(), isNull, reason: 'Dark mode toggle');

      // Abonelikler Tab
      await tester.tap(find.text('Abonelikler'));
      await tester.pumpAndSettle();
      expect(find.text('Acme Cloud Pro'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Abonelikler tab');

      // Takvim Tab
      await tester.tap(find.text('Takvim'));
      await tester.pumpAndSettle();
      expect(find.text('Aylık İstatistikler'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Takvim tab');

      // İstatistik Tab
      await tester.tap(find.text('İstatistik'));
      await tester.pumpAndSettle();
      expect(find.text('Genel İstatistikler'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'İstatistik tab');

      // Ayarlar Tab
      await tester.tap(find.text('Ayarlar'));
      await tester.pumpAndSettle();
      expect(find.text('Görünüm ve Tema'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Ayarlar tab');

      await tester.scrollUntilVisible(
        find.text('İkon ve Logo Ayarları'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('İkon ve Logo Ayarları'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Yönetici (Admin) Ayarları'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Yönetici (Admin) Ayarları'), findsOneWidget);

      // Panel + Add Subscription modal (auto next date + icon search)
      await tester.tap(find.text('Panel'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abonelik Ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni Abonelik Ekle'), findsOneWidget);
      expect(find.text('Otomatik Hesapla'), findsOneWidget);
      expect(find.text('İkon Ara'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Subscription form');
    },
  );
}
