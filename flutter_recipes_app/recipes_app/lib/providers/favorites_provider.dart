import 'package:flutter/foundation.dart';

class FavoritesProvider extends ChangeNotifier {
  final Set<int> _favoriteIds = {};

  int get count => _favoriteIds.length;

  Set<int> get ids => Set.unmodifiable(_favoriteIds);

  bool isFavorite(int id) {
    return _favoriteIds.contains(id);
  }

  void toggle(int id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }

    notifyListeners();
  }
}
