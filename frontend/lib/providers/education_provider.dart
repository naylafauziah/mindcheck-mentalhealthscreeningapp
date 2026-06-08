import 'package:flutter/foundation.dart';

import '../core/error_message_helper.dart';
import '../models/education_article.dart';
import '../services/mental_health_api.dart';

class EducationProvider extends ChangeNotifier {
  final MentalHealthApi _api;

  EducationProvider(this._api);

  List<EducationArticle> _articles = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<EducationArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _articles = await _api.fetchEducation();
      notifyListeners();
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Konten edukasi belum bisa dimuat. Silakan coba lagi.',
      );
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
