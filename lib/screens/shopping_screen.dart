import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/menu_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Tela 2 — Lista de compras.
///
/// A lista é gerada do cardápio da semana do objetivo escolhido, com
/// as quantidades já somadas. A pessoa dá check em cada item no
/// mercado; o check fica salvo no aparelho.
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final List<ShoppingItem> items = state.shoppingList;
    final Map<String, List<ShoppingItem>> byCategory =
        <String, List<ShoppingItem>>{};
    for (final ShoppingItem item in items) {
      byCategory.putIfAbsent(item.category, () => <ShoppingItem>[]).add(item);
    }
    final List<String> categories = byCategory.keys.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de compras'),
        actions: <Widget>[
          if (state.shoppingChecked > 0)
            TextButton(
              onPressed: () async {
                final bool? confirm = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext ctx) => AlertDialog(
                    title: const Text('Limpar os checks?'),
                    content: const Text(
                      'Todos os itens voltam para "falta comprar".',
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Limpar'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await state.clearShoppingChecks();
                }
              },
              child: const Text(
                'Limpar',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            'Objetivo: ${state.account.objective}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${state.shoppingChecked} de ${items.length} itens comprados',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.shoppingProgressValue,
              minHeight: 12,
              backgroundColor: AppColors.greenLight,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.orange,
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final String category in categories) ...<Widget>[
            Text(
              category,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 4),
            for (final ShoppingItem item in byCategory[category]!)
              CheckboxListTile(
                value: item.checked,
                onChanged: (_) => state.toggleShoppingItem(item.key),
                title: Text(
                  item.name,
                  style: TextStyle(
                    decoration:
                        item.checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(
                  '${MenuService.formatQuantity(item.quantity)} ${item.unit}',
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          const Text(
            'A lista é gerada do cardápio da semana. Mudou o objetivo, '
            'a lista muda junto; os checks dos itens que continuam '
            'nela são mantidos.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
