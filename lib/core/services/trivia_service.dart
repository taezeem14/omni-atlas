import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

@immutable
class QuizCategory {
  const QuizCategory({
    required this.label,
    required this.openTdbId,
    required this.iconKey,
    this.subjectFallback,
  });

  final String label;
  final int? openTdbId;
  final String iconKey;
  final String? subjectFallback;
}

@immutable
class LiveQuizQuestion {
  const LiveQuizQuestion({
    required this.question,
    required this.category,
    required this.difficulty,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.isLive = true,
  });

  final String question;
  final String category;
  final String difficulty;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final bool isLive;
}

/// Real live trivia quiz client backed by Open Trivia DB (`opentdb.com`).
class TriviaService {
  TriviaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const List<QuizCategory> categories = [
    QuizCategory(label: 'All', openTdbId: null, iconKey: 'sparkles'),
    QuizCategory(
      label: 'Science',
      openTdbId: 17,
      iconKey: 'atom',
      subjectFallback: 'biology',
    ),
    QuizCategory(
      label: 'CS',
      openTdbId: 18,
      iconKey: 'cpu',
      subjectFallback: 'cs_languages',
    ),
    QuizCategory(
      label: 'Math',
      openTdbId: 19,
      iconKey: 'sigma',
      subjectFallback: 'math',
    ),
    QuizCategory(
      label: 'History',
      openTdbId: 23,
      iconKey: 'landmark',
      subjectFallback: 'humanities',
    ),
    QuizCategory(
      label: 'Geography',
      openTdbId: 22,
      iconKey: 'globe',
      subjectFallback: 'humanities',
    ),
  ];

  Future<List<LiveQuizQuestion>> fetchQuestions({
    int? categoryId,
    int amount = 8,
  }) async {
    try {
      final params = <String, String>{
        'amount': '$amount',
        'type': 'multiple',
        if (categoryId != null) 'category': '$categoryId',
      };
      final uri = Uri.https('opentdb.com', '/api.php', params);
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 7));

      if (response.statusCode != 200) return const [];

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if ((json['response_code'] as num?)?.toInt() != 0) return const [];

      final results = json['results'] as List<dynamic>? ?? const [];
      final rng = Random();

      return results
          .whereType<Map<String, dynamic>>()
          .map((item) {
            final correct = _decodeHtml((item['correct_answer'] ?? '').toString());
            final incorrect = (item['incorrect_answers'] as List<dynamic>? ?? const [])
                .map((e) => _decodeHtml(e.toString()))
                .toList();
            final options = <String>[correct, ...incorrect]..shuffle(rng);

            return LiveQuizQuestion(
              question: _decodeHtml((item['question'] ?? '').toString()),
              category: _decodeHtml((item['category'] ?? 'General').toString())
                  .replaceFirst('Science: ', ''),
              difficulty: (item['difficulty'] ?? 'medium').toString(),
              options: options,
              correctIndex: options.indexOf(correct),
              isLive: true,
            );
          })
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  String _decodeHtml(String input) {
    return input
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&lsquo;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&deg;', '°')
        .replaceAll('&pi;', 'π')
        .replaceAll('&sup2;', '²')
        .replaceAll('&sup3;', '³')
        .replaceAll('&eacute;', 'é')
        .replaceAll('&ouml;', 'ö')
        .replaceAll('&uuml;', 'ü')
        .replaceAll('&nbsp;', ' ');
  }
}
