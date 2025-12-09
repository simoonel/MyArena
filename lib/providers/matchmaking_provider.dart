import 'package:flutter/foundation.dart';

class MatchmakingProvider extends ChangeNotifier {
  bool isOnline = false;

  void toggleOnline() {
    isOnline = !isOnline;
    notifyListeners(); // avvisa la UI che deve aggiornarsi
  }
}
