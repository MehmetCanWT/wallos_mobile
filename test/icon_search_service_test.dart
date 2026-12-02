import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallos_mobile/features/wallos/data/icon_search_service.dart';

void main() {
  group('WallosIconSearchService', () {
    test(
      'searches selfh.st & dashboard-icons, skips light/dark variants, prepends domain favicon, and caches indexes',
      () async {
        var selfhstFetches = 0;
        var dashboardFetches = 0;

        final mockClient = MockClient((http.Request request) async {
          if (request.url.toString().contains('selfhst/icons')) {
            selfhstFetches++;
            return http.Response(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'Name': 'Nextcloud',
                  'Reference': 'nextcloud',
                  'PNG': 'Yes',
                },
                <String, dynamic>{
                  'Name': 'Only SVG Tool',
                  'Reference': 'svgonly',
                  'PNG': 'No',
                },
              ]),
              200,
            );
          }
          if (request.url.toString().contains('dashboard-icons')) {
            dashboardFetches++;
            return http.Response(
              jsonEncode(<String, dynamic>{
                'png': <String>[
                  'nextcloud.png',
                  'nextcloud-dark.png',
                  'nextcloud-light.png',
                  'acme-storage.png',
                ],
              }),
              200,
            );
          }
          return http.Response('Not found', 404);
        });

        final service = WallosIconSearchService(httpClient: mockClient);

        final results = await service.search('nextcloud');
        expect(results.length, 2);
        expect(
          results.any(
            (WallosIconCandidate c) =>
                c.source == 'selfh.st' &&
                c.url ==
                    'https://cdn.jsdelivr.net/gh/selfhst/icons/png/nextcloud.png',
          ),
          isTrue,
        );
        expect(
          results.any(
            (WallosIconCandidate c) =>
                c.source == 'dashboard-icons' &&
                c.url ==
                    'https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/nextcloud.png',
          ),
          isTrue,
        );
        expect(
          results.any((WallosIconCandidate c) => c.url.contains('-dark.png')),
          isFalse,
        );

        // Domain search adds high-res favicon first and hits cache without re-fetching
        final domainResults = await service.search('acme.example.test');
        expect(domainResults.first.source, 'favicon');
        expect(domainResults.first.url, contains('acme.example.test'));
        expect(
          domainResults.any(
            (WallosIconCandidate c) => c.name == 'acme-storage',
          ),
          isTrue,
        );
        expect(selfhstFetches, 1);
        expect(dashboardFetches, 1);
      },
    );
  });
}
