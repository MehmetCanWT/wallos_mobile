import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_api_client.dart';
import 'package:wallos_mobile/features/wallos/domain/models.dart';

void main() {
  group('WallosApiClient', () {
    test('normalizes URL and throws on empty URL', () {
      expect(
        WallosApiClient.normalizeBaseUrl('wallos.example.test///'),
        'https://wallos.example.test',
      );
      expect(
        WallosApiClient.normalizeBaseUrl('http://192.168.1.50:8282/'),
        'http://192.168.1.50:8282',
      );
      expect(
        () => WallosApiClient.normalizeBaseUrl('  '),
        throwsA(isA<WallosApiException>()),
      );
    });

    test(
      'parses Wallos subscriptions, user, settings, and handles errors',
      () async {
        final mockClient = MockClient((http.Request request) async {
          expect(
            request.url.queryParameters['api_key'] ??
                request.bodyFields['api_key'],
            'test-api-key-1',
          );

          if (request.url.path.endsWith('/api/status/version.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'version': 'v2.42.1',
                'version_number': '2.42.1',
              }),
              200,
            );
          }

          if (request.url.path.endsWith('/api/users/get_user.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'user': <String, dynamic>{
                  'id': 1,
                  'username': 'testuser',
                  'email': 'user@example.test',
                  'main_currency': 1,
                  'avatar': 'images/uploads/logos/avatars/default.png',
                  'language': 'tr',
                  'budget': 500.0,
                },
              }),
              200,
            );
          }

          if (request.url.path.endsWith(
            '/api/subscriptions/get_subscriptions.php',
          )) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'subscriptions': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 11,
                    'name': 'Acme Cloud',
                    'logo': '',
                    'price': 120.0,
                    'currency_id': 1,
                    'start_date': '2026-01-01',
                    'next_payment': '2026-12-15',
                    'cycle': 3,
                    'frequency': 1,
                    'auto_renew': 1,
                    'notes': 'Plan note',
                    'payment_method_id': 1,
                    'payer_user_id': 1,
                    'category_id': 1,
                    'notify': 1,
                    'notify_days_before': 2,
                    'url': 'https://acme.example.test',
                    'inactive': 0,
                    'category_name': 'Cloud',
                    'payer_user_name': 'Test Member',
                    'payment_method_name': 'TestCard',
                  },
                ],
              }),
              200,
            );
          }

          if (request.url.path.endsWith(
            '/api/subscriptions/set_subscriptions.php',
          )) {
            expect(request.method, 'POST');
            expect(request.bodyFields['action'], 'add');
            expect(request.bodyFields['name'], 'Beta Stream');
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'subscriptionId': 55,
              }),
              200,
            );
          }

          if (request.url.path.endsWith('/api/subscriptions/mark_paid.php')) {
            expect(request.method, 'POST');
            expect(request.bodyFields['id'], '11');
            return http.Response(
              jsonEncode(<String, dynamic>{'success': true}),
              200,
            );
          }

          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': false,
              'title': 'Invalid API key',
            }),
            200,
          );
        });

        final client = WallosApiClient(
          config: const WallosServerConfig(
            baseUrl: 'https://wallos.example.test',
            apiKey: 'test-api-key-1',
          ),
          httpClient: mockClient,
        );

        expect(await client.getVersion(), 'v2.42.1');
        final user = await client.getUser();
        expect(user.username, 'testuser');
        expect(user.budget, 500.0);

        final subs = await client.getSubscriptions();
        expect(subs.length, 1);
        expect(subs.first.name, 'Acme Cloud');
        expect(subs.first.billingCycleLabel(), 'Monthly');
        expect(subs.first.billingCycleLabel(lang: 'tr'), 'Aylık');

        final addedId = await client.addSubscription(
          const WallosSubscriptionDraft(
            name: 'Beta Stream',
            price: 49.9,
            currencyId: 1,
            cycle: 3,
            frequency: 1,
            nextPayment: '2026-12-20',
          ),
        );
        expect(addedId, 55);

        await client.markPaid(11);
        await expectLater(
          client.getCategories(),
          throwsA(isA<WallosApiException>()),
        );
      },
    );

    test(
      'calls currency, payment method, fixer, notification, and admin APIs',
      () async {
        final mockClient = MockClient((http.Request request) async {
          final p = request.url.path;
          if (p.endsWith('/api/fixer/get_fixer.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'fixer': <String, dynamic>{
                  'provider': 2,
                  'provider_name': 'Frankfurter',
                  'api_key': '',
                },
              }),
              200,
            );
          }
          if (p.endsWith('/api/fixer/set_fixer.php')) {
            expect(request.bodyFields['provider'], '2');
            return http.Response(
              jsonEncode(<String, dynamic>{'success': true}),
              200,
            );
          }
          if (p.endsWith('/api/currencies/set_currencies.php')) {
            expect(request.bodyFields['action'], 'add');
            expect(request.bodyFields['code'], 'EUR');
            return http.Response(
              jsonEncode(<String, dynamic>{'success': true}),
              200,
            );
          }
          if (p.endsWith('/api/payment_methods/set_payment_methods.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{'success': true}),
              200,
            );
          }
          if (p.endsWith('/api/notifications/get_notification_settings.php')) {
            return http.Response.bytes(
              utf8.encode(
                jsonEncode(<String, dynamic>{
                  'success': true,
                  'notification_settings': <String, dynamic>{
                    'days': 3,
                    'email_notifications': <String, dynamic>{'enabled': 1},
                    'discord_notifications': <String, dynamic>{'enabled': 0},
                    'telegram_notifications': <String, dynamic>{'enabled': 1},
                  },
                }),
              ),
              200,
              headers: const <String, String>{
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }
          if (p.endsWith('/api/admin/get_admin_settings.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'admin_settings': <String, dynamic>{
                  'registrations_open': 1,
                  'max_users': 50,
                  'require_email_verification': 0,
                  'server_url': 'https://wallos.example.test',
                  'login_disabled': 0,
                  'update_notification': 1,
                  'oidc_oauth_enabled': 0,
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode(<String, dynamic>{'success': true}),
            200,
          );
        });

        final client = WallosApiClient(
          config: const WallosServerConfig(
            baseUrl: 'https://wallos.example.test',
            apiKey: 'test-api-key-1',
          ),
          httpClient: mockClient,
        );

        final fixer = await client.getFixer();
        expect(fixer, isNotNull);
        expect(fixer!.provider, 2);
        expect(fixer.providerName, 'Frankfurter');
        await client.setFixer(provider: 2);

        await client.addCurrency(
          name: 'Euro',
          symbol: '€',
          code: 'eur',
          rate: 1.0,
        );
        await client.addPaymentMethod(name: 'TestCard2');
        await client.togglePaymentMethod(id: 1, enabled: false);

        final notif = await client.getNotificationSettings();
        expect(notif, isNotNull);
        expect(notif!.days, 3);
        expect(notif.enabledChannels, <String>['Email', 'Telegram']);

        final admin = await client.getAdminSettings();
        expect(admin, isNotNull);
        expect(admin!.maxUsers, 50);
        expect(admin.registrationsOpen, isTrue);
      },
    );

    test(
      'computes next payment date across billing cycles matching Wallos JS',
      () {
        final refToday = DateTime(2026, 12, 3);
        expect(
          computeNextPaymentDate(
            startDate: DateTime(2026, 10, 15),
            cycle: 3,
            frequency: 1,
            referenceToday: refToday,
          ),
          DateTime(2026, 12, 15),
        );
        expect(
          computeNextPaymentDate(
            startDate: DateTime(2024, 12, 1),
            cycle: 4,
            frequency: 1,
            referenceToday: refToday,
          ),
          DateTime(2027, 12, 1),
        );
        expect(
          computeNextPaymentDate(
            startDate: DateTime(2026, 12, 17),
            cycle: 3,
            frequency: 1,
            referenceToday: refToday,
          ),
          DateTime(2027, 1, 17),
        );
        expect(
          computeNextPaymentDate(
            startDate: DateTime(2026, 1, 10),
            cycle: 5,
            frequency: 1,
            referenceToday: refToday,
          ),
          DateTime(2026, 1, 10),
        );
      },
    );

    test(
      'retries transient ClientException and redacts api_key in sanitized error messages',
      () async {
        var attempts = 0;
        final mockClient = MockClient((http.Request request) async {
          expect(request.headers['Connection'], 'close');
          attempts++;
          if (attempts == 1) {
            throw http.ClientException(
              'Connection closed before full header was received',
              request.url,
            );
          }
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'version': 'v2.43.0',
            }),
            200,
          );
        });

        final client = WallosApiClient(
          config: const WallosServerConfig(
            baseUrl: 'https://wallos.example.test',
            apiKey: 'test-api-key-1',
          ),
          httpClient: mockClient,
        );

        expect(await client.getVersion(), 'v2.43.0');
        expect(attempts, 2);

        final sanitized = WallosApiClient.sanitizeErrorMessage(
          http.ClientException(
            'Connection closed before full header was received',
            Uri.parse(
              'https://wallos.example.test/api/currencies/get_currencies.php?api_key=test-token-1',
            ),
          ),
        );
        expect(sanitized, isNot(contains('test-token-1')));
      },
    );

    test('computes monthly conversion and cycle progress accurately', () {
      const currencies = <int, WallosCurrency>{
        1: WallosCurrency(
          id: 1,
          name: 'Turkish Lira',
          symbol: '₺',
          code: 'TRY',
          rate: 35.0,
        ),
        2: WallosCurrency(
          id: 2,
          name: 'US Dollar',
          symbol: r'$',
          code: 'USD',
          rate: 1.0,
        ),
      };
      final yearlyUsdSub = WallosSubscription(
        id: 2,
        name: 'Gamma Dev',
        logo: 'gamma.png',
        price: 120.0,
        currencyId: 2,
        cycle: 4,
        frequency: 1,
        autoRenew: true,
        inactive: false,
        nextPayment: DateTime(2026, 12, 20),
      );

      final monthlyTry = yearlyUsdSub.monthlyEquivalentPrice(
        currenciesById: currencies,
        mainCurrencyId: 1,
      );
      // 120 USD * 35 = 4200 TRY / 12 months = 350 TRY
      expect(monthlyTry, closeTo(350.0, 0.01));
      expect(
        yearlyUsdSub.resolvedLogoUrl('https://wallos.example.test'),
        'https://wallos.example.test/images/uploads/logos/gamma.png',
      );
      expect(
        yearlyUsdSub.progressPercent(DateTime(2026, 12, 3)),
        greaterThan(0.9),
      );
    });
  });
}
