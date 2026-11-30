import 'package:flutter/foundation.dart';

class FoodDeliveryProvider extends ChangeNotifier {
  int _selectedTab = 0;

  int get selectedTab => _selectedTab;

  void selectTab(int index) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }

  void refresh() => notifyListeners();
}
