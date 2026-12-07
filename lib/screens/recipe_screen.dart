import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/menu_service.dart';
import '../theme/app_theme.dart';

/// Tela da receita: ingredientes com quantidades e modo de preparo
/// passo a passo. Tudo em no máximo 15 minutos.
class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(recipe.meal)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            recipe.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${recipe.minutes} min  •  ±${recipe.caloriesEstimate} kcal (estimativa)',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          const Text(
            'Ingredientes (1 pessoa)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final Ingredient ingredient in recipe.ingredients)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.circle, size: 8, color: AppColors.green),
              title: Text(ingredient.name),
              trailing: Text(
                '${MenuService.formatQuantity(ingredient.quantity)} '
                '${ingredient.unit}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Modo de preparo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < recipe.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(recipe.steps[i])),
                ],
              ),
            ),
          const SizedBox(height: 8),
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
