import '../models/recipe.dart';

/// Cardápios da semana: 5 dias, segunda a sexta, almoço e jantar.
///
/// Receitas brasileiras de até 15 minutos, com ingredientes fáceis de
/// achar em São Luís (macaxeira, farinha de mandioca, queijo coalho,
/// cuscuz, tapioca, banana-da-terra). Nada de ingrediente importado
/// ou caro. As calorias são estimativas para organização, não são
/// prescrição individual.
const String catProtein = 'Proteínas';
const String catVeg = 'Hortifruti';
const String catGrains = 'Grãos e massas';
const String catDairy = 'Laticínios e ovos';
const String catSeasoning = 'Temperos e outros';

WeekMenu menuFor(String objective) =>
    objective == objectiveGain ? menuGain : menuLose;

/// Cardápio para emagrecer: porções menores, mais legumes e salada,
/// proteína magra em todas as refeições.
const WeekMenu menuLose = WeekMenu(
  objective: objectiveLose,
  days: <DayMenu>[
    DayMenu(
      weekday: 'Segunda',
      lunch: Recipe(
        id: 'emagrecer-seg-almoco',
        name: 'Frango grelhado com arroz integral e salada',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 480,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Peito de frango',
              quantity: 150,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Arroz integral',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Alface', quantity: 4, unit: 'folhas', category: catVeg),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cenoura', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Limão', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Tempere o frango com alho amassado, sal e suco de limão.',
          'Grelhe o frango 5 minutos de cada lado, até dourar.',
          'Cozinhe o arroz integral enquanto o frango grelha.',
          'Monte a salada de alface, tomate e cenoura com azeite e sirva.',
        ],
      ),
      dinner: Recipe(
        id: 'emagrecer-seg-jantar',
        name: 'Omelete de espinafre com tomate',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 280,
        ingredients: <Ingredient>[
          Ingredient(name: 'Ovo', quantity: 2, unit: 'un', category: catDairy),
          Ingredient(
              name: 'Espinafre', quantity: 1, unit: 'xícara', category: catVeg),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Queijo branco',
              quantity: 30,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (chá)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Bata os ovos com uma pitada de sal.',
          'Refogue o espinafre e o tomate no azeite por 2 minutos.',
          'Jogue os ovos por cima, tampe e deixe firmar.',
          'Salpique o queijo branco por cima e sirva.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Terça',
      lunch: Recipe(
        id: 'emagrecer-ter-almoco',
        name: 'Peixe assado com batata-doce e vinagrete',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 450,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Filé de peixe',
              quantity: 150,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Batata-doce', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Coentro',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Limão', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Tempere o peixe com sal e suco de limão.',
          'Cozinhe a batata-doce em rodelas por 10 minutos.',
          'Asse o peixe 5 minutos de cada lado numa frigideira antiaderente.',
          'Misture tomate, cebola e coentro com azeite para o vinagrete.',
        ],
      ),
      dinner: Recipe(
        id: 'emagrecer-ter-jantar',
        name: 'Sopa de legumes com frango desfiado',
        meal: 'Jantar',
        minutes: 15,
        caloriesEstimate: 300,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Peito de frango',
              quantity: 100,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Cenoura', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Abóbora', quantity: 1, unit: 'xícara', category: catVeg),
          Ingredient(
              name: 'Chuchu', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Cheiro-verde',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Cozinhe o frango com a cenoura, a abóbora e o chuchu por 10 minutos.',
          'Desfie o frango e volte para a panela.',
          'Tempere com alho, cebola e sal.',
          'Finalize com cheiro-verde e sirva quente.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Quarta',
      lunch: Recipe(
        id: 'emagrecer-qua-almoco',
        name: 'Carne moída magra com abóbora e arroz',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 520,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Patinho moído',
              quantity: 150,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Abóbora', quantity: 1, unit: 'xícara', category: catVeg),
          Ingredient(
              name: 'Arroz branco',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cheiro-verde',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Refogue a cebola e o alho, junte a carne moída e doure.',
          'Acrescente o tomate e a abóbora em cubos e cozinhe 8 minutos.',
          'Cozinhe o arroz em outra panela.',
          'Sirva a carne com o arroz e salpique cheiro-verde.',
        ],
      ),
      dinner: Recipe(
        id: 'emagrecer-qua-jantar',
        name: 'Salada de grão-de-bico com atum',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 350,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Grão-de-bico cozido',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Atum em lata',
              quantity: 1,
              unit: 'un',
              category: catProtein),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cebola roxa', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Limão', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Escorra o atum e o grão-de-bico.',
          'Pique o tomate e a cebola roxa em cubos pequenos.',
          'Misture tudo numa tigela.',
          'Tempere com azeite, limão e sal e sirva frio.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Quinta',
      lunch: Recipe(
        id: 'emagrecer-qui-almoco',
        name: 'Frango ao molho de iogurte com cuscuz',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 500,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Peito de frango',
              quantity: 150,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Iogurte natural',
              quantity: 1,
              unit: 'pote',
              category: catDairy),
          Ingredient(
              name: 'Flocão de milho',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Cheiro-verde',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Hidrate o flocão com água e sal e leve à cuscuzeira por 5 minutos.',
          'Corte o frango em tiras e doure com alho e cebola.',
          'Junte o tomate e o iogurte, mexa e desligue antes de ferver.',
          'Sirva o frango com o molho por cima do cuscuz.',
        ],
      ),
      dinner: Recipe(
        id: 'emagrecer-qui-jantar',
        name: 'Abobrinha recheada com carne moída',
        meal: 'Jantar',
        minutes: 15,
        caloriesEstimate: 320,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Abobrinha', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Patinho moído',
              quantity: 120,
              unit: 'g',
              category: catProtein),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Queijo branco',
              quantity: 30,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Corte a abobrinha ao meio e retire o miolo com uma colher.',
          'Refogue a carne moída com cebola, alho e tomate.',
          'Recheie as metades com a carne e salpique o queijo.',
          'Leve ao forno ou à airfryer por 8 minutos.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Sexta',
      lunch: Recipe(
        id: 'emagrecer-sex-almoco',
        name: 'Peixe grelhado com arroz de couve-flor e feijão verde',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 460,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Filé de peixe',
              quantity: 150,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Couve-flor',
              quantity: 1,
              unit: 'xícara',
              category: catVeg),
          Ingredient(
              name: 'Feijão verde',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Limão', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Tempere o peixe com sal e limão e grelhe 5 minutos de cada lado.',
          'Pique a couve-flor bem miúda e refogue 3 minutos no azeite.',
          'Cozinhe o feijão verde com cebola e tomate.',
          'Monte o prato com o peixe, o arroz de couve-flor e o feijão.',
        ],
      ),
      dinner: Recipe(
        id: 'emagrecer-sex-jantar',
        name: 'Omelete de queijo branco com salada',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 300,
        ingredients: <Ingredient>[
          Ingredient(name: 'Ovo', quantity: 2, unit: 'un', category: catDairy),
          Ingredient(
              name: 'Queijo branco',
              quantity: 40,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Alface', quantity: 4, unit: 'folhas', category: catVeg),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cenoura', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (chá)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Bata os ovos com uma pitada de sal.',
          'Despeje na frigideira e espalhe o queijo branco por cima.',
          'Dobre a omelete quando firmar.',
          'Sirva com a salada de alface, tomate e cenoura.',
        ],
      ),
    ),
  ],
);

