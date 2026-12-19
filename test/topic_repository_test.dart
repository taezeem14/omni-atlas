import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:omni_atlas/core/data/topic_repository.dart';
import 'package:omni_atlas/core/models/topic_model.dart';

void main() {
  late TopicRepository repository;
  late List<TopicItem> allTopics;

  setUpAll(() {
    allTopics = <TopicItem>[];
    for (final assetPath in TopicRepository.assetFiles) {
      final file = File(assetPath);
      expect(file.existsSync(), isTrue, reason: 'Missing asset: $assetPath');
      final decoded = jsonDecode(file.readAsStringSync()) as List<dynamic>;
      expect(decoded, isNotEmpty, reason: 'Empty asset file: $assetPath');
      for (final item in decoded) {
        allTopics.add(TopicItem.fromJson(item as Map<String, dynamic>));
      }
    }
    repository = TopicRepository()..loadFromTopics(allTopics);
  });

  test('all topic IDs are unique and non-empty', () {
    final seen = <String>{};
    for (final topic in allTopics) {
      expect(topic.id.trim(), isNotEmpty);
      expect(seen.add(topic.id), isTrue, reason: 'Duplicate ID: ${topic.id}');
    }
  });

  test('every relatedIds reference resolves to an existing topic', () {
    for (final topic in allTopics) {
      for (final relId in topic.relatedIds) {
        expect(
          repository.getById(relId),
          isNotNull,
          reason: 'Broken relatedId "$relId" inside topic "${topic.id}"',
        );
      }
    }
  });

  test('every topic has complete 3-level content and valid MCQs', () {
    for (final topic in allTopics) {
      expect(topic.title, isNotEmpty, reason: topic.id);
      expect(topic.tldr, isNotEmpty, reason: topic.id);
      expect(topic.levels.eli5, isNotEmpty, reason: '${topic.id} eli5');
      expect(topic.levels.ncert, isNotEmpty, reason: '${topic.id} ncert');
      expect(topic.levels.pro, isNotEmpty, reason: '${topic.id} pro');
      expect(topic.mcqs.length, greaterThanOrEqualTo(2), reason: topic.id);
      for (final mcq in topic.mcqs) {
        expect(mcq.question, isNotEmpty, reason: topic.id);
        expect(mcq.options.length, greaterThanOrEqualTo(3), reason: topic.id);
        expect(mcq.correctIndex, inInclusiveRange(0, mcq.options.length - 1));
        expect(mcq.explanation, isNotEmpty, reason: topic.id);
      }
    }
  });

  test('biology includes 6+ core organs with valid normalized hotspots', () {
    final organs = repository.getBySubject(SubjectType.biology.id);
    expect(organs.length, greaterThanOrEqualTo(6));
    for (final organ in organs) {
      expect(organ.hotspot, isNotNull, reason: organ.id);
      expect(organ.hotspot!.x, inInclusiveRange(0.0, 1.0));
      expect(organ.hotspot!.y, inInclusiveRange(0.0, 1.0));
      expect(organ.system, isNotNull, reason: organ.id);
    }
  });

  test('chemistry includes all first 20 elements (H to Ca)', () {
    final chem = repository.getBySubject(SubjectType.chemistry.id);
    final numbers = chem
        .where((t) => t.atomicNumber != null)
        .map((t) => t.atomicNumber!)
        .toSet();
    for (var z = 1; z <= 20; z++) {
      expect(numbers.contains(z), isTrue, reason: 'Missing atomic number $z');
    }
  });

  test('fuzzy search locates topics by symbol, title, and concept', () {
    expect(repository.search('Na').first.id, 'chem_na');
    expect(repository.search('heart').any((t) => t.id == 'bio_heart'), isTrue);
    expect(
      repository.search('ohm').any((t) => t.id == 'phy_ohms_law'),
      isTrue,
    );
    expect(
      repository.search('quadratic').any((t) => t.id == 'math_quadratic'),
      isTrue,
    );
  });
}
