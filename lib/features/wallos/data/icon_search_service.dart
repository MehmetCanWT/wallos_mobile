import 'dart:convert';

import 'package:http/http.dart' as http;

enum IconSearchSource { all, selfhst, dashboardIcons }

class WallosIconCandidate {
  const WallosIconCandidate({
    required this.name,
    required this.url,
    required this.source,
  });

  final String name;
  final String url;
  final String source;
}

class WallosIconSearchService {
  WallosIconSearchService({http.Client? httpClient})
    : _http = httpClient ?? http.Client(),
      _ownsClient = httpClient == null;

  static const int maxResults = 24;
  static const String _selfhstIndexUrl =
      'https://cdn.jsdelivr.net/gh/selfhst/icons/index.json';
  static const String _dashboardIconsIndexUrl =
      'https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/tree.json';

  final http.Client _http;
  final bool _ownsClient;

  List<Map<String, String>>? _cachedSelfhst;
  List<String>? _cachedDashboardFiles;

  void clearCache() {
    _cachedSelfhst = null;
    _cachedDashboardFiles = null;
  }

  void close() {
    if (_ownsClient) {
      _http.close();
    }
  }

  Future<List<WallosIconCandidate>> search(
    String rawQuery, {
    IconSearchSource source = IconSearchSource.all,
  }) async {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return const <WallosIconCandidate>[];

    final results = <WallosIconCandidate>[];
    final seenUrls = <String>{};

    // High-res domain favicon candidate when input looks like a hostname/URL
    final host = _extractDomain(query);
    if (host != null) {
      final faviconUrl =
          'https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://$host&size=256';
      seenUrls.add(faviconUrl);
      results.add(
        WallosIconCandidate(name: host, url: faviconUrl, source: 'favicon'),
      );
    }

    final termForIndex = host != null ? host.split('.').first : query;

    if (source == IconSearchSource.all || source == IconSearchSource.selfhst) {
      final items = await _loadSelfhstIndex();
      for (final item in items) {
        final name = item['name'] ?? '';
        final slug = item['slug'] ?? '';
        if (slug.isEmpty) continue;
        if (!name.toLowerCase().contains(termForIndex) &&
            !slug.toLowerCase().contains(termForIndex)) {
          continue;
        }
        final url = 'https://cdn.jsdelivr.net/gh/selfhst/icons/png/$slug.png';
        if (seenUrls.add(url)) {
          results.add(
            WallosIconCandidate(
              name: name.isNotEmpty ? name : slug,
              url: url,
              source: 'selfh.st',
            ),
          );
        }
      }
    }

    if (source == IconSearchSource.all ||
        source == IconSearchSource.dashboardIcons) {
      final files = await _loadDashboardIconsIndex();
      for (final file in files) {
        final slug = file.replaceFirst(
          RegExp(r'\.png$', caseSensitive: false),
          '',
        );
        if (RegExp(r'-(light|dark)$', caseSensitive: false).hasMatch(slug)) {
          continue;
        }
        if (!slug.toLowerCase().contains(termForIndex)) {
          continue;
        }
        final url =
            'https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/$file';
        if (seenUrls.add(url)) {
          results.add(
            WallosIconCandidate(
              name: slug,
              url: url,
              source: 'dashboard-icons',
            ),
          );
        }
      }
    }

    // Prefer favicon first (if domain input), then shorter/closer names
    results.sort((WallosIconCandidate a, WallosIconCandidate b) {
      if (a.source == 'favicon' && b.source != 'favicon') return -1;
      if (b.source == 'favicon' && a.source != 'favicon') return 1;
      return a.url.length.compareTo(b.url.length);
    });

    if (results.length > maxResults) {
      return results.sublist(0, maxResults);
    }
    return results;
  }

  String? _extractDomain(String input) {
    final cleaned = input
        .replaceFirst(RegExp(r'^https?://'), '')
        .split('/')
        .first
        .trim();
    if (cleaned.contains(' ') || !cleaned.contains('.')) return null;
    if (RegExp(r'^[a-z0-9.-]+\.[a-z]{2,}$').hasMatch(cleaned)) {
      return cleaned;
    }
    return null;
  }

  Future<List<Map<String, String>>> _loadSelfhstIndex() async {
    if (_cachedSelfhst != null) return _cachedSelfhst!;
    try {
      final resp = await _http
          .get(Uri.parse(_selfhstIndexUrl))
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200) return const <Map<String, String>>[];
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is! List<dynamic>) return const <Map<String, String>>[];
      final out = <Map<String, String>>[];
      for (final entry in decoded) {
        if (entry is! Map<String, dynamic>) continue;
        final pngFlag = entry['PNG']?.toString() ?? '';
        final slug = entry['Reference']?.toString().trim() ?? '';
        final name = entry['Name']?.toString().trim() ?? '';
        if (pngFlag == 'Yes' && slug.isNotEmpty) {
          out.add(<String, String>{'name': name, 'slug': slug});
        }
      }
      _cachedSelfhst = out;
      return out;
    } catch (_) {
      return const <Map<String, String>>[];
    }
  }

  Future<List<String>> _loadDashboardIconsIndex() async {
    if (_cachedDashboardFiles != null) return _cachedDashboardFiles!;
    try {
      final resp = await _http
          .get(Uri.parse(_dashboardIconsIndexUrl))
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200) return const <String>[];
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is! Map<String, dynamic>) return const <String>[];
      final pngList = decoded['png'];
      if (pngList is! List<dynamic>) return const <String>[];
      final files = pngList
          .map((dynamic e) => e?.toString().trim() ?? '')
          .where((String s) => s.endsWith('.png'))
          .toList();
      _cachedDashboardFiles = files;
      return files;
    } catch (_) {
      return const <String>[];
    }
  }
}
