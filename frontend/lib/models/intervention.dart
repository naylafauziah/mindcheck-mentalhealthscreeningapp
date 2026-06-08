class Intervention {
  final int interventionId;
  final String symptom;
  final String description;

  const Intervention({
    required this.interventionId,
    required this.symptom,
    required this.description,
  });

  factory Intervention.fromJson(Map<String, dynamic> json) {
    return Intervention(
      interventionId: (json['intervention_id'] as num).toInt(),
      symptom: (json['symptom'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

