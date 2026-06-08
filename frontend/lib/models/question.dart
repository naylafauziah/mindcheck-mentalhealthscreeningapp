class Question {
  final int questionId;
  final String text;

  const Question({
    required this.questionId,
    required this.text,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      questionId: (json['question_id'] as num).toInt(),
      text: (json['question_text'] ?? '').toString(),
    );
  }
}

