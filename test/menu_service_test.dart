import 'package:flutter_test/flutter_test.dart';
import 'package:marmita_da_semana/data/menus.dart';
import 'package:marmita_da_semana/models/recipe.dart';
import 'package:marmita_da_semana/services/menu_service.dart';

void main() {
  ShoppingItem itemNamed(List<ShoppingItem> items, String name, String unit) =>
      items.firstWhere(
        (ShoppingItem i) => i.name == name && i.unit == unit,
      );

  test('os dois cardápios têm 5 dias, almoço e jantar em cada dia', () {
    for (final WeekMenu menu in <WeekMenu>[menuLose, menuGain]) {
      expect(menu.days.length, 5);
      expect(
        menu.days.map((DayMenu d) => d.weekday).toList(),
        <String>['Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta'],
      );
      for (final DayMenu day in menu.days) {
        expect(day.lunch.meal, 'Almoço');
        expect(day.dinner.meal, 'Jantar');
      }
    }
  });

  test('todas as receitas têm id único, até 15 minutos e dados completos',
      () {
    final List<Recipe> all = <Recipe>[
      ...MenuService.allRecipes(menuLose),
      ...MenuService.allRecipes(menuGain),
    ];
    expect(all.length, 20);
    final Set<String> ids = all.map((Recipe r) => r.id).toSet();
    expect(ids.length, 20);
    for (final Recipe recipe in all) {
      expect(recipe.minutes, greaterThan(0), reason: recipe.id);
      expect(recipe.minutes, lessThanOrEqualTo(15), reason: recipe.id);
      expect(recipe.caloriesEstimate, greaterThan(0), reason: recipe.id);
      expect(recipe.ingredients.length, greaterThanOrEqualTo(3),
          reason: recipe.id);
      expect(recipe.steps.length, greaterThanOrEqualTo(3),
          reason: recipe.id);
      for (final Ingredient ingredient in recipe.ingredients) {
        expect(ingredient.quantity, greaterThan(0), reason: recipe.id);
        expect(ingredient.category, isNotEmpty, reason: recipe.id);
      }
    }
  });

  test('a lista de compras do emagrecer tem 30 itens, sem chave repetida',
      () {
    final List<ShoppingItem> items = MenuService.shoppingList(menuLose);
    expect(items.length, 30);
    final Set<String> keys = items.map((ShoppingItem i) => i.key).toSet();
    expect(keys.length, 30);
  });

  test('a lista soma o mesmo ingrediente ao longo da semana', () {
    final List<ShoppingItem> lose = MenuService.shoppingList(menuLose);
    // Peito de frango: 150 + 100 + 150 = 400 g.
    expect(itemNamed(lose, 'Peito de frango', 'g').quantity, 400);
    // Tomate: 1 em 9 das 10 receitas = 9 un.
    expect(itemNamed(lose, 'Tomate', 'un').quantity, 9);
    // Ovo: 2 + 2 = 4 un.
    expect(itemNamed(lose, 'Ovo', 'un').quantity, 4);

    final List<ShoppingItem> gain = MenuService.shoppingList(menuGain);
    // Peito de frango: 200 + 120 + 200 + 120 = 640 g.
    expect(itemNamed(gain, 'Peito de frango', 'g').quantity, 640);
    // Arroz branco: 1,5 xícara em 5 almoços = 7,5 xícaras.
    expect(itemNamed(gain, 'Arroz branco', 'xícara').quantity, 7.5);
  });

  test('a lista sai ordenada por categoria e depois por nome', () {
    final List<ShoppingItem> items = MenuService.shoppingList(menuLose);
    for (int i = 1; i < items.length; i++) {
      final ShoppingItem prev = items[i - 1];
      final ShoppingItem curr = items[i];
      final int byCategory = prev.category.compareTo(curr.category);
      expect(byCategory <= 0, isTrue);
      if (byCategory == 0) {
        expect(prev.name.compareTo(curr.name) <= 0, isTrue);
      }
    }
  });

  test('os checks sobrevivem à troca de objetivo quando o item continua',
      () {
    final List<ShoppingItem> lose = MenuService.shoppingList(menuLose);
    final List<ShoppingItem> withChecks = MenuService.applyChecks(
      lose,
      <String>{'Tomate|un', 'Ovo|un', 'Item que não existe|xícara'},
    );
    expect(itemNamed(withChecks, 'Tomate', 'un').checked, isTrue);
    expect(itemNamed(withChecks, 'Ovo', 'un').checked, isTrue);
    expect(itemNamed(withChecks, 'Alface', 'folhas').checked, isFalse);
    expect(MenuService.checkedCount(withChecks), 2);
  });

  test('progresso da lista trava em 100% e é zero sem itens', () {
    expect(MenuService.shoppingProgress(<ShoppingItem>[]), 0);
    final List<ShoppingItem> items = MenuService.shoppingList(menuLose);
    expect(MenuService.shoppingProgress(items), 0);
    final List<ShoppingItem> allChecked = items
        .map((ShoppingItem i) => i.copyWith(checked: true))
        .toList();
    expect(MenuService.shoppingProgress(allChecked), 1);
  });

  test('calorias do dia somam almoço e jantar', () {
    // Segunda do emagrecer: 480 + 280 = 760.
    expect(MenuService.dayCalories(menuLose.days[0]), 760);
    // Quarta do emagrecer: 520 + 350 = 870.
    expect(MenuService.dayCalories(menuLose.days[2]), 870);
  });

  test('calorias da semana somam os 5 dias', () {
    // Emagrecer: 760 + 750 + 870 + 820 + 760 = 3960.
    expect(MenuService.weekCalories(menuLose), 3960);
  });

  test('progresso da semana usa os dias comidos', () {
    expect(MenuService.weekProgress(<int>{}, 5), 0);
    expect(MenuService.weekProgress(<int>{0, 2}, 5), 0.4);
    expect(MenuService.weekProgress(<int>{0, 1, 2, 3, 4}, 5), 1);
    expect(MenuService.weekProgress(<int>{}, 0), 0);
    expect(MenuService.eatenDaysCount(<int>{0, 2, 4}), 3);
  });

  test('quantidade sai no padrão brasileiro', () {
    expect(MenuService.formatQuantity(2), '2');
    expect(MenuService.formatQuantity(1.5), '1,5');
    expect(MenuService.formatQuantity(0.5), '0,5');
    expect(MenuService.formatQuantity(150), '150');
    expect(MenuService.formatQuantity(7.5), '7,5');
  });

  test('a troca de objetivo troca o cardápio inteiro', () {
    expect(MenuService.weekMenu(objectiveLose).objective, objectiveLose);
    expect(MenuService.weekMenu(objectiveGain).objective, objectiveGain);
    expect(
      MenuService.weekMenu(objectiveGain).days[0].lunch.name,
      isNot(MenuService.weekMenu(objectiveLose).days[0].lunch.name),
    );
  });
}
