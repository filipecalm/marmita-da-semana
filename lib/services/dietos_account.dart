import '../models/recipe.dart';

/// Conta única com o DietOS, preparada para a Fase 2.
///
/// No MVP não há backend novo e nada é recalculado aqui. O objetivo
/// (emagrecer ou ganhar massa) é escolhido na tela do plano e fica
/// salvo no aparelho. Quando a conta única estiver ligada, o DietOS
/// passa a ser a fonte do objetivo e o campo vira só leitura.
class DietosAccount {
  DietosAccount({
    this.userName = '',
    this.objective = objectiveLose,
    this.isPro = false,
  });

  /// Nome da pessoa (mesmo perfil do DietOS).
  String userName;

  /// Objetivo do cardápio: 'Emagrecer' ou 'Ganhar massa'.
  String objective;

  /// Assinatura do Marmita da Semana. No MVP a cobrança ainda não
  /// está ligada; o botão de assinar explica isso na tela do plano.
  bool isPro;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'userName': userName,
        'objective': objective,
        'isPro': isPro,
      };

  factory DietosAccount.fromJson(Map<String, dynamic> json) =>
      DietosAccount(
        userName: (json['userName'] as String?) ?? '',
        objective: (json['objective'] as String?) ?? objectiveLose,
        isPro: (json['isPro'] as bool?) ?? false,
      );

  /// Preços para testar (não implementados como cobrança neste MVP).
  static const double monthlyPrice = 19.90;
  static const double fourWeekPrice = 47.00;
}
