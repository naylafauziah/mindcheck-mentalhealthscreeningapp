class EducationArticle {
  final int interventionId;
  final String symptom;
  final String symptomDescription;
  final String title;
  final String description;
  final String education;
  final List<String> tips;

  const EducationArticle({
    required this.interventionId,
    required this.symptom,
    required this.symptomDescription,
    required this.title,
    required this.description,
    required this.education,
    required this.tips,
  });

  factory EducationArticle.fromJson(Map<String, dynamic> json) {
    return EducationArticle(
      interventionId: (json['intervention_id'] as num?)?.toInt() ?? 0,
      symptom: (json['symptom'] ?? '').toString(),
      symptomDescription: (json['symptom_description'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      education: (json['education'] ?? '').toString(),
      tips: (json['tips'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}
