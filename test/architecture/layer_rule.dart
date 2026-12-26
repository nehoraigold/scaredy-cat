import 'layer.dart';

/// What files in one [layer] may not depend on.
final class LayerRule {
  const LayerRule({
    required this.layer,
    this.forbiddenLayers = const {},
    this.forbiddenPackages = const [],
    this.allowedPackages = const [],
  });

  final Layer layer;
  final Set<Layer> forbiddenLayers;

  /// URI prefixes, such as `package:flutter/`.
  final List<String> forbiddenPackages;

  /// Exact URIs allowed even though they match [forbiddenPackages].
  final List<String> allowedPackages;

  static LayerRule of(Layer layer) =>
      layerRules.singleWhere((rule) => rule.layer == layer);

  bool forbids(String package) =>
      !allowedPackages.contains(package) &&
      forbiddenPackages.any(package.startsWith);
}

/// Only data adapters and the composition root know these platform plugins.
const _pluginPackages = [
  'package:flutter_local_notifications/',
  'package:timezone/',
  'package:shared_preferences/',
];

/// The dependency rule `ui → application → domain ← data`, with only the
/// composition root allowed to import every layer.
const layerRules = [
  LayerRule(
    layer: Layer.domain,
    forbiddenLayers: {
      Layer.data,
      Layer.application,
      Layer.ui,
      Layer.compositionRoot,
    },
    // material_ui re-exports Flutter, so importing it imports Flutter.
    forbiddenPackages: [
      'package:flutter/',
      'package:material_ui/',
      'package:http/',
      ..._pluginPackages,
    ],
  ),
  LayerRule(
    layer: Layer.application,
    forbiddenLayers: {Layer.data, Layer.ui, Layer.compositionRoot},
    forbiddenPackages: [
      'package:flutter/',
      'package:material_ui/',
      'package:http/',
      ..._pluginPackages,
    ],
    allowedPackages: ['package:flutter/foundation.dart'],
  ),
  LayerRule(
    layer: Layer.ui,
    forbiddenLayers: {Layer.data, Layer.compositionRoot},
    forbiddenPackages: ['package:http/', ..._pluginPackages],
  ),
  LayerRule(
    layer: Layer.data,
    forbiddenLayers: {Layer.application, Layer.ui, Layer.compositionRoot},
    forbiddenPackages: [
      'package:material_ui/',
      'package:flutter/material.dart',
      'package:flutter/cupertino.dart',
    ],
  ),
  LayerRule(layer: Layer.compositionRoot),
];
