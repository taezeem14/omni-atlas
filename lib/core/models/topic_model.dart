import 'package:flutter/foundation.dart';

/// Reading depth levels supported across every OmniAtlas topic.
enum DepthLevel {
  eli5('eli5', 'ELI5'),
  ncert('ncert', 'NCERT'),
  pro('pro', 'Deep Dive');

  const DepthLevel(this.key, this.label);
  final String key;
  final String label;

  static DepthLevel fromKey(String? value) => switch (value) {
    'eli5' => DepthLevel.eli5,
    'pro' => DepthLevel.pro,
    _ => DepthLevel.ncert,
  };
}

/// Subject identifiers matching bundled JSON files and Home Hub canvases.
enum SubjectType {
  biology('biology', 'Biology', 'Interactive Anatomy', 'heart_pulse'),
  chemistry('chemistry', 'Chemistry', 'Periodic Table & Reactions', 'atom'),
  physics('physics', 'Physics', 'Laws & Formula Maps', 'zap'),
  math('math', 'Mathematics', 'Identities & Theorems', 'sigma'),
  humanities('humanities', 'History & Geo', 'Interactive Timeline', 'landmark'),
  csLanguages('cs_languages', 'CS & Languages', 'Logic, Code & Rhetoric', 'cpu');

  const SubjectType(this.id, this.label, this.tagline, this.iconKey);
  final String id;
  final String label;
  final String tagline;
  final String iconKey;

  static SubjectType fromId(String id) => switch (id) {
    'biology' => SubjectType.biology,
    'chemistry' => SubjectType.chemistry,
    'physics' => SubjectType.physics,
    'math' => SubjectType.math,
    'humanities' => SubjectType.humanities,
    'cs_languages' => SubjectType.csLanguages,
    _ => SubjectType.physics,
  };
}

@immutable
class DepthLevels {
  const DepthLevels({
    required this.eli5,
    required this.ncert,
    required this.pro,
  });

  final String eli5;
  final String ncert;
  final String pro;

  String forLevel(DepthLevel level) => switch (level) {
    DepthLevel.eli5 => eli5,
    DepthLevel.ncert => ncert,
    DepthLevel.pro => pro,
  };

  factory DepthLevels.fromJson(Map<String, dynamic> json) => DepthLevels(
    eli5: (json['eli5'] ?? '').toString(),
    ncert: (json['ncert'] ?? '').toString(),
    pro: (json['pro'] ?? '').toString(),
  );
}

@immutable
class HotspotPosition {
  const HotspotPosition({required this.x, required this.y});

  /// Normalized horizontal coordinate (0.0 to 1.0) on SVG canvas.
  final double x;

  /// Normalized vertical coordinate (0.0 to 1.0) on SVG canvas.
  final double y;

  factory HotspotPosition.fromJson(Map<String, dynamic> json) => HotspotPosition(
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
  );
}

@immutable
class McqQuestion {
  const McqQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory McqQuestion.fromJson(Map<String, dynamic> json) => McqQuestion(
    question: (json['question'] ?? '').toString(),
    options: (json['options'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(growable: false),
    correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
    explanation: (json['explanation'] ?? '').toString(),
  );
}

@immutable
class TopicItem {
  const TopicItem({
    required this.id,
    required this.subject,
    required this.title,
    required this.subtitle,
    required this.tldr,
    required this.iconKey,
    this.svgAsset,
    this.system,
    this.hotspot,
    this.tags = const [],
    required this.levels,
    this.flowsOrFormulas = const [],
    this.latexFormulas = const [],
    this.keyFacts = const [],
    this.disordersOrMistakes = const [],
    this.relatedIds = const [],
    this.mcqs = const [],
    this.meta = const {},
  });

  final String id;
  final String subject;
  final String title;
  final String subtitle;
  final String tldr;
  final String iconKey;
  final String? svgAsset;
  final String? system;
  final HotspotPosition? hotspot;
  final List<String> tags;
  final DepthLevels levels;
  final List<String> flowsOrFormulas;
  final List<String> latexFormulas;
  final List<String> keyFacts;
  final List<String> disordersOrMistakes;
  final List<String> relatedIds;
  final List<McqQuestion> mcqs;
  final Map<String, dynamic> meta;

  SubjectType get subjectType => SubjectType.fromId(subject);

  // Chemistry convenience getters
  int? get atomicNumber => (meta['atomicNumber'] as num?)?.toInt();
  String? get elementSymbol => meta['symbol']?.toString();
  String? get atomicMass => meta['atomicMass']?.toString();
  String? get electronConfig => meta['electronConfig']?.toString();
  int? get period => (meta['period'] as num?)?.toInt();
  int? get group => (meta['group'] as num?)?.toInt();
  String get category => meta['category']?.toString() ?? 'concept';

  // Humanities convenience getters
  String? get yearLabel => meta['yearLabel']?.toString();
  int get sortOrder => (meta['sortOrder'] as num?)?.toInt() ?? 999;
  String? get era => meta['era']?.toString();

  factory TopicItem.fromJson(Map<String, dynamic> json) {
    final hotspotRaw = json['hotspot'];
    final levelsRaw = json['levels'] as Map<String, dynamic>? ?? const {};
    final metaRaw = json['meta'] as Map<String, dynamic>? ?? const {};

    List<String> stringList(dynamic value) =>
        (value as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(growable: false);

    return TopicItem(
      id: (json['id'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      tldr: (json['tldr'] ?? '').toString(),
      iconKey: (json['iconKey'] ?? 'sparkles').toString(),
      svgAsset: json['svgAsset']?.toString(),
      system: json['system']?.toString(),
      hotspot: hotspotRaw is Map<String, dynamic>
          ? HotspotPosition.fromJson(hotspotRaw)
          : null,
      tags: stringList(json['tags']),
      levels: DepthLevels.fromJson(levelsRaw),
      flowsOrFormulas: stringList(json['flowsOrFormulas']),
      latexFormulas: stringList(json['latexFormulas']),
      keyFacts: stringList(json['keyFacts']),
      disordersOrMistakes: stringList(json['disordersOrMistakes']),
      relatedIds: stringList(json['relatedIds']),
      mcqs: (json['mcqs'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(McqQuestion.fromJson)
          .toList(growable: false),
      meta: Map<String, dynamic>.unmodifiable(metaRaw),
    );
  }
}
