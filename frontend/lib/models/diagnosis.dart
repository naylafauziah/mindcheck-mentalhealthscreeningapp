/// Model hasil diagnosis yang dikembalikan oleh backend.
///
/// Struktur JSON response dari endpoint /diagnosis:
/// ```json
/// {
///   "gejala": { "depresi": true, "kognitif": false, ... },
///   "message": "...",
///   "meta": {
///     "classification": "tidak baik baik saja",
///     "source": "ann",
///     "total_score": 20
///   }
/// }
/// ```
class DiagnosisResult {
  final String message;
  final Map<String, bool> symptoms;
  final int totalScore;
  final String classification;
  final String source;

  const DiagnosisResult({
    required this.message,
    required this.symptoms,
    required this.totalScore,
    required this.classification,
    required this.source,
  });

  /// Apakah terdapat setidaknya satu gejala positif?
  bool get hasAnySymptom => symptoms.values.any((v) => v);

  /// Daftar kunci gejala yang bernilai positif (true).
  List<String> get positiveKeys =>
      symptoms.entries.where((e) => e.value).map((e) => e.key).toList();

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    final gejala = (json['gejala'] as Map?)?.cast<String, dynamic>() ?? {};
    final meta = (json['meta'] as Map?)?.cast<String, dynamic>() ?? {};

    return DiagnosisResult(
      message: (json['message'] ?? '').toString(),
      symptoms: gejala.map((k, v) => MapEntry(k, v == true)),
      totalScore: (meta['total_score'] as num?)?.toInt() ?? 0,
      classification: (meta['classification'] ?? '').toString(),
      source: (meta['source'] ?? 'ann').toString(),
    );
  }
}
