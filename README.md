# Marmita da Semana — App em Flutter

Cardápio de 5 dias (segunda a sexta) com receitas brasileiras de até
15 minutos e lista de compras automática. Para quem trabalha fora e
quer comer bem durante a semana sem cozinhar todo dia.

> **Aviso honesto:** este projeto foi escrito à mão e revisado linha por
> linha, mas **não foi compilado nesta máquina**. O primeiro
> `flutter run` no seu PC é o teste real, incluindo `flutter test`.
> Se alguma pasta de plataforma se comportar mal, veja a seção "Se der
> erro nas pastas de plataforma" abaixo.

## A ideia, em uma frase

Planeja no domingo, usa todo dia: vê o que comer, dá check na marmita
e na lista de compras e sabe o que falta.

## O que o app faz (MVP)

**Tela 1 — Semana**
- Cardápio de 5 dias do objetivo escolhido (emagrecer ou ganhar
  massa), com almoço e jantar por dia.
- Barra de progresso da semana e check "Comi a marmita" por dia.
- Dica de preparo em lote para o domingo: cozinhar arroz e feijão,
  grelhar as proteínas e montar as marmitas.
- O check da semana recomeça toda segunda-feira.

**Tela 2 — Lista de compras**
- Gerada do cardápio da semana, com as quantidades já somadas
  (o mesmo ingrediente em várias receitas vira um item só).
- Agrupada por categoria (Proteínas, Hortifruti, Grãos e massas,
  Laticínios e ovos, Temperos e outros).
- Check por item, salvo no aparelho. Mudou o objetivo, a lista muda
  junto e os checks dos itens que continuam são mantidos.

**Tela 3 — Objetivo e plano**
- Nome e objetivo do cardápio (emagrecer ou ganhar massa).
- Preço para testar: R$ 19,90 por mês ou R$ 47 pelo plano de
  4 semanas. A cobrança ainda não está ligada neste MVP.

**Tela da receita (ao tocar numa refeição)**
- Ingredientes com quantidades para 1 pessoa e modo de preparo
  passo a passo, sempre em até 15 minutos.

## O cardápio: 20 receitas brasileiras

Em `lib/data/menus.dart`, 2 objetivos x 5 dias x 2 refeições.
Ingredientes fáceis de achar em São Luís (macaxeira, farinha de
mandioca, queijo coalho, cuscuz, tapioca, banana-da-terra). Nada de
ingrediente importado ou caro.

As calorias de cada receita são ESTIMATIVAS para organização, com
valores arredondados. Não são precisão de laboratório nem prescrição
individual, e o app deixa isso claro em todas as telas.

## Regras do MVP (em `lib/services/menu_service.dart`)

- O cardápio depende só do objetivo escolhido.
- Lista de compras = soma do mesmo ingrediente (mesmo nome e mesma
  unidade) em todas as receitas da semana, ordenada por categoria e
  por nome.
- Os checks da lista e os dias comidos ficam salvos no aparelho.
- Testes em `test/menu_service_test.dart`: 5 dias por cardápio, ids
  únicos, receitas de até 15 minutos, soma de ingredientes
  (frango 400 g no emagrecer, 640 g no ganhar massa), ordenação,
  checks, progresso, calorias do dia e da semana, formato brasileiro
  de quantidade.

## Preço para testar (não implementado como cobrança neste MVP)

- Assinatura: R$ 19,90 por mês.
- Plano de 4 semanas: R$ 47, pagamento único.
- Pagamento será via Google Play Billing no Android. Não vender
  assinatura por Pix dentro do app.
- Upsell natural: ebook de nutrição e consulta online.

## O que NÃO está no MVP, de propósito

- Prescrição individual de dieta ou promessa de precisão exata.
- Reconhecimento de alimentos por foto ou por IA.
- Backend novo: tudo fica no aparelho (SharedPreferences em JSON) e
  a sincronização com o DietOS só entra na Fase 2.
- Rede social, chat com nutricionista e marketplace.

