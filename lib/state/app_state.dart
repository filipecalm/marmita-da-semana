import 'package:flutter/foundation.dart';

import '../data/menus.dart';
import '../models/recipe.dart';
import '../services/dietos_account.dart';
import '../services/menu_service.dart';
import '../services/storage_service.dart';

/// Estado do app: objetivo, cardápio da semana, lista de compras com
/// os checks e os dias marcados como comidos.
class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  bool carregando = true;
  DietosAccount account = DietosAccount();
  Set<String> checkedKeys = <String>{};
  Set<int> eatenDays = <int>{};

  WeekMenu get weekMenu => menuFor(account.objective);

  List<ShoppingItem> get shoppingList => MenuService.applyChecks(
        MenuService.shoppingList(weekMenu),
        checkedKeys,
      );

  int get shoppingChecked =>
      MenuService.checkedCount(shoppingList);

  double get shoppingProgressValue =>
      MenuService.shoppingProgress(shoppingList);

  double get weekProgressValue =>
      MenuService.weekProgress(eatenDays, weekMenu.days.length);

  Future<void> carregar() async {
    account = await _storage.loadAccount();
    checkedKeys = await _storage.loadCheckedKeys();
    eatenDays = await _storage.loadEatenDays();
    carregando = false;
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    account = DietosAccount(
      userName: name.trim(),
      objective: account.objective,
      isPro: account.isPro,
    );
    await _storage.saveAccount(account);
    notifyListeners();
  }

  Future<void> updateObjective(String objective) async {
    if (!objectives.contains(objective)) {
      return;
    }
    account = DietosAccount(
      userName: account.userName,
      objective: objective,
      isPro: account.isPro,
    );
    await _storage.saveAccount(account);
    notifyListeners();
  }

  /// Ativa ou desativa o Pro para teste. A cobrança real (Google Play
  /// Billing) ainda não está ligada neste MVP.
  Future<void> setProForTest(bool value) async {
    account = DietosAccount(
      userName: account.userName,
      objective: account.objective,
      isPro: value,
    );
    await _storage.saveAccount(account);
    notifyListeners();
  }

  Future<void> toggleShoppingItem(String key) async {
    if (checkedKeys.contains(key)) {
      checkedKeys = Set<String>.from(checkedKeys)..remove(key);
    } else {
      checkedKeys = Set<String>.from(checkedKeys)..add(key);
    }
    await _storage.saveCheckedKeys(checkedKeys);
    notifyListeners();
  }

  Future<void> clearShoppingChecks() async {
    checkedKeys = <String>{};
    await _storage.saveCheckedKeys(checkedKeys);
    notifyListeners();
  }

  /// Marca ou desmarca o dia como comido. O índice é a posição do dia
  /// na semana: 0 é segunda, 4 é sexta.
  Future<void> toggleEatenDay(int dayIndex) async {
    if (eatenDays.contains(dayIndex)) {
      eatenDays = Set<int>.from(eatenDays)..remove(dayIndex);
    } else {
      eatenDays = Set<int>.from(eatenDays)..add(dayIndex);
    }
    await _storage.saveEatenDays(eatenDays);
    notifyListeners();
  }

  Future<void> clearAll() async {
    account = DietosAccount();
    checkedKeys = <String>{};
    eatenDays = <int>{};
    await _storage.clearAll();
    notifyListeners();
  }
}
