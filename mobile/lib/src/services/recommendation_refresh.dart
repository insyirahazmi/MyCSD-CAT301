import 'package:flutter/foundation.dart';

/// Notifies mounted recommendation sections after preferences are saved.
class RecommendationRefresh extends ChangeNotifier {
  RecommendationRefresh._();

  static final instance = RecommendationRefresh._();

  void preferencesSaved() {
    notifyListeners();
  }
}