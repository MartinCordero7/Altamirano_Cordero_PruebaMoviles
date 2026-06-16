// ViewModel de navegación global.
// Responsabilidad: centralizar el índice activo del BottomNavigationBar
// para que cualquier widget del árbol pueda cambiar de pestaña.
import 'package:flutter/material.dart';

class NavigationViewModel extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  /// Cambia a la pestaña indicada por [index].
  void navigateTo(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }
}
