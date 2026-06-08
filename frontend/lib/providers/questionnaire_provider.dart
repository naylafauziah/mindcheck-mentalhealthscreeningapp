import 'package:flutter/foundation.dart';

import '../core/error_message_helper.dart';
import '../models/question.dart';
import '../services/mental_health_api.dart';

class QuestionnaireProvider extends ChangeNotifier {
  final MentalHealthApi _api;

  QuestionnaireProvider(this._api);

  List<Question> _questions = [];
  List<int> _answers = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<Question> get questions => _questions;
  List<int> get answers => List.unmodifiable(_answers);
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isReady =>
      _questions.isNotEmpty && _answers.length == _questions.length;

  Future<void> loadQuestions() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _questions = await _api.fetchQuestions();
      _answers = List<int>.filled(_questions.length, 0);
      _currentIndex = 0;
      notifyListeners();
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Pertanyaan belum bisa dimuat. Silakan coba lagi.',
      );
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Question? get currentQuestion =>
      _currentIndex >= 0 && _currentIndex < _questions.length
          ? _questions[_currentIndex]
          : null;

  void answerCurrent(int value) {
    if (!isReady) return;
    _answers[_currentIndex] = value;
    notifyListeners();
  }

  bool moveNext() {
    if (_currentIndex + 1 >= _questions.length) return false;
    _currentIndex += 1;
    notifyListeners();
    return true;
  }

  void reset() {
    if (_questions.isEmpty) return;
    _answers = List<int>.filled(_questions.length, 0);
    _currentIndex = 0;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
