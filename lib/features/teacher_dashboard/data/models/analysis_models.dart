// Models for the teacher dashboard's student-analysis view. These mirror the
// JSON returned by the NestJS `/curriculum/*` and `/analytics/*` endpoints.

/// A bilingual label (the app is Sinhala-first, English secondary).
class LocalizedText {
  const LocalizedText({required this.en, required this.si});

  final String en;
  final String si;

  factory LocalizedText.fromJson(Map<String, dynamic> json) => LocalizedText(
        en: json['en'] as String? ?? '',
        si: json['si'] as String? ?? '',
      );
}

/// A curriculum framework the same data can be reported through.
class Framework {
  const Framework({required this.id, required this.en, required this.si});

  final String id;
  final String en;
  final String si;

  /// Sinhala-first display label.
  String get label => si.isNotEmpty ? si : en;

  factory Framework.fromJson(Map<String, dynamic> json) => Framework(
        id: json['id'] as String,
        en: json['en'] as String? ?? '',
        si: json['si'] as String? ?? '',
      );
}

/// A child enrolled at the teacher's institute, for the student picker.
class StudentSummary {
  const StudentSummary({
    required this.id,
    required this.name,
    this.nickname,
    this.age,
    this.studentId,
    required this.activitiesCompleted,
  });

  final String id;
  final String name;
  final String? nickname;
  final int? age;
  final String? studentId;
  final int activitiesCompleted;

  String get displayName => (nickname != null && nickname!.isNotEmpty)
      ? nickname!
      : name;

  factory StudentSummary.fromJson(Map<String, dynamic> json) => StudentSummary(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        nickname: json['nickname'] as String?,
        age: (json['age'] as num?)?.toInt(),
        studentId: json['studentId'] as String?,
        activitiesCompleted: (json['activitiesCompleted'] as num?)?.toInt() ?? 0,
      );
}

/// One activity inside a domain, with the teacher's read on it.
class ActivityItem {
  const ActivityItem({
    required this.slug,
    required this.title,
    required this.status,
    required this.score,
  });

  /// 'achieved' | 'needs-attention' | 'not-started'
  final String status;
  final String slug;
  final String title;
  final int score;

  bool get isAchieved => status == 'achieved';
  bool get needsAttention => status == 'needs-attention';

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        status: json['status'] as String? ?? 'not-started',
        score: (json['score'] as num?)?.toInt() ?? 0,
      );
}

/// A child's standing in one global learning domain.
class DomainAnalysis {
  const DomainAnalysis({
    required this.id,
    required this.label,
    required this.globalName,
    required this.hasData,
    required this.total,
    required this.achieved,
    required this.needsAttentionCount,
    required this.completionPercent,
    required this.statusLevel,
    required this.statusLabel,
    required this.items,
  });

  final String id;

  /// Domain name in the currently selected framework's wording.
  final String label;
  final LocalizedText globalName;
  final bool hasData;
  final int total;
  final int achieved;
  final int needsAttentionCount;
  final int completionPercent;

  /// 'not-started' | 'emerging' | 'developing' | 'achieved' | 'extending'
  final String statusLevel;
  final LocalizedText statusLabel;
  final List<ActivityItem> items;

  List<ActivityItem> get strengths =>
      items.where((i) => i.isAchieved).toList();
  List<ActivityItem> get attention =>
      items.where((i) => i.needsAttention).toList();

  factory DomainAnalysis.fromJson(Map<String, dynamic> json) => DomainAnalysis(
        id: json['id'] as String,
        label: json['label'] as String? ?? '',
        globalName: LocalizedText.fromJson(
            (json['globalName'] as Map<String, dynamic>?) ?? const {}),
        hasData: json['hasData'] as bool? ?? false,
        total: (json['total'] as num?)?.toInt() ?? 0,
        achieved: (json['achieved'] as num?)?.toInt() ?? 0,
        needsAttentionCount:
            (json['needsAttentionCount'] as num?)?.toInt() ?? 0,
        completionPercent: (json['completionPercent'] as num?)?.toInt() ?? 0,
        statusLevel: json['statusLevel'] as String? ?? 'not-started',
        statusLabel: LocalizedText.fromJson(
            (json['statusLabel'] as Map<String, dynamic>?) ?? const {}),
        items: ((json['items'] as List<dynamic>?) ?? const [])
            .map((e) => ActivityItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// A named domain reference used in the top-level strengths/attention summary.
class DomainRef {
  const DomainRef({required this.id, required this.label});

  final String id;
  final String label;

  factory DomainRef.fromJson(Map<String, dynamic> json) => DomainRef(
        id: json['id'] as String,
        label: json['label'] as String? ?? '',
      );
}

/// The full framework-aware analysis for one child.
class ChildAnalysis {
  const ChildAnalysis({
    required this.childName,
    required this.frameworkId,
    required this.frameworkLabel,
    required this.totalActivities,
    required this.totalAchieved,
    required this.strengths,
    required this.needsAttention,
    required this.noData,
    required this.domains,
  });

  final String childName;
  final String frameworkId;
  final String frameworkLabel;
  final int totalActivities;
  final int totalAchieved;
  final List<DomainRef> strengths;
  final List<DomainRef> needsAttention;
  final List<DomainRef> noData;
  final List<DomainAnalysis> domains;

  factory ChildAnalysis.fromJson(Map<String, dynamic> json) {
    final child = (json['child'] as Map<String, dynamic>?) ?? const {};
    final framework = (json['framework'] as Map<String, dynamic>?) ?? const {};
    final frameworkLabel =
        (framework['label'] as Map<String, dynamic>?) ?? const {};
    final totals = (json['totals'] as Map<String, dynamic>?) ?? const {};
    final summary = (json['summary'] as Map<String, dynamic>?) ?? const {};

    List<DomainRef> refs(String key) =>
        ((summary[key] as List<dynamic>?) ?? const [])
            .map((e) => DomainRef.fromJson(e as Map<String, dynamic>))
            .toList();

    return ChildAnalysis(
      childName: child['name'] as String? ?? '',
      frameworkId: framework['id'] as String? ?? 'global',
      frameworkLabel: (frameworkLabel['si'] as String?)?.isNotEmpty == true
          ? frameworkLabel['si'] as String
          : (frameworkLabel['en'] as String? ?? ''),
      totalActivities: (totals['activities'] as num?)?.toInt() ?? 0,
      totalAchieved: (totals['achieved'] as num?)?.toInt() ?? 0,
      strengths: refs('strengths'),
      needsAttention: refs('needsAttention'),
      noData: refs('noData'),
      domains: ((json['domains'] as List<dynamic>?) ?? const [])
          .map((e) => DomainAnalysis.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
