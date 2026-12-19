import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omni_atlas/core/data/topic_repository.dart';
import 'package:omni_atlas/core/models/topic_model.dart';
import 'package:omni_atlas/core/services/wiki_service.dart';
import 'package:omni_atlas/core/state/app_providers.dart';
import 'package:omni_atlas/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('OmniAtlas v2 shell renders Explore, tabs, and Canvases', (
    WidgetTester tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(430, 980);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final topics = <TopicItem>[];
    for (final path in TopicRepository.assetFiles) {
      final list = jsonDecode(File(path).readAsStringSync()) as List<dynamic>;
      for (final item in list) {
        topics.add(TopicItem.fromJson(item as Map<String, dynamic>));
      }
    }
    final repo = TopicRepository()..loadFromTopics(topics);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          topicRepositoryProvider.overrideWithValue(repo),
          onThisDayProvider.overrideWith((_) async => const <OnThisDayEvent>[]),
          wikiSummaryProvider.overrideWith((_, _) async => null),
        ],
        child: const OmniAtlasApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('OmniAtlas'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Canvases'), findsAtLeastNWidgets(1));
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    // Navigate to Canvases tab and verify all 6 subjects render.
    await tester.tap(find.text('Canvases').last);
    await tester.pumpAndSettle();

    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('Chemistry'), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('History & Geo'), findsOneWidget);
    expect(find.text('CS & Languages'), findsOneWidget);
  });
}
