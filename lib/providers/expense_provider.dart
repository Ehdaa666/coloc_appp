import 'package:flutter/foundation.dart';

class ExpenseProvider extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Minimal stub for expenses management. Implement features as needed.
  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
