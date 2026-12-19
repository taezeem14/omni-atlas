import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/topic_model.dart';

/// Offline-first in-memory repository for all bundled OmniAtlas topics.
class TopicRepository {
  TopicRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const List<String> assetFiles = [
    'assets/data/biology.json',
    'assets/data/chemistry.json',
    'assets/data/physics.json',
    'assets/data/math.json',
    'assets/data/humanities.json',
    'assets/data/cs_languages.json',
  ];

  final AssetBundle _bundle;
  final Map<String, TopicItem> _byId = {};
  final Map<String, List<TopicItem>> _bySubject = {};
  List<TopicItem> _all = const [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<TopicItem> get allTopics => _all;
  int get totalCount => _all.length;
  int get totalMcqCount =>
      _all.fold(0, (sum, topic) => sum + topic.mcqs.length);

  /// Loads and caches all bundled JSON files once for 0ms lookup.
  Future<void> loadAll() async {
    if (_loaded) return;

    final loadedItems = <TopicItem>[];
    for (final path in assetFiles) {
      final raw = await _bundle.loadString(path);
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          loadedItems.add(TopicItem.fromJson(entry));
        }
      }
    }
    _index(loadedItems);
  }

  /// Directly seeds topics (useful for unit tests without asset bundles).
  void loadFromTopics(List<TopicItem> topics) => _index(topics);

  void _index(List<TopicItem> items) {
    _byId.clear();
    _bySubject.clear();
    for (final item in items) {
      _byId[item.id] = item;
      _bySubject.putIfAbsent(item.subject, () => []).add(item);
    }
    _all = List<TopicItem>.unmodifiable(items);
    _loaded = true;
  }

  TopicItem? getById(String id) => _byId[id];

  List<TopicItem> getBySubject(String subject) =>
      List<TopicItem>.unmodifiable(_bySubject[subject] ?? const []);

  int countForSubject(String subject) => _bySubject[subject]?.length ?? 0;

  /// Resolves cross-subject related topic IDs safely.
  List<TopicItem> getRelated(List<String> ids) {
    final results = <TopicItem>[];
    for (final id in ids) {
      final match = _byId[id];
      if (match != null) results.add(match);
    }
    return results;
  }

  /// Instant multi-field fuzzy search across titles, subtitles, TL;DRs,
  /// formulas, equations, and tags.
  List<TopicItem> search(String rawQuery, {String? subjectFilter}) {
    final query = rawQuery.trim().toLowerCase();
    final source = subjectFilter == null ? _all : getBySubject(subjectFilter);
    if (query.isEmpty) return source;

    final tokens = query
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList(growable: false);

    final scored = <({TopicItem item, int score})>[];
    for (final item in source) {
      final score = _scoreTopic(item, query, tokens);
      if (score > 0) {
        scored.add((item: item, score: score));
      }
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.item.title.compareTo(b.item.title);
    });

    return scored.map((entry) => entry.item).toList(growable: false);
  }

  int _scoreTopic(TopicItem item, String fullQuery, List<String> tokens) {
    final title = item.title.toLowerCase();
    final subtitle = item.subtitle.toLowerCase();
    final symbol = item.elementSymbol?.toLowerCase() ?? '';
    final atomic = item.atomicNumber?.toString() ?? '';
    final tldr = item.tldr.toLowerCase();
    final tags = item.tags.map((t) => t.toLowerCase()).join(' ');
    final formulas = [
      ...item.flowsOrFormulas,
      ...item.latexFormulas,
    ].join(' ').toLowerCase();
    final corpus = '$title $subtitle $symbol $atomic $tldr $tags $formulas ${item.subject}';

    var score = 0;

    if (title == fullQuery || symbol == fullQuery || atomic == fullQuery) {
      score += 120;
    } else if (title.startsWith(fullQuery)) {
      score += 80;
    } else if (title.contains(fullQuery)) {
      score += 55;
    }

    if (subtitle.contains(fullQuery)) score += 30;
    if (tags.contains(fullQuery)) score += 28;
    if (formulas.contains(fullQuery)) score += 22;
    if (tldr.contains(fullQuery)) score += 16;

    // Token-level match + lightweight subsequence check for fuzzy recall.
    var matchedAllTokens = true;
    for (final token in tokens) {
      if (corpus.contains(token)) {
        score += 12;
      } else if (_isSubsequence(token, title)) {
        score += 5;
      } else {
        matchedAllTokens = false;
      }
    }

    if (!matchedAllTokens && score < 20) {
      return 0;
    }
    return score;
  }

  bool _isSubsequence(String needle, String haystack) {
    if (needle.length < 3 || needle.length > haystack.length) return false;
    var i = 0;
    for (var j = 0; j < haystack.length && i < needle.length; j++) {
      if (needle.codeUnitAt(i) == haystack.codeUnitAt(j)) {
        i++;
      }
    }
    return i == needle.length;
  }
}
