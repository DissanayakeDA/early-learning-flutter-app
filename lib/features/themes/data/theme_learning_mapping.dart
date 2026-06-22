import '../../../core/services/learning_progress_service.dart';

/// Maps the themed-adventure games (festival themes + the Theme-Map "mission"
/// games) onto BrightSteps global learning domains, so the teacher dashboard
/// can analyse this play alongside every other feature. Kept in one place
/// because the festival games and the mission games share the same activity
/// vocabulary (counting / sorting / drawing / …) and roll up the same way.
///
/// The domain ids mirror `curriculum.catalog.ts` on the backend; an unseeded
/// slug is auto-registered there from the posted [domainId], so adding a new
/// festival activity needs no backend change — just a sensible mapping here.

/// The global domain a festival theme activity (e.g. `vesak_counting`,
/// `christmas_drawing`, `avurudu_koha`) rolls up into. Keyword-matched on the
/// activity-id, falling back to Understanding the World — festivals are first
/// and foremost cultural / community learning.
String domainForFestivalActivity(String activityId) {
  final id = activityId.toLowerCase();
  bool has(String k) => id.contains(k);

  // Early-maths skills.
  if (has('count') || has('sort') || has('size') || has('pattern')) {
    return LearningDomains.numeracy;
  }
  // Listening comprehension.
  if (has('listen')) return LearningDomains.communicationLanguage;
  // Creative expression (drawing, rangoli, colouring, decorating, cards).
  if (has('draw') ||
      has('rangoli') ||
      has('colour') ||
      has('color') ||
      has('decorate') ||
      has('greeting') ||
      has('card')) {
    return LearningDomains.creativity;
  }
  // Visual reasoning / cognition.
  if (has('shadow') || has('memory')) return LearningDomains.inquiry;
  // Searching the themed scene for objects.
  if (has('find')) return LearningDomains.understandingWorld;
  // Pro-social values: sharing, charity, kind deeds, respecting elders.
  if (has('shar') ||
      has('charity') ||
      has('deeds') ||
      has('elders') ||
      has('help')) {
    return LearningDomains.psed;
  }
  // Cultural / ritual festival activities (koha, moon, dawn, temple, hearth,
  // sweets, plant, mosque, iftar, diya, prep, …).
  return LearningDomains.understandingWorld;
}

/// The global domain a Theme-Map mission game rolls up into, keyed by the
/// `MissionModel.activityType` (e.g. `counting_game`).
String domainForMissionType(String activityType) {
  switch (activityType) {
    case 'counting_game':
    case 'sorting_game':
    case 'size_game':
    case 'pattern_game':
      return LearningDomains.numeracy;
    case 'listening_game':
      return LearningDomains.communicationLanguage;
    case 'finding_game':
      return LearningDomains.understandingWorld;
    case 'drawing_game':
      return LearningDomains.creativity;
    case 'memory_game':
    case 'shadow_game':
      return LearningDomains.inquiry;
    case 'sharing_game':
      return LearningDomains.psed;
    default:
      return LearningDomains.understandingWorld;
  }
}

/// A Sinhala-first title for a Theme-Map mission game (the `MissionModel` has
/// no title field, so the dashboard needs a readable label per activity type).
String titleForMissionType(String activityType) {
  switch (activityType) {
    case 'counting_game':
      return 'ගණන් කිරීමේ මෙහෙයුම';
    case 'sorting_game':
      return 'වර්ග කිරීමේ මෙහෙයුම';
    case 'size_game':
      return 'ප්‍රමාණ මෙහෙයුම';
    case 'pattern_game':
      return 'රටා මෙහෙයුම';
    case 'listening_game':
      return 'සවන්දීමේ මෙහෙයුම';
    case 'finding_game':
      return 'සෙවීමේ මෙහෙයුම';
    case 'drawing_game':
      return 'චිත්‍ර ඇඳීමේ මෙහෙයුම';
    case 'memory_game':
      return 'මතක මෙහෙයුම';
    case 'shadow_game':
      return 'සෙවනැලි මෙහෙයුම';
    case 'sharing_game':
      return 'බෙදාගැනීමේ මෙහෙයුම';
    default:
      return 'තේමා මෙහෙයුම';
  }
}
