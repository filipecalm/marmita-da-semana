import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/shopping_screen.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Marmita da Semana: cardápio de 5 dias com receitas brasileiras de
/// até 15 minutos e lista de compras automática.
///
/// A pessoa escolhe o objetivo (emagrecer ou ganhar massa), vê o
/// cardápio da semana, dá check em cada marmita comida e usa a lista
/// de compras no mercado, com check por item. Tudo fica no aparelho,
/// sem conta e sem internet.
///
/// As calorias são estimativas para organização, não são prescrição
/// individual e não prometem precisão de laboratório.
void main() {
  runApp(const MarmitaDaSemanaApp());
}

class MarmitaDaSemanaApp extends StatefulWidget {
  const MarmitaDaSemanaApp({super.key});

  @override
  State<MarmitaDaSemanaApp> createState() => _MarmitaDaSemanaAppState();
}

class _MarmitaDaSemanaAppState extends State<MarmitaDaSemanaApp> {
  final AppState _state = AppState(StorageService());
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _state.addListener(_aoMudarEstado);
    _state.carregar();
  }

  @override
  void dispose() {
    _state.removeListener(_aoMudarEstado);
    super.dispose();
  }

  void _aoMudarEstado() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marmita da Semana',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: _state.carregando
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : Scaffold(
              body: IndexedStack(
                index: _tab,
                children: <Widget>[
                  HomeScreen(state: _state),
                  ShoppingScreen(state: _state),
                  PlanScreen(state: _state),
                ],
              ),
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _tab,
                onTap: (int index) => setState(() => _tab = index),
                items: const <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_view_week),
                    label: 'Semana',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.shopping_cart),
                    label: 'Compras',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.star),
                    label: 'Plano',
                  ),
                ],
              ),
            ),
    );
  }
}
