import 'package:flutter/foundation.dart';

import '../core/error_message_helper.dart';
import '../models/diagnosis.dart';
import '../models/intervention.dart';
import '../services/mental_health_api.dart';

class DiagnosisProvider extends ChangeNotifier {
  final MentalHealthApi _api;

  DiagnosisProvider(this._api);

  DiagnosisResult? _result;
  final Map<String, Intervention> _interventions = {};
  bool _isLoading = false;
  String? _errorMessage;

  DiagnosisResult? get result => _result;
  Map<String, Intervention> get interventions =>
      Map.unmodifiable(_interventions);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> submit(List<int> answers) async {
    // Guard: jika sedang loading, abaikan panggilan berikutnya
    if (_isLoading) return;
    _setLoading(true);
    _errorMessage = null;
    _interventions.clear();
    try {
      _result = await _api.submitDiagnosis(answers);
      notifyListeners();
      await _loadInterventions();
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Hasil pemeriksaan belum bisa diproses. Silakan coba lagi.',
      );
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadInterventions() async {
    final keys = _result?.positiveKeys ?? const <String>[];
    for (final k in keys) {
      try {
        final intervention = await _api.fetchIntervention(k);
        _interventions[k] = intervention;
        notifyListeners();
      } catch (_) {}
    }
  }

  void clear() {
    _result = null;
    _interventions.clear();
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
