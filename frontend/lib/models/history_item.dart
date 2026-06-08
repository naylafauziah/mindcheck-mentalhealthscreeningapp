class HistoryItem {
  final int diagnosisId;
  final Map<String, dynamic> result;
  final DateTime date;
  /// Skor total SRQ-20 dari backend (field total_score di JSON response).
  /// Digunakan untuk menentukan tampilan 3 level di UI tanpa mengubah database.
  final int totalScore;

  const HistoryItem({
    required this.diagnosisId,
    required this.result,
    required this.date,
    required this.totalScore,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    // Mencoba mengambil dari field 'date' atau 'created_at'
    final dateStr = (json['date'] ?? json['created_at'])?.toString();
    
    return HistoryItem(
      diagnosisId: (json['diagnosis_id'] as num).toInt(),
      result: (json['result'] as Map?)?.cast<String, dynamic>() ?? {},
      date: dateStr != null 
          ? (DateTime.tryParse(dateStr)?.toLocal() ?? DateTime.now()) 
          : DateTime.now(),
      totalScore: (json['total_score'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, bool> get symptoms => result.map(
        (k, v) => MapEntry(k, v == true),
      );

  int get positiveCount => symptoms.values.where((v) => v).length;
}

