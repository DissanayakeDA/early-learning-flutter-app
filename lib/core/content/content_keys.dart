/// Stable content keys, mirroring the backend catalog
/// (`early-learning-api/src/modules/content/content.catalog.ts`).
///
/// These identify each toggleable activity/story/theme. A super admin turns a
/// key off and every app hides the matching content. Keys must stay stable
/// forever — never rename or reuse one once shipped, or a saved toggle silently
/// stops matching.
class ContentKeys {
  ContentKeys._();

  // Top-level home categories.
  static const String categoryStories = 'category.stories';
  static const String categoryLetters = 'category.letters';
  static const String categoryNumeracy = 'category.numeracy';
  static const String categoryHealthyMe = 'category.healthy_me';
  static const String categoryFeelings = 'category.feelings';
  static const String categoryAdventure = 'category.adventure';
  static const String categoryLittleExplorer = 'category.little_explorer';

  /// Numeracy age 3-4 level, keyed by the activity slug (e.g. `flower-count`).
  static String numeracy34(String slug) => 'numeracy.age_3_4.$slug';

  /// Numeracy age 4-5 zone, keyed by the activity slug (e.g. `count-mango`).
  static String numeracy45(String slug) => 'numeracy.age_4_5.$slug';

  /// Story Lab story, keyed by the backend story id.
  static String storyLab(String id) => 'story_lab.$id';
}