/// Cardápio para ganhar massa: porções maiores, mais carboidrato e
/// mais proteína em todas as refeições.
const WeekMenu menuGain = WeekMenu(
  objective: objectiveGain,
  days: <DayMenu>[
    DayMenu(
      weekday: 'Segunda',
      lunch: Recipe(
        id: 'massa-seg-almoco',
        name: 'Frango grelhado com arroz, feijão e batata-doce',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 750,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Peito de frango',
              quantity: 200,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Arroz branco',
              quantity: 1.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Feijão carioca',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Batata-doce', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alface', quantity: 4, unit: 'folhas', category: catVeg),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Azeite',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Tempere o frango com alho e sal e grelhe 5 minutos de cada lado.',
          'Cozinhe o arroz, o feijão e a batata-doce.',
          'Monte o prato com arroz, feijão, batata-doce e frango.',
          'Complete com a salada de alface e tomate com azeite.',
        ],
      ),
      dinner: Recipe(
        id: 'massa-seg-jantar',
        name: 'Macarrão com carne moída e queijo',
        meal: 'Jantar',
        minutes: 15,
        caloriesEstimate: 800,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Macarrão espaguete',
              quantity: 120,
              unit: 'g',
              category: catGrains),
          Ingredient(
              name: 'Patinho moído',
              quantity: 150,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Molho de tomate',
              quantity: 0.5,
              unit: 'xícara',
              category: catSeasoning),
          Ingredient(
              name: 'Queijo muçarela',
              quantity: 30,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Cozinhe o macarrão em água com sal.',
          'Refogue a cebola e o alho, doure a carne moída e junte o molho.',
          'Escorra o macarrão e misture com o molho de carne.',
          'Salpique a muçarela por cima e sirva.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Terça',
      lunch: Recipe(
        id: 'massa-ter-almoco',
        name: 'Bife acebolado com arroz, feijão e farofa',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 820,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Bife de patinho',
              quantity: 180,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Arroz branco',
              quantity: 1.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Feijão carioca',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Farinha de mandioca',
              quantity: 0.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(name: 'Cebola', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Banana-da-terra',
              quantity: 0.5,
              unit: 'un',
              category: catVeg),
          Ingredient(
              name: 'Manteiga',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catDairy),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Tempere o bife com alho e sal e grelhe 4 minutos de cada lado.',
          'Refogue a cebola em rodelas na mesma frigideira e jogue por cima.',
          'Faça a farofa: derreta a manteiga, doure a banana e misture a farinha.',
          'Sirva o bife com arroz, feijão e farofa.',
        ],
      ),
      dinner: Recipe(
        id: 'massa-ter-jantar',
        name: 'Sanduíche de frango com ovo e queijo',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 650,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Pão francês',
              quantity: 2,
              unit: 'un',
              category: catGrains),
          Ingredient(
              name: 'Peito de frango',
              quantity: 120,
              unit: 'g',
              category: catProtein),
          Ingredient(name: 'Ovo', quantity: 1, unit: 'un', category: catDairy),
          Ingredient(
              name: 'Queijo muçarela',
              quantity: 30,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Alface', quantity: 2, unit: 'folhas', category: catVeg),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Grelhe o frango temperado e corte em tiras.',
          'Frite o ovo com uma pitada de sal.',
          'Monte o sanduíche com frango, ovo, queijo, alface e tomate.',
          'Feche o pão e sirva ainda quente.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Quarta',
      lunch: Recipe(
        id: 'massa-qua-almoco',
        name: 'Peixe frito com arroz, feijão e purê',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 780,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Filé de peixe',
              quantity: 180,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Arroz branco',
              quantity: 1.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Feijão carioca',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Batata inglesa',
              quantity: 2,
              unit: 'un',
              category: catVeg),
          Ingredient(
              name: 'Leite', quantity: 0.5, unit: 'xícara', category: catDairy),
          Ingredient(
              name: 'Manteiga',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catDairy),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Cozinhe a batata inglesa e amasse com leite e manteiga.',
          'Tempere o peixe com alho e sal e frite 4 minutos de cada lado.',
          'Cozinhe o arroz e o feijão.',
          'Sirva o peixe com arroz, feijão e purê.',
        ],
      ),
      dinner: Recipe(
        id: 'massa-qua-jantar',
        name: 'Omelete de 3 ovos com pão e queijo',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 600,
        ingredients: <Ingredient>[
          Ingredient(name: 'Ovo', quantity: 3, unit: 'un', category: catDairy),
          Ingredient(
              name: 'Queijo muçarela',
              quantity: 40,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Pão francês',
              quantity: 1,
              unit: 'un',
              category: catGrains),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Manteiga',
              quantity: 1,
              unit: 'colher (chá)',
              category: catDairy),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Bata os 3 ovos com sal, tomate e cebola picados.',
          'Derreta a manteiga na frigideira e despeje os ovos.',
          'Espalhe a muçarela, dobre a omelete e deixe derreter.',
          'Sirva com o pão francês.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Quinta',
      lunch: Recipe(
        id: 'massa-qui-almoco',
        name: 'Picadinho de carne com arroz, feijão e macaxeira',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 800,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Acém em cubos',
              quantity: 180,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Arroz branco',
              quantity: 1.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Feijão carioca',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Macaxeira', quantity: 1, unit: 'xícara', category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Cheiro-verde',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Doure os cubos de acém com alho e cebola na panela de pressão.',
          'Cubra com água, tampe e cozinhe 10 minutos depois da pressão.',
          'Cozinhe a macaxeira em pedaços até ficar macia.',
          'Sirva o picadinho com arroz, feijão e macaxeira, com cheiro-verde.',
        ],
      ),
      dinner: Recipe(
        id: 'massa-qui-jantar',
        name: 'Cuscuz com ovo e queijo coalho',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 550,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Flocão de milho',
              quantity: 1.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(name: 'Ovo', quantity: 2, unit: 'un', category: catDairy),
          Ingredient(
              name: 'Queijo coalho',
              quantity: 50,
              unit: 'g',
              category: catDairy),
          Ingredient(
              name: 'Manteiga',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catDairy),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Hidrate o flocão com água e sal e leve à cuscuzeira por 5 minutos.',
          'Frite os ovos com uma pitada de sal.',
          'Grelhe o queijo coalho em fatias até dourar.',
          'Sirva o cuscuz com manteiga, ovos, queijo e tomate.',
        ],
      ),
    ),
    DayMenu(
      weekday: 'Sexta',
      lunch: Recipe(
        id: 'massa-sex-almoco',
        name: 'Frango grelhado com arroz, feijão e batata cozida',
        meal: 'Almoço',
        minutes: 15,
        caloriesEstimate: 780,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Peito de frango',
              quantity: 200,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Arroz branco',
              quantity: 1.5,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Feijão carioca',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Batata inglesa',
              quantity: 1,
              unit: 'un',
              category: catVeg),
          Ingredient(
              name: 'Cebola', quantity: 0.5, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Alho', quantity: 1, unit: 'dente', category: catSeasoning),
          Ingredient(
              name: 'Cheiro-verde',
              quantity: 1,
              unit: 'colher (sopa)',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Tempere o frango com alho e sal e grelhe 5 minutos de cada lado.',
          'Cozinhe a batata em rodelas com sal.',
          'Cozinhe o arroz e o feijão.',
          'Monte o prato e finalize com cheiro-verde.',
        ],
      ),
      dinner: Recipe(
        id: 'massa-sex-jantar',
        name: 'Tapioca com frango e queijo',
        meal: 'Jantar',
        minutes: 10,
        caloriesEstimate: 600,
        ingredients: <Ingredient>[
          Ingredient(
              name: 'Goma de tapioca',
              quantity: 1,
              unit: 'xícara',
              category: catGrains),
          Ingredient(
              name: 'Peito de frango',
              quantity: 120,
              unit: 'g',
              category: catProtein),
          Ingredient(
              name: 'Queijo muçarela',
              quantity: 40,
              unit: 'g',
              category: catDairy),
          Ingredient(name: 'Tomate', quantity: 1, unit: 'un', category: catVeg),
          Ingredient(
              name: 'Orégano',
              quantity: 1,
              unit: 'pitada',
              category: catSeasoning),
          Ingredient(
              name: 'Sal', quantity: 1, unit: 'pitada', category: catSeasoning),
        ],
        steps: <String>[
          'Grelhe o frango temperado e desfie.',
          'Peneire a goma na frigideira quente e deixe firmar.',
          'Recheie com frango, queijo e tomate e dobre ao meio.',
          'Salpique orégano e sirva ainda quente.',
        ],
      ),
    ),
  ],
);
