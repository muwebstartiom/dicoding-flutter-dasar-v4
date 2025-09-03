import 'package:flutter/material.dart';

class FavoriteIconProvider extends ChangeNotifier {
  bool _isFavorite = false;

  bool get isFavorite => _isFavorite;

  void toggleFavorite(bool value) {
    _isFavorite = value;
    notifyListeners();
  }

  void setFavorite(bool value) {
    _isFavorite = value;
    notifyListeners();
  }
}