## Como instalar o Flutter

1. Baixe o Flutter em <https://docs.flutter.dev/get-started/install>
   e siga o instalador do seu sistema (Windows, macOS ou Linux).
2. Confirme a instalação no terminal:
   ```sh
   flutter doctor
   ```
   Resolva o que o `flutter doctor` apontar (Android Studio e o SDK do
   Android para rodar no celular; Visual Studio com "Desktop development
   with C++" para rodar no Windows).
3. Entre na pasta do projeto:
   ```sh
   cd marmita-da-semana
   flutter pub get
   ```

## Como rodar

```sh
# Ver os aparelhos disponíveis (celular conectado, emulador ou Windows)
flutter devices

# Rodar no Windows
flutter run -d windows

# Rodar no Android (celular com depuração USB ou emulador)
flutter run -d android
```

## Como testar a lógica

```sh
flutter test
```

São 12 testes em `test/menu_service_test.dart`, todos de lógica
pura, sem precisar de celular ou emulador.

## Como gerar o app

```sh
# Windows (gera um .exe na pasta build/windows/x64/runner/Release)
flutter build windows

# Android (gera um .apk)
flutter build apk --release

# Android App Bundle (para publicar na Google Play)
flutter build appbundle --release
```

## Se der erro nas pastas de plataforma

As pastas `android/` e `windows/` foram copiadas do projeto Proteína
do Dia e adaptadas, com o pacote `com.filipecalm.marmitadasemana` e
o nome "Marmita da Semana". Se alguma delas se comportar mal no seu
PC, regenere **sem tocar em `lib/` e `assets/`**:

```sh
flutter create . --platforms=windows,android --project-name=marmita_da_semana --org=com.filipecalm
```

Depois disso, confira no `AndroidManifest.xml` se o nome do app
continua "Marmita da Semana" e rode `flutter pub get` novamente.

## Personalizar

- **Receitas:** edite `lib/data/menus.dart`. Cada receita tem nome,
  refeição, tempo, calorias estimadas, ingredientes e passos.
- **Objetivo padrão:** edite `lib/services/dietos_account.dart`
  (`objective`, padrão "Emagrecer") e os preços
  (`monthlyPrice`, R$ 19,90, e `fourWeekPrice`, R$ 47,00).
- **Cores:** edite `lib/theme/app_theme.dart` (verde e laranja).
- **Ícones do app:** os ícones do Android
  (`android/app/src/main/res/mipmap-*/ic_launcher.png`) e do Windows
  (`windows/runner/resources/app_icon.ico`) foram herdados do Proteína
  do Dia e são genéricos. Troque pela logo do Marmita da Semana antes
  de publicar.

## Estrutura

```
marmita-da-semana/
├── lib/
│   ├── main.dart                    # App e navegação inferior (3 abas)
│   ├── theme/app_theme.dart         # Cores e tema (verde, laranja)
│   ├── models/recipe.dart           # Receita, ingrediente, dia, lista
│   ├── data/menus.dart              # 2 cardápios de 5 dias (20 receitas)
│   ├── services/menu_service.dart   # Lógica pura: lista, checks, progresso
│   ├── services/dietos_account.dart # Conta única com o DietOS (Fase 2)
│   ├── services/storage_service.dart# JSON local, offline primeiro
│   ├── state/app_state.dart         # Estado: objetivo, checks, dias comidos
│   └── screens/
│       ├── home_screen.dart         # Semana: 5 dias, progresso, dica
│       ├── day_screen.dart          # Dia: almoço, jantar, "Comi"
│       ├── recipe_screen.dart       # Receita: ingredientes e preparo
│       ├── shopping_screen.dart     # Lista de compras com check
│       └── plan_screen.dart         # Objetivo, nome e plano
├── test/
│   └── menu_service_test.dart       # 12 testes de lógica pura
├── assets/images/                   # (reservado)
├── android/                         # Runner Android (com.filipecalm.marmitadasemana)
└── windows/                         # Runner Windows (marmita_da_semana)
```
