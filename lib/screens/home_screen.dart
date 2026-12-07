import '../privacy.dart';
import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/menu_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'day_screen.dart';
import 'plan_screen.dart';

/// Tela 1 — Semana.
///
/// A pessoa abre e vê na hora: o cardápio de 5 dias do objetivo
/// escolhido, o que já comeu na semana e a dica de preparo em lote
/// para o domingo. Toque num dia para ver as receitas.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final WeekMenu menu = state.weekMenu;
    final String greeting = state.account.userName.isEmpty
        ? 'Cardápio da semana'
        : 'Cardápio da semana, ${state.account.userName}';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marmita da Semana'),
        actions: <Widget>[
          IconButton(
              tooltip: 'Privacidade',
              icon: const Icon(Icons.privacy_tip_outlined),
              onPressed: () => showPrivacy(context)),
          IconButton(
            icon: const Icon(Icons.star),
            tooltip: 'Objetivo e plano',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlanScreen(state: state),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            greeting,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Objetivo: ${state.account.objective}  •  '
            '${state.eatenDays.length} de ${menu.days.length} dias comidos',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.weekProgressValue,
              minHeight: 12,
              backgroundColor: AppColors.greenLight,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.orange,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            color: AppColors.greenLight,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Preparo em lote, no domingo: cozinhe o arroz e o feijão '
                'da semana, grelhe as proteínas e monte as marmitas. '
                'Durante a semana é só esquentar e comer.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < menu.days.length; i++)
            _DayCard(
              state: state,
              day: menu.days[i],
              index: i,
              eaten: state.eatenDays.contains(i),
            ),
          const SizedBox(height: 8),
          const Text(
            'As calorias são estimativas para organização, não são '
            'prescrição individual. Para um plano só seu, fale com um '
            'nutricionista.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.state,
    required this.day,
    required this.index,
    required this.eaten,
  });

  final AppState state;
  final DayMenu day;
  final int index;
  final bool eaten;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: eaten ? AppColors.orange : AppColors.green,
          foregroundColor: Colors.white,
          child: Text(day.weekday.substring(0, 3)),
        ),
        title: Text(
          day.weekday,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Almoço: ${day.lunch.name}\n'
          'Jantar: ${day.dinner.name}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              eaten ? Icons.check_circle : Icons.radio_button_unchecked,
              color: eaten ? AppColors.orange : AppColors.muted,
            ),
            Text(
              '±${MenuService.dayCalories(day)} kcal',
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DayScreen(state: state, dayIndex: index),
            ),
          );
        },
      ),
    );
  }
}
