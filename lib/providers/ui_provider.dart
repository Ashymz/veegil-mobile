import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UiProvider extends ChangeNotifier {
  UiProvider() {
    _restore();
  }

  static const _kBalanceHidden = 'ui_balance_hidden';

  bool _sidebarOpen = false;
  bool _balanceHidden = false;
  bool _ready = false;

  bool get sidebarOpen => _sidebarOpen;
  bool get balanceHidden => _balanceHidden;
  bool get isReady => _ready;

  Future<void> _restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      _balanceHidden = p.getBool(_kBalanceHidden) ?? false;
    } catch (_) {
      _balanceHidden = false;
    } finally {
      _ready = true;
      notifyListeners();
    }
  }

  void toggleSidebar() {
    _sidebarOpen = !_sidebarOpen;
    notifyListeners();
  }

  void closeSidebar() {
    if (!_sidebarOpen) return;
    _sidebarOpen = false;
    notifyListeners();
  }

  Future<void> setBalanceHidden(bool hidden) async {
    if (_balanceHidden == hidden) return;
    _balanceHidden = hidden;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kBalanceHidden, hidden);
  }

  Future<void> toggleBalanceVisibility() => setBalanceHidden(!_balanceHidden);
}
