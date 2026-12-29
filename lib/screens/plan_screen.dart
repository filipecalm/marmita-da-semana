import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Tela 3 — Objetivo e plano.
///
/// A pessoa escolhe o objetivo do cardápio (emagrecer ou ganhar
/// massa), edita o nome e vê os preços para testar. A cobrança ainda
/// não está ligada neste MVP.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, required this.state});

  final AppState state;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.state.account.userName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('Objetivo e plano')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const Text(
            'Seu nome',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Como você quer ser chamado?',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (String value) => state.updateName(value),
          ),
          const SizedBox(height: 24),
          const Text(
            'Seu objetivo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: state.account.objective,
            onChanged: (String? value) {
              if (value != null) {
                state.updateObjective(value);
              }
            },
            child: Column(
              children: <Widget>[
                for (final String objective in objectives)
                  RadioListTile<String>(
                    value: objective,
                    title: Text(objective),
                    subtitle: Text(
                      objective == objectiveLose
                          ? 'Porções menores, mais legumes e salada.'
                          : 'Porções maiores, mais carboidrato e proteína.',
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Plano',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.calendar_month, color: AppColors.green),
              title: Text('Assinatura mensal'),
              subtitle: Text('Cardápio novo toda semana, lista automática.'),
              trailing: Text(
                'R\$ 19,90/mês',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.event_repeat, color: AppColors.green),
              title: Text('Plano de 4 semanas'),
              subtitle: Text('Pagamento único, 4 cardápios semanais.'),
              trailing: Text(
                'R\$ 47,00',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: state.account.isPro,
            onChanged: (bool value) => state.setProForTest(value),
            title: const Text('Pro ativado (para teste)'),
            subtitle: const Text(
              'A assinatura ainda não está disponível. Nenhuma cobrança será feita. '
              'O botão só marca a conta como Pro para testar.',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'O cardápio e as calorias são para organização, não são '
            'prescrição individual. Para um plano só seu, fale com um '
            'nutricionista.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
