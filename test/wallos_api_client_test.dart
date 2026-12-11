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

    test('fetches login options and handles password + TOTP login', () async {
      var attempt = 0;
      final mockClient = MockClient((http.Request request) async {
        if (request.url.path.endsWith('/api/users/login_options.php')) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'password_login': true,
              'sso_name': 'TestSSO',
              'registration': false,
              'password_reset': true,
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/api/users/login.php')) {
          attempt++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['username'], 'testuser');
          expect(body['password'], 'test-pass-1');
          if (attempt == 1) {
            expect(body.containsKey('totp_code'), isFalse);
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': false,
                'title': 'Two-factor code required',
                'code': 'totp_required',
                'message': 'Send totp_code',
              }),
              200,
            );
          }
          expect(body['totp_code'], '123456');
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'api_key': 'test-token-1',
              'username': 'testuser',
            }),
            200,
          );
        }
        return http.Response('{"success":false}', 404);
      });

      final opts = await WallosApiClient.fetchLoginOptions(
        'https://wallos.example.test',
        httpClient: mockClient,
      );
      expect(opts, isNotNull);
      expect(opts!.passwordLogin, isTrue);
      expect(opts.ssoName, 'TestSSO');
      expect(opts.passwordReset, isTrue);

      await expectLater(
        WallosApiClient.loginWithPassword(
          rawBaseUrl: 'https://wallos.example.test',
          username: 'testuser',
          password: 'test-pass-1',
          httpClient: mockClient,
        ),
        throwsA(
          isA<WallosApiException>().having(
            (WallosApiException e) => e.code,
            'code',
            'totp_required',
          ),
        ),
      );

      final result = await WallosApiClient.loginWithPassword(
        rawBaseUrl: 'https://wallos.example.test',
        username: 'testuser',
        password: 'test-pass-1',
        totpCode: '123456',
        httpClient: mockClient,
      );
      expect(result.apiKey, 'test-token-1');
      expect(result.username, 'testuser');
    });

    test(
      'parses Wallos subscriptions, user, settings, and sends X-API-Key header',
      () async {
        final mockClient = MockClient((http.Request request) async {
          expect(request.headers['X-API-Key'], 'test-api-key-1');

          if (request.url.path.endsWith('/api/status/version.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'version': 'v2.45.0',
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
                  'firstname': 'Test',
                  'lastname': 'Admin',
                  'email': 'user@example.test',
                  'main_currency': 1,
                  'avatar': 'images/uploads/logos/avatars/default.png',
                  'language': 'tr',
                  'budget': 500.0,
                  'totp_enabled': 1,
                },
              }),
              200,
            );
          }

          if (request.url.path.endsWith(
            '/api/subscriptions/get_subscriptions.php',
          )) {
            expect(request.url.queryParameters['convert_currency'], 'false');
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
                    'folder_id': 3,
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
            expect(request.bodyFields['category_id'], '1,2');
            expect(request.bodyFields['folder_id'], '3');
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

        expect(await client.getVersion(), 'v2.45.0');
        final user = await client.getUser();
        expect(user.username, 'testuser');
        expect(user.isAdmin, isTrue);
        expect(user.displayName, 'Test Admin');
        expect(user.totpEnabled, isTrue);

        final subs = await client.getSubscriptions();
        expect(subs.length, 1);
        expect(subs.first.name, 'Acme Cloud');
        expect(subs.first.folderId, 3);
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
            categoryIds: <int>[1, 2],
            folderId: 3,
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
      'calls folders, clone, renew, bulk_edit, notifications, AI, and all admin APIs',
      () async {
        final mockClient = MockClient((http.Request request) async {
          final p = request.url.path;
          if (p.endsWith('/api/folders/get_folders.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'folders': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 3,
                    'name': 'Work',
                    'color': '#2563eb',
                    'order': 1,
                    'count': 2,
                  },
                ],
              }),
              200,
            );
          }
          if (p.endsWith('/api/subscriptions/clone.php')) {
            expect(request.bodyFields['id'], '11');
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'subscriptionId': 99,
              }),
              200,
            );
          }
          if (p.endsWith('/api/subscriptions/bulk_edit.php')) {
            expect(request.bodyFields['ids'], '1,2');
            expect(request.bodyFields['action'], 'enable_notifications');
            return http.Response(
              jsonEncode(<String, dynamic>{'success': true, 'count': 2}),
              200,
            );
          }
          if (p.endsWith('/api/currencies/update_rates.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'message': 'Rates updated successfully.',
              }),
              200,
            );
          }
          if (p.endsWith('/api/notifications/set_notification_settings.php')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['channel'], 'discord');
            expect(body['enabled'], 1);
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'message': 'Saved',
              }),
              200,
            );
          }
          if (p.endsWith('/api/ai/get_ai.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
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
                    'id': 5,
                    'title': 'Consolidate Cloud',
                    'description': 'Merge two storage plans.',
                  },
                ],
              }),
              200,
            );
          }
          if (p.endsWith('/api/ai/get_models.php')) {
            // Ensure third-party api_key does not overwrite Wallos X-API-Key header
            expect(request.headers['X-API-Key'], 'test-api-key-1');
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['api_key'], 'provider-key-1');
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'models': <String>['model-a', 'model-b'],
              }),
              200,
            );
          }
          if (p.endsWith('/api/admin/get_admin_settings.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'current_version': 'v2.45.0',
                'unused_logos': 4,
                'managed_fields': <String, String>{'max_users': 'MAX_USERS'},
                'admin_settings': <String, dynamic>{
                  'registrations_open': 1,
                  'max_users': 50,
                  'require_email_verification': 0,
                  'server_url': 'https://wallos.example.test',
                  'smtp_address': 'smtp.example.test',
                  'smtp_port': 587,
                  'encryption': 'tls',
                  'smtp_password': '********',
                  'login_disabled': 0,
                  'update_notification': 1,
                  'oidc_oauth_enabled': 1,
                },
              }),
              200,
            );
          }
          if (p.endsWith('/api/admin/get_users.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'users': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 1,
                    'username': 'admin',
                    'email': 'admin@example.test',
                  },
                  <String, dynamic>{
                    'id': 2,
                    'username': 'member1',
                    'email': 'm1@example.test',
                  },
                ],
              }),
              200,
            );
          }
          if (p.endsWith('/api/admin/get_oidc_settings.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'oidc_enabled': 1,
                'managed_fields': <String, String>{},
                'oidc_settings': <String, dynamic>{
                  'name': 'TestOIDC',
                  'client_id': 'client-1',
                  'client_secret': '********',
                  'auth_style': 'auto',
                },
              }),
              200,
            );
          }
          if (p.endsWith('/api/admin/run_job.php')) {
            expect(request.bodyFields['job'], 'checkforupdates');
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'output': 'Up to date',
              }),
              200,
            );
          }
          if (p.endsWith('/api/admin/delete_unused_logos.php')) {
            return http.Response(
              jsonEncode(<String, dynamic>{'success': true, 'count': 4}),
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

        final folders = await client.getFolders();
        expect(folders.length, 1);
        expect(folders.first.name, 'Work');

        expect(await client.cloneSubscription(11), 99);
        expect(
          await client.bulkEditSubscriptions(
            ids: <int>[1, 2],
            action: 'enable_notifications',
          ),
          2,
        );
        expect(
          await client.updateCurrencyRates(),
          'Rates updated successfully.',
        );
        await client.toggleNotificationChannel(
          channel: 'discord',
          enabled: true,
        );

        final ai = await client.getAiState();
        expect(ai, isNotNull);
        expect(ai!.isEnabled, isTrue);
        expect(ai.recommendations.length, 1);
        expect(
          await client.fetchAiModels(type: 'gemini', apiKey: 'provider-key-1'),
          <String>['model-a', 'model-b'],
        );

        final admin = await client.getAdminSettings();
        expect(admin, isNotNull);
        expect(admin!.maxUsers, 50);
        expect(admin.unusedLogos, 4);
        expect(admin.isManaged('max_users'), isTrue);
        expect(admin.smtpPasswordSet, isTrue);

        final users = await client.getAdminUsers();
        expect(users.length, 2);
        expect(users.first.isAdmin, isTrue);

        final oidc = await client.getOidcSettings();
        expect(oidc, isNotNull);
        expect(oidc!.enabled, isTrue);
        expect(oidc.name, 'TestOIDC');
        expect(oidc.clientSecretSet, isTrue);

        expect(await client.runAdminJob('checkforupdates'), 'Up to date');
        expect(await client.deleteUnusedLogos(), 4);
      },
    );

    test(
      'does not retry POST mutations and redacts sensitive fields in errors',
      () async {
        var getAttempts = 0;
        var postAttempts = 0;
        final mockClient = MockClient((http.Request request) async {
          if (request.method == 'GET') {
            getAttempts++;
            if (getAttempts == 1) {
              throw http.ClientException(
                'Connection closed before full header was received',
                request.url,
              );
            }
            return http.Response(
              jsonEncode(<String, dynamic>{
                'success': true,
                'version': 'v2.45.0',
              }),
              200,
            );
          }
          postAttempts++;
          throw http.ClientException(
            'Connection closed before full header was received',
            request.url,
          );
        });

        final client = WallosApiClient(
          config: const WallosServerConfig(
            baseUrl: 'https://wallos.example.test',
            apiKey: 'test-api-key-1',
          ),
          httpClient: mockClient,
        );

        expect(await client.getVersion(), 'v2.45.0');
        expect(getAttempts, 2);

        await expectLater(
          client.markPaid(11),
          throwsA(isA<WallosApiException>()),
        );
        expect(postAttempts, 1);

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
