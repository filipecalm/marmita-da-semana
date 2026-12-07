import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'recipe_screen.dart';

/// Tela do dia: almoço e jantar do dia escolhido, com o botão
/// "Comi a marmita" para dar check no dia.
class DayScreen extends StatelessWidget {
  const DayScreen({super.key, required this.state, required this.dayIndex});

  final AppState state;
  final int dayIndex;

  @override
  Widget build(BuildContext context) {
    final DayMenu day = state.weekMenu.days[dayIndex];
    final bool eaten = state.eatenDays.contains(dayIndex);
    return Scaffold(
      appBar: AppBar(title: Text(day.weekday)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _RecipeCard(state: state, recipe: day.lunch),
          const SizedBox(height: 12),
          _RecipeCard(state: state, recipe: day.dinner),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => state.toggleEatenDay(dayIndex),
            icon: Icon(eaten ? Icons.check_circle : Icons.check_circle_outline),
            label: Text(
              eaten
                  ? 'Comi a marmita  •  tocar para desfazer'
                  : 'Comi a marmita',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'As calorias são estimativas para organização, não são '
            'prescrição individual.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.state, required this.recipe});

  final AppState state;
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          recipe.meal == 'Almoço' ? Icons.lunch_dining : Icons.dinner_dining,
          size: 32,
          color: AppColors.green,
        ),
        title: Text(
          recipe.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${recipe.meal}  •  ${recipe.minutes} min  •  '
          '±${recipe.caloriesEstimate} kcal',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RecipeScreen(recipe: recipe),
            ),
          );
        },
      ),
    );
  }
}
