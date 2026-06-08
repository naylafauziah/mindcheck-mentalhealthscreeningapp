import 'package:flutter/foundation.dart';

import '../core/error_message_helper.dart';
import '../models/history_item.dart';
import '../services/mental_health_api.dart';

class HistoryProvider extends ChangeNotifier {
  final MentalHealthApi _api;

  HistoryProvider(this._api);

  List<HistoryItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<HistoryItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _items = await _api.fetchHistory();
      notifyListeners();
    } catch (e) {
      _errorMessage = friendlyErrorMessage(
        e,
        fallback: 'Riwayat pemeriksaan belum bisa dimuat. Silakan coba lagi.',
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
