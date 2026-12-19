import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/topic_model.dart';

@immutable
class WikiSummary {
  const WikiSummary({
    required this.title,
    required this.description,
    required this.extract,
    this.thumbnailUrl,
    this.pageUrl,
  });

  final String title;
  final String description;
  final String extract;
  final String? thumbnailUrl;
  final String? pageUrl;

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'extract': extract,
    'thumbnailUrl': thumbnailUrl,
    'pageUrl': pageUrl,
  };

  factory WikiSummary.fromCache(Map<String, dynamic> json) => WikiSummary(
    title: (json['title'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    extract: (json['extract'] ?? '').toString(),
    thumbnailUrl: json['thumbnailUrl']?.toString(),
    pageUrl: json['pageUrl']?.toString(),
  );

  /// Builds a full OmniAtlas TopicItem from a live Wikipedia article so any
  /// search result or "On This Day" card opens directly in OneGoSheet.
  TopicItem toTopicItem({String subject = 'humanities', String? yearLabel}) {
    final safeId = 'wiki_${title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
    final shortExtract = extract.length > 180
        ? '${extract.substring(0, 177).trimRight()}…'
        : extract;

    return TopicItem(
      id: safeId,
      subject: subject,
      title: title,
      subtitle: description.isNotEmpty ? description : 'Live Wikipedia Reference',
      tldr: shortExtract.isNotEmpty ? shortExtract : title,
      iconKey: 'globe',
      tags: ['wikipedia', 'live', ...title.toLowerCase().split(' ')],
      levels: DepthLevels(
        eli5: description.isNotEmpty
            ? '$title is $description. In simple terms: $shortExtract'
            : shortExtract,
        ncert: extract.isNotEmpty ? extract : 'No summary available offline.',
        pro: extract.isNotEmpty
            ? '$extract\n\nSource: Wikipedia REST API (${pageUrl ?? 'en.wikipedia.org'}).'
            : 'Connect to the internet to load the full encyclopedic extract.',
      ),
      keyFacts: [
        if (description.isNotEmpty) 'Classification: $description',
        'Retrieved live from Wikipedia REST API v1 and cached locally.',
        if (pageUrl != null) 'Canonical URL: $pageUrl',
      ],
      meta: {
        'isLiveWiki': true,
        if (thumbnailUrl != null) 'imageUrl': thumbnailUrl,
        if (pageUrl != null) 'pageUrl': pageUrl,
        'yearLabel': ?yearLabel,
      },
    );
  }
}

@immutable
class WikiSearchHit {
  const WikiSearchHit({
    required this.title,
    required this.snippet,
  });

  final String title;
  final String snippet;
}

@immutable
class OnThisDayEvent {
  const OnThisDayEvent({
    required this.year,
    required this.text,
    required this.articleTitle,
    this.thumbnailUrl,
  });

  final int year;
  final String text;
  final String articleTitle;
  final String? thumbnailUrl;
}

/// Real Wikipedia REST API v1 + MediaWiki Search client with local caching.
class WikiService {
  WikiService({http.Client? client, SharedPreferences? prefs})
    : _client = client ?? http.Client(),
      _prefs = prefs;

  static const _cachePrefix = 'omni_wiki_v2_';
  static const _headers = {
    'User-Agent': 'OmniAtlas/2.0 (Educational Android App; open-source)',
    'Accept': 'application/json',
  };

  final http.Client _client;
  final SharedPreferences? _prefs;
  final Map<String, WikiSummary> _memoryCache = {};

  Future<WikiSummary?> fetchSummary(String rawTitle) async {
    final normalized = rawTitle.trim();
    if (normalized.isEmpty) return null;

    final cacheKey = normalized.toLowerCase();
    if (_memoryCache.containsKey(cacheKey)) {
      return _memoryCache[cacheKey];
    }

    final diskRaw = _prefs?.getString('$_cachePrefix$cacheKey');
    if (diskRaw != null) {
      try {
        final cached = WikiSummary.fromCache(
          jsonDecode(diskRaw) as Map<String, dynamic>,
        );
        _memoryCache[cacheKey] = cached;
        return cached;
      } catch (_) {
        // Fall through to network refresh.
      }
    }

    try {
      final slug = Uri.encodeComponent(normalized.replaceAll(' ', '_'));
      final uri = Uri.https(
        'en.wikipedia.org',
        '/api/rest_v1/page/summary/$slug',
      );
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 7));

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final type = json['type']?.toString();
      if (type == 'disambiguation') return null;

      final thumbnail = json['thumbnail'] as Map<String, dynamic>?;
      final contentUrls = json['content_urls'] as Map<String, dynamic>?;
      final desktop = contentUrls?['desktop'] as Map<String, dynamic>?;

      final summary = WikiSummary(
        title: (json['title'] ?? normalized).toString(),
        description: (json['description'] ?? '').toString(),
        extract: (json['extract'] ?? '').toString(),
        thumbnailUrl: thumbnail?['source']?.toString(),
        pageUrl: desktop?['page']?.toString(),
      );

      _memoryCache[cacheKey] = summary;
      await _prefs?.setString(
        '$_cachePrefix$cacheKey',
        jsonEncode(summary.toJson()),
      );
      return summary;
    } catch (_) {
      return null;
    }
  }

  /// Searches all of English Wikipedia for topics beyond the offline bundle.
  Future<List<WikiSearchHit>> searchArticles(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    try {
      final uri = Uri.https('en.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': trimmed,
        'srlimit': '6',
        'format': 'json',
        'utf8': '1',
      });
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) return const [];

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final queryObj = data['query'] as Map<String, dynamic>?;
      final items = queryObj?['search'] as List<dynamic>? ?? const [];

      return items
          .whereType<Map<String, dynamic>>()
          .map((item) {
            final rawSnippet = (item['snippet'] ?? '').toString();
            return WikiSearchHit(
              title: (item['title'] ?? '').toString(),
              snippet: _stripHtml(rawSnippet),
            );
          })
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  /// Fetches a real historical milestone for today's date from Wikipedia.
  Future<List<OnThisDayEvent>> fetchOnThisDay() async {
    try {
      final now = DateTime.now();
      final mm = now.month.toString().padLeft(2, '0');
      final dd = now.day.toString().padLeft(2, '0');
      final uri = Uri.https(
        'en.wikipedia.org',
        '/api/rest_v1/feed/onthisday/selected/$mm/$dd',
      );
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 7));

      if (response.statusCode != 200) return const [];

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final selected = json['selected'] as List<dynamic>? ?? const [];

      final events = <OnThisDayEvent>[];
      for (final raw in selected.take(8)) {
        if (raw is! Map<String, dynamic>) continue;
        final pages = raw['pages'] as List<dynamic>? ?? const [];
        final firstPage = pages.isNotEmpty && pages.first is Map<String, dynamic>
            ? pages.first as Map<String, dynamic>
            : null;
        final thumb = firstPage?['thumbnail'] as Map<String, dynamic>?;
        final pageTitle = firstPage?['titles'] is Map<String, dynamic>
            ? ((firstPage!['titles'] as Map<String, dynamic>)['normalized'] ??
                      firstPage['title'] ??
                      '')
                  .toString()
            : (firstPage?['title'] ?? '').toString();

        events.add(
          OnThisDayEvent(
            year: (raw['year'] as num?)?.toInt() ?? 0,
            text: (raw['text'] ?? '').toString(),
            articleTitle: pageTitle,
            thumbnailUrl: thumb?['source']?.toString(),
          ),
        );
      }
      // Prefer events with photography first for the Explore hero card.
      events.sort((a, b) {
        final aHasImg = a.thumbnailUrl != null ? 0 : 1;
        final bHasImg = b.thumbnailUrl != null ? 0 : 1;
        return aHasImg.compareTo(bHasImg);
      });
      return events;
    } catch (_) {
      return const [];
    }
  }

  Future<void> clearCache() async {
    _memoryCache.clear();
    final prefs = _prefs;
    if (prefs == null) return;
    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith(_cachePrefix))
        .toList(growable: false);
    for (final k in keys) {
      await prefs.remove(k);
    }
  }

  int get cachedEntryCount {
    final diskCount =
        _prefs?.getKeys().where((k) => k.startsWith(_cachePrefix)).length ?? 0;
    return diskCount > _memoryCache.length ? diskCount : _memoryCache.length;
  }

  String _stripHtml(String input) => input
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ');
}
