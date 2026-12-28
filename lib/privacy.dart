import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> showPrivacy(BuildContext context) => showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacidade — Marmita da Semana'),
        content: const SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                "O app guarda no aparelho o objetivo escolhido, preferências, marcações do cardápio semanal e itens da lista de compras. Não há conta real, serviço online próprio, anúncios ou cobrança nesta versão. A integração com DietOS ainda não está disponível. Receitas e informações de calorias são exemplos para organização da alimentação, não prescrição individual; o app não diagnostica, trata doenças ou substitui orientação profissional. Responsável pela publicação: Filipe Almeida — Almeida Tech. Contato de privacidade: filipecalm@gmail.com. Se escrever ao suporte, seu endereço e mensagem serão usados para responder. A página web de privacidade usa a infraestrutura do site Almeida Tech, com práticas distintas das do app. Última atualização: 7 de dezembro de 2026."),
            SizedBox(height: 16),
            SelectableText('https://www.almeidatech.online/marmita-da-semana'),
          ]),
        ),
        actions: [
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
            TextButton(
                onPressed: () async {
                  try {
                    await const MethodChannel('almeidatech/privacy')
                        .invokeMethod<void>('open');
                  } catch (_) {
                    if (dialogContext.mounted) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Não foi possível abrir o navegador. O endereço está acima.')));
                    }
                  }
                },
                child: const Text('Abrir página')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Fechar')),
        ],
      ),
    );
