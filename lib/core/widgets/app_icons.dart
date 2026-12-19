import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Maps JSON `iconKey` strings and subject identifiers to crisp Font Awesome icons.
IconData resolveAppIcon(String key) => switch (key) {
  // Subjects
  'heart_pulse' => FontAwesomeIcons.heartPulse,
  'atom' => FontAwesomeIcons.atom,
  'zap' => FontAwesomeIcons.bolt,
  'sigma' => FontAwesomeIcons.squareRootVariable,
  'landmark' => FontAwesomeIcons.landmark,
  'cpu' => FontAwesomeIcons.microchip,

  // Biology
  'brain' => FontAwesomeIcons.brain,
  'wind' => FontAwesomeIcons.lungs,
  'heart' => FontAwesomeIcons.heartPulse,
  'shield' => FontAwesomeIcons.shieldHalved,
  'flame' => FontAwesomeIcons.fireFlameCurved,
  'droplets' => FontAwesomeIcons.droplet,

  // Chemistry
  'flask_conical' => FontAwesomeIcons.flask,
  'link_2' => FontAwesomeIcons.link,

  // Physics
  'activity' => FontAwesomeIcons.gaugeHigh,
  'sun' => FontAwesomeIcons.sun,
  'gauge' => FontAwesomeIcons.tachographDigital,
  'orbit' => FontAwesomeIcons.earthAmericas,

  // Math
  'triangle' => FontAwesomeIcons.drawPolygon,
  'box' => FontAwesomeIcons.cube,
  'compass' => FontAwesomeIcons.compassDrafting,
  'superscript' => FontAwesomeIcons.superscript,
  'list_ordered' => FontAwesomeIcons.arrowDown19,

  // Humanities
  'columns_2' => FontAwesomeIcons.monument,
  'telescope' => FontAwesomeIcons.satellite,
  'factory' => FontAwesomeIcons.industry,
  'shield_alert' => FontAwesomeIcons.shield,
  'flag' => FontAwesomeIcons.flag,

  // CS & Languages
  'binary' => FontAwesomeIcons.code,
  'layers' => FontAwesomeIcons.layerGroup,
  'globe' => FontAwesomeIcons.globe,
  'book_open' => FontAwesomeIcons.bookOpen,
  'message_square' => FontAwesomeIcons.comments,

  _ => FontAwesomeIcons.compass,
};
