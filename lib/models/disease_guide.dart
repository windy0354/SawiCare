import 'package:flutter/material.dart';

/// Data model for a disease/pest guide entry used in the
/// information screen and its detail page.
class DiseaseGuide {
  const DiseaseGuide({
    required this.title,
    required this.shortDescription,
    required this.badge,
    required this.icon,
    this.sections = const [],
  });

  final String title;
  final String shortDescription;
  final String badge;
  final IconData icon;

  /// Ordered sections that appear on the detail page.
  final List<GuideSection> sections;
}

/// A titled section of rich-text content inside a [DiseaseGuide] detail page.
class GuideSection {
  const GuideSection({required this.heading, required this.body});

  final String heading;
  final String body;
}
