import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Maps JSON `iconKey` strings to crisp Lucide icons.
IconData resolveAppIcon(String key) => switch (key) {
  // Subjects
  'heart_pulse' => LucideIcons.heartPulse,
  'atom' => LucideIcons.atom,
  'zap' => LucideIcons.zap,
  'sigma' => LucideIcons.sigma,
  'landmark' => LucideIcons.landmark,
  'cpu' => LucideIcons.cpu,

  // Biology
  'brain' => LucideIcons.brain,
  'wind' => LucideIcons.wind,
  'heart' => LucideIcons.heart,
  'shield' => LucideIcons.shield,
  'flame' => LucideIcons.flame,
  'droplets' => LucideIcons.droplets,

  // Chemistry
  'flask_conical' => LucideIcons.flaskConical,
  'link_2' => LucideIcons.link2,

  // Physics
  'activity' => LucideIcons.activity,
  'sun' => LucideIcons.sun,
  'gauge' => LucideIcons.gauge,
  'orbit' => LucideIcons.orbit,

  // Math
  'triangle' => LucideIcons.triangle,
  'box' => LucideIcons.box,
  'compass' => LucideIcons.compass,
  'superscript' => LucideIcons.superscript,
  'list_ordered' => LucideIcons.listOrdered,

  // Humanities
  'columns_2' => LucideIcons.columns2,
  'telescope' => LucideIcons.telescope,
  'factory' => LucideIcons.factory,
  'shield_alert' => LucideIcons.shieldAlert,
  'flag' => LucideIcons.flag,

  // CS & Languages
  'binary' => LucideIcons.binary,
  'layers' => LucideIcons.layers,
  'globe' => LucideIcons.globe,
  'book_open' => LucideIcons.bookOpen,
  'message_square' => LucideIcons.messageSquare,

  _ => LucideIcons.sparkles,
};
