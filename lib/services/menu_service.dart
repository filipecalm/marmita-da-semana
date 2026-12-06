import '../data/menus.dart';
import '../models/recipe.dart';

/// Lógica pura do Marmita da Semana, sem Flutter e sem armazenamento.
/// É o que os testes em test/menu_service_test.dart cobrem.
///
/// Regras do MVP:
/// - O cardápio tem 5 dias (segunda a sexta), almoço e jantar, e
///   depende só do objetivo escolhido: emagrecer ou ganhar massa.
/// - A lista de compras soma o mesmo ingrediente (mesmo nome e mesma
///   unidade) em todas as receitas da semana.
/// - O check diário marca a marmita como comida, por dia da semana.
/// - As calorias das receitas são estimativas para organização, nunca
///   prescrição individual.
class MenuService {
  static WeekMenu weekMenu(String objective) => menuFor(objective);

  static List<Recipe> allRecipes(WeekMenu menu) {
    final List<Recipe> recipes = <Recipe>[];
    for (final DayMenu day in menu.days) {
      recipes.add(day.lunch);
      recipes.add(day.dinner);
    }
    return recipes;
  }

  /// Lista de compras da semana: soma as quantidades do mesmo
  /// ingrediente (nome + unidade) em todas as receitas. A lista sai
  /// ordenada por categoria e depois por nome.
  static List<ShoppingItem> shoppingList(WeekMenu menu) {
    final Map<String, ShoppingItem> byKey = <String, ShoppingItem>{};
    for (final Recipe recipe in allRecipes(menu)) {
      for (final Ingredient ingredient in recipe.ingredients) {
        final String key = '${ingredient.name}|${ingredient.unit}';
        final ShoppingItem? existing = byKey[key];
        if (existing == null) {
          byKey[key] = ShoppingItem(
            name: ingredient.name,
            quantity: ingredient.quantity,
            unit: ingredient.unit,
            category: ingredient.category,
          );
        } else {
          byKey[key] = ShoppingItem(
            name: existing.name,
            quantity: existing.quantity + ingredient.quantity,
            unit: existing.unit,
            category: existing.category,
            checked: existing.checked,
          );
        }
      }
    }
    final List<ShoppingItem> items = byKey.values.toList();
    items.sort((ShoppingItem a, ShoppingItem b) {
      final int byCategory = a.category.compareTo(b.category);
      if (byCategory != 0) {
        return byCategory;
      }
      return a.name.compareTo(b.name);
    });
    return items;
  }

  /// Aplica os checks já salvos (por chave nome|unidade) na lista nova.
  /// Quando o objetivo muda, os checks dos itens que continuam na
  /// lista são mantidos; os que saem são descartados.
  static List<ShoppingItem> applyChecks(
    List<ShoppingItem> items,
    Set<String> checkedKeys,
  ) =>
      items
          .map((ShoppingItem i) =>
              i.copyWith(checked: checkedKeys.contains(i.key)))
          .toList();

  static int checkedCount(List<ShoppingItem> items) =>
      items.where((ShoppingItem i) => i.checked).length;

  /// Fração da lista já comprada, de 0 a 1 (a barra não passa de 100%).
  static double shoppingProgress(List<ShoppingItem> items) {
    if (items.isEmpty) {
      return 0;
    }
    final double p = checkedCount(items) / items.length;
    return p > 1 ? 1 : p;
  }

  /// Calorias estimadas do dia (almoço + jantar). Estimativa para
  /// organização, não é prescrição individual.
  static int dayCalories(DayMenu day) =>
      day.lunch.caloriesEstimate + day.dinner.caloriesEstimate;

  /// Calorias estimadas da semana inteira.
  static int weekCalories(WeekMenu menu) {
    int total = 0;
    for (final DayMenu day in menu.days) {
      total += dayCalories(day);
    }
    return total;
  }

  /// Quantos dias da semana já foram marcados como comidos.
  static int eatenDaysCount(Set<int> eaten) => eaten.length;

  /// Fração da semana já comida, de 0 a 1.
  static double weekProgress(Set<int> eaten, int totalDays) {
    if (totalDays <= 0) {
      return 0;
    }
    final double p = eaten.length / totalDays;
    return p > 1 ? 1 : p;
  }

  /// Formata a quantidade no padrão brasileiro: 1,5 em vez de 1.5,
  /// sem casa decimal quando o valor é inteiro.
  static String formatQuantity(double quantity) {
    if (quantity == quantity.truncateToDouble()) {
      return quantity.toInt().toString();
    }
    return quantity
        .toStringAsFixed(1)
        .replaceAll('.', ',')
        .replaceAll(',0', '');
  }
}
