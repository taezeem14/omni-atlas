import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/topic_repository.dart';
import '../models/topic_model.dart';
import '../services/trivia_service.dart';
import '../services/tts_service.dart';
import '../services/wiki_service.dart';

/// Overridden in `main()` after SharedPreferences initializes.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Singleton offline repository populated before `runApp`.
final topicRepositoryProvider = Provider<TopicRepository>((ref) {
  throw UnimplementedError('topicRepositoryProvider must be overridden');
});

/// Singleton offline Text-to-Speech service.
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.dispose);
  return service;
});

/// Live Wikipedia REST API v1 + MediaWiki Search client with local caching.
final wikiServiceProvider = Provider<WikiService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return WikiService(prefs: prefs);
});

/// Live Open Trivia DB quiz client.
final triviaServiceProvider = Provider<TriviaService>((ref) {
  return TriviaService();
});

/// Cached Wikipedia summary lookup for any topic title.
final wikiSummaryProvider = FutureProvider.family<WikiSummary?, String>((
  ref,
  title,
) async {
  return ref.watch(wikiServiceProvider).fetchSummary(title);
});

/// Live historical "On This Day" feed from Wikipedia for the Explore hero card.
final onThisDayProvider = FutureProvider<List<OnThisDayEvent>>((ref) async {
  return ref.watch(wikiServiceProvider).fetchOnThisDay();
});

/// Active bottom-navigation tab index.
final navIndexProvider = StateProvider<int>((ref) => 0);

/// Active TTS topic ID so only the currently spoken topic shows "Stop".
final speakingTopicIdProvider = StateProvider<String?>((ref) => null);

/// Persisted preferred explanation depth (`ELI5` / `NCERT` / `Deep Dive`).
class DepthLevelNotifier extends Notifier<DepthLevel> {
  static const _prefKey = 'omni_atlas_depth_level';

  @override
  DepthLevel build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return DepthLevel.fromKey(prefs.getString(_prefKey));
  }

  Future<void> setLevel(DepthLevel level) async {
    state = level;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefKey, level.key);
  }
}

final depthLevelProvider = NotifierProvider<DepthLevelNotifier, DepthLevel>(
  DepthLevelNotifier.new,
);

/// Persisted bookmarked topic IDs.
class BookmarksNotifier extends Notifier<Set<String>> {
  static const _prefKey = 'omni_atlas_bookmarks';

  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return (prefs.getStringList(_prefKey) ?? const []).toSet();
  }

  Future<void> toggle(String topicId) async {
    final updated = Set<String>.from(state);
    if (!updated.remove(topicId)) {
      updated.add(topicId);
    }
    state = Set<String>.unmodifiable(updated);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_prefKey, updated.toList(growable: false));
  }

  bool isBookmarked(String topicId) => state.contains(topicId);
}

final bookmarksProvider = NotifierProvider<BookmarksNotifier, Set<String>>(
  BookmarksNotifier.new,
);

/// Tracks solved MCQ keys (`<topicId>::<questionIndex>`) for mastery stats.
class McqProgressNotifier extends Notifier<Set<String>> {
  static const _prefKey = 'omni_atlas_solved_mcqs';

  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return (prefs.getStringList(_prefKey) ?? const []).toSet();
  }

  static String keyFor(String topicId, int index) => '$topicId::$index';

  Future<void> markSolved(String topicId, int index) async {
    final key = keyFor(topicId, index);
    if (state.contains(key)) return;
    final updated = Set<String>.from(state)..add(key);
    state = Set<String>.unmodifiable(updated);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_prefKey, updated.toList(growable: false));
  }
}

final mcqProgressProvider =
    NotifierProvider<McqProgressNotifier, Set<String>>(
      McqProgressNotifier.new,
    );
