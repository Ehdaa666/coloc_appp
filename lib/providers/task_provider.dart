import 'package:flutter/foundation.dart';

class TaskProvider extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Minimal stub for tasks management. Implement features as needed.
  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
