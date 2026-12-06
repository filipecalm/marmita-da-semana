import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'dietos_account.dart';

/// Persistência local em JSON (SharedPreferences).
///
/// Modo offline primeiro: tudo fica no aparelho e o app funciona sem
/// internet. O cardápio em si não precisa ser salvo: ele é fixo por
/// objetivo e vem de `lib/data/menus.dart`. O que fica salvo é o que
/// a pessoa fez: o objetivo escolhido, os checks da lista de compras
/// e os dias marcados como comidos na semana atual.
class StorageService {
  static const String _accountKey = 'marmita_da_semana_account_v1';
  static const String _checkedKey = 'marmita_da_semana_checked_v1';
  static const String _eatenKey = 'marmita_da_semana_eaten_v1';
  static const String _weekKey = 'marmita_da_semana_week_v1';

  Future<DietosAccount> loadAccount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_accountKey);
    if (raw == null || raw.isEmpty) {
      return DietosAccount();
    }
    return DietosAccount.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  Future<void> saveAccount(DietosAccount account) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountKey, jsonEncode(account.toJson()));
  }

  Future<Set<String>> loadCheckedKeys() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? raw = prefs.getStringList(_checkedKey);
    if (raw == null) {
      return <String>{};
    }
    return raw.toSet();
  }

  Future<void> saveCheckedKeys(Set<String> keys) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_checkedKey, keys.toList());
  }

  /// Semana atual, no formato AAAA-MM-DD da segunda-feira. Quando a
  /// semana muda, os checks de "comi" recomeçam do zero.
  static String currentWeekKey() {
    final DateTime now = DateTime.now();
    final DateTime monday = now.subtract(Duration(days: now.weekday - 1));
    final String m = monday.month.toString().padLeft(2, '0');
    final String d = monday.day.toString().padLeft(2, '0');
    return '${monday.year}-$m-$d';
  }

  Future<Set<int>> loadEatenDays() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedWeek = prefs.getString(_weekKey);
    if (savedWeek != currentWeekKey()) {
      return <int>{};
    }
    final List<String>? raw = prefs.getStringList(_eatenKey);
    if (raw == null) {
      return <int>{};
    }
    return raw.map(int.parse).toSet();
  }

  Future<void> saveEatenDays(Set<int> days) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weekKey, currentWeekKey());
    await prefs.setStringList(
      _eatenKey,
      days.map((int d) => d.toString()).toList(),
    );
  }

  Future<void> clearAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accountKey);
    await prefs.remove(_checkedKey);
    await prefs.remove(_eatenKey);
    await prefs.remove(_weekKey);
  }
}
