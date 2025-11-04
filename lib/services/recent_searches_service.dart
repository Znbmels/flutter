// Сервис для хранения последних найденных креаторов
import 'package:flutter/foundation.dart';
import '../models/influencer_data.dart';

class RecentSearchesService extends ChangeNotifier {
  static final RecentSearchesService _instance = RecentSearchesService._internal();
  factory RecentSearchesService() => _instance;
  RecentSearchesService._internal();

  // Храним максимум 10 последних креаторов
  final List<Influencer> _recentCreators = [];
  static const int maxRecentCreators = 10;

  List<Influencer> get recentCreators => List.unmodifiable(_recentCreators);

  // Добавить креатора в список последних поисков
  void addCreator(Influencer influencer) {
    // Удаляем, если уже есть (чтобы переместить наверх)
    _recentCreators.removeWhere((creator) => creator.id == influencer.id);
    
    // Добавляем в начало списка
    _recentCreators.insert(0, influencer);
    
    // Ограничиваем количество
    if (_recentCreators.length > maxRecentCreators) {
      _recentCreators.removeRange(maxRecentCreators, _recentCreators.length);
    }
    
    notifyListeners();
  }

  // Очистить историю
  void clearHistory() {
    _recentCreators.clear();
    notifyListeners();
  }
}

