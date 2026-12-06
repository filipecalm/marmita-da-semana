/// Ingrediente de uma receita, com a quantidade para 1 pessoa.
///
/// A quantidade é numérica para a lista de compras somar o mesmo
/// ingrediente ao longo da semana. A unidade é o que a pessoa compra:
/// g, kg, un, xícara, colher (sopa), colher (chá), dente, folhas ou
/// pitada.
class Ingredient {
  const Ingredient({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
  });

  final String name;
  final double quantity;
  final String unit;
  final String category;
}

/// Uma receita do cardápio: nome, refeição, tempo e modo de preparo.
///
/// Todas as receitas têm no máximo 15 minutos de preparo e usam
/// ingredientes fáceis de achar em São Luís. As calorias são uma
/// ESTIMATIVA para organização, não são precisão de laboratório nem
/// prescrição individual.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.meal,
    required this.minutes,
    required this.caloriesEstimate,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;

  /// 'Almoço' ou 'Jantar'.
  final String meal;
  final int minutes;
  final int caloriesEstimate;
  final List<Ingredient> ingredients;
  final List<String> steps;
}

/// Um dia do cardápio: segunda a sexta, com almoço e jantar.
class DayMenu {
  const DayMenu({
    required this.weekday,
    required this.lunch,
    required this.dinner,
  });

  /// 'Segunda', 'Terça', 'Quarta', 'Quinta' ou 'Sexta'.
  final String weekday;
  final Recipe lunch;
  final Recipe dinner;
}

/// Objetivos do cardápio. A pessoa escolhe um na tela do plano.
const String objectiveLose = 'Emagrecer';
const String objectiveGain = 'Ganhar massa';
const List<String> objectives = <String>[objectiveLose, objectiveGain];

/// Cardápio de uma semana inteira para um objetivo.
class WeekMenu {
  const WeekMenu({required this.objective, required this.days});

  final String objective;
  final List<DayMenu> days;
}

/// Um item da lista de compras, já somado para a semana inteira.
/// O `checked` é o dar check no mercado e fica salvo no aparelho.
class ShoppingItem {
  const ShoppingItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    this.checked = false,
  });

  final String name;
  final double quantity;
  final String unit;
  final String category;
  final bool checked;

  ShoppingItem copyWith({bool? checked}) => ShoppingItem(
        name: name,
        quantity: quantity,
        unit: unit,
        category: category,
        checked: checked ?? this.checked,
      );

  /// Chave estável do item: nome + unidade. É o que a lista usa para
  /// lembrar o que já foi dado check, mesmo quando o objetivo muda.
  String get key => '$name|$unit';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'category': category,
        'checked': checked,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
        name: json['name'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] as String,
        category: json['category'] as String,
        checked: (json['checked'] as bool?) ?? false,
      );
}
