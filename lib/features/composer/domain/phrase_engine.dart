import 'dart:math' as math;

import '../../analysis/domain/screen_analysis.dart';
import '../../projects/domain/project.dart';
import '../../specs/domain/text_policy.dart';

class PhraseRequest {
  const PhraseRequest({
    required this.app,
    required this.type,
    this.texts = const [],
    this.seed = 0,
    this.used = const {},
    this.count = 3,
  });

  final AppInfo app;
  final ScreenType type;
  final List<OcrText> texts;
  final int seed;

  /// Frases já usadas no conjunto; nenhuma delas é repetida.
  final Set<String> used;
  final int count;
}

/// Gera frases curtas localmente, por tipo de tela, categoria e idioma.
class PhraseEngine {
  const PhraseEngine();

  static const minWords = 3, maxWords = 7, maxLength = 44;

  static int wordCount(String s) =>
      s.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  static bool isAcceptable(String s) {
    final n = wordCount(s);
    return n >= minWords &&
        n <= maxWords &&
        s.length <= maxLength &&
        findDiscouragedTerms(s).isEmpty;
  }

  List<String> suggest(PhraseRequest r) {
    final en = r.app.language == PhraseLanguage.en;
    final types = en ? _typesEn : _typesPt;
    final categories = en ? _categoriesEn : _categoriesPt;
    final random = math.Random(r.seed * 7919 + r.type.index * 101 + 17);

    final title = _headline(r.texts);
    String fill(String t) =>
        t.replaceAll('{app}', r.app.name.trim()).replaceAll('{title}', title ?? '');
    List<String> pool(List<String> templates) => [
      for (final t in templates)
        if (!t.contains('{title}') || title != null) fill(t),
    ]..shuffle(random);

    // Mais específicas primeiro: tipo da tela, categoria e, por fim, gerais.
    final ordered = [
      ...pool(types[r.type] ?? const []),
      ...pool(categories[r.app.category] ?? const []),
      ...pool(en ? _generalEn : _generalPt),
    ];
    final used = r.used.map(foldText).toSet();
    final out = <String>[];
    for (final p in ordered) {
      if (out.length == r.count) break;
      if (isAcceptable(p) && used.add(foldText(p))) out.add(p);
    }
    return out;
  }

  /// Título curto lido na tela, quando serve para compor uma frase.
  static String? _headline(List<OcrText> texts) {
    OcrText? best;
    for (final t in texts) {
      final words = wordCount(t.text);
      if (t.rect.cy < 0.04 || t.rect.cy > 0.35 || t.confidence < 0.85) continue;
      if (words > 2 || t.text.length < 4 || t.text.length > 18) continue;
      if (!RegExp(r"^[\p{L} '-]+$", unicode: true).hasMatch(t.text)) continue;
      if (findDiscouragedTerms(t.text).isNotEmpty) continue;
      if (best == null || t.rect.h > best.rect.h) best = t;
    }
    return best?.text;
  }
}

const _typesPt = <ScreenType, List<String>>{
  ScreenType.login: [
    'Entre com rapidez e segurança',
    'Sua conta sempre protegida',
    'Acesse tudo em segundos',
    'Comece em poucos passos',
    'Um acesso simples e seguro',
    'Seus dados sob seu controle',
    'Entre e continue de onde parou',
    'Cadastro rápido, sem complicação',
  ],
  ScreenType.home: [
    'Tudo o que importa, à vista',
    'Seu dia começa aqui',
    'O essencial em uma só tela',
    'Encontre tudo sem procurar',
    'Sua rotina em um só lugar',
    'Atalhos para o que você usa',
    'Abra e já saiba o que fazer',
    'O {app} organizado para você',
  ],
  ScreenType.list: [
    'Encontre rápido o que precisa',
    'Tudo organizado do seu jeito',
    'Listas claras, decisões fáceis',
    'Filtre e ache em segundos',
    'Nada fica para trás',
    'Cada item no lugar certo',
    'Veja tudo sem se perder',
    'Sua lista sempre em ordem',
  ],
  ScreenType.detail: [
    'Cada detalhe ao seu alcance',
    'Saiba tudo antes de decidir',
    'Informação completa e clara',
    'Entenda tudo em um olhar',
    'Os detalhes que fazem diferença',
    'Decida com mais segurança',
    'Veja de perto o que importa',
    'Mais clareza em cada escolha',
  ],
  ScreenType.map: [
    'Chegue sem se perder',
    'Veja o que está por perto',
    'O caminho certo na sua mão',
    'Acompanhe cada trajeto ao vivo',
    'Encontre lugares ao seu redor',
    'Sua rota, passo a passo',
    'Saiba sempre onde está',
    'Planeje o caminho com calma',
  ],
  ScreenType.chat: [
    'Converse sem complicação',
    'Respostas na hora certa',
    'Fique perto de quem importa',
    'Suas conversas em um lugar',
    'Fale com quem você precisa',
    'Mensagens simples e diretas',
    'Combine tudo por aqui',
    'Nenhuma mensagem se perde',
  ],
  ScreenType.profile: [
    'Um espaço com a sua cara',
    'Seu perfil, do seu jeito',
    'Suas informações sempre à mão',
    'Personalize a sua experiência',
    'Tudo sobre você, organizado',
    'Ajuste cada detalhe do perfil',
    'Sua conta sob controle',
    'Mostre quem você é',
  ],
  ScreenType.cart: [
    'Finalize em poucos toques',
    'Pague com tranquilidade',
    'Revise tudo antes de pagar',
    'Seu pedido sem surpresas',
    'Do carrinho à entrega',
    'Escolha como prefere pagar',
    'Compra simples do início ao fim',
    'Acompanhe o valor em tempo real',
  ],
  ScreenType.chart: [
    'Entenda seus números num olhar',
    'Veja sua evolução com clareza',
    'Dados que viram decisões',
    'Acompanhe cada resultado',
    'Seus resultados, sem planilhas',
    'Enxergue para onde está indo',
    'Relatórios fáceis de entender',
    'Compare e descubra padrões',
  ],
  ScreenType.settings: [
    'Ajuste tudo do seu jeito',
    'Você no controle de tudo',
    'Privacidade nas suas mãos',
    'Configure uma vez, use sempre',
    'Escolha como quer ser avisado',
    'Preferências fáceis de mudar',
    'O {app} se adapta a você',
    'Deixe com a sua cara',
  ],
  ScreenType.other: [
    '{title} de um jeito simples',
    'Conheça {title} por dentro',
    'Simples de usar todos os dias',
    'Feito para facilitar sua rotina',
    'Resolva em poucos toques',
  ],
};

const _categoriesPt = <AppCategory, List<String>>{
  AppCategory.finance: [
    'Seu dinheiro sob controle',
    'Saiba para onde vai cada real',
    'Planeje o mês com calma',
    'Contas em dia, sem susto',
    'Economize sem perder o foco',
  ],
  AppCategory.health: [
    'Cuide de você todos os dias',
    'Pequenos hábitos, grandes mudanças',
    'Sua saúde acompanhada de perto',
    'Evolua no seu ritmo',
    'Bem-estar que cabe na rotina',
  ],
  AppCategory.education: [
    'Aprenda um pouco por dia',
    'Estude no seu ritmo',
    'Seu progresso sempre visível',
    'Aulas que cabem no seu dia',
    'Entenda de verdade cada assunto',
  ],
  AppCategory.productivity: [
    'Faça mais com menos esforço',
    'Suas tarefas sempre em dia',
    'Foque no que importa hoje',
    'Planeje a semana em minutos',
    'Menos correria, mais resultado',
  ],
  AppCategory.shopping: [
    'Ache o que procura rápido',
    'Compre com mais confiança',
    'Acompanhe seu pedido de perto',
    'Seus favoritos sempre à mão',
    'Escolha com calma e segurança',
  ],
  AppCategory.food: [
    'Seu prato favorito mais perto',
    'Escolha, peça e aproveite',
    'Receitas para o dia a dia',
    'Descubra sabores perto de você',
    'Da cozinha para a sua mesa',
  ],
  AppCategory.travel: [
    'Sua viagem toda organizada',
    'Planeje cada parada sem estresse',
    'Roteiros que combinam com você',
    'Tenha a viagem na palma',
    'Descubra lugares incríveis',
  ],
  AppCategory.social: [
    'Compartilhe momentos que importam',
    'Fique perto dos seus amigos',
    'Encontre pessoas como você',
    'Sua comunidade em um lugar',
    'Conexões de verdade todo dia',
  ],
  AppCategory.entertainment: [
    'Diversão para qualquer hora',
    'Descubra algo para curtir hoje',
    'Seus favoritos em um lugar',
    'Continue de onde parou',
    'Entretenimento do seu jeito',
  ],
  AppCategory.business: [
    'Sua equipe na mesma página',
    'Gestão simples para o negócio',
    'Clientes e vendas em ordem',
    'Decisões rápidas com dados claros',
    'O negócio na sua mão',
  ],
};

const _generalPt = [
  'Tudo mais simples com {app}',
  'Feito para o seu dia',
  'Menos passos, mais resultado',
  'Simples do começo ao fim',
  'Use sem precisar de manual',
  'Mais tempo para você',
  'Pensado para ser fácil',
  'Um toque e está pronto',
  'Rapidez em cada tela',
  'Leve, claro e direto',
  'Funciona no seu ritmo',
  'Organização sem esforço',
  'Sua rotina mais leve',
  'Tudo pronto quando precisar',
  'Clareza em cada etapa',
  'Resolva agora, sem enrolação',
  'Do seu jeito, sempre',
  'O que você precisa, aqui',
  'Praticidade para todo dia',
  'Comece e siga sem dúvidas',
  'Tudo ao alcance dos dedos',
  'Conte com {app} todo dia',
  'Uma tela, tudo resolvido',
  'Facilite o que era difícil',
];

const _typesEn = <ScreenType, List<String>>{
  ScreenType.login: [
    'Sign in quickly and safely',
    'Your account stays protected',
    'Get started in seconds',
    'Simple and secure access',
    'Pick up where you left',
    'Your data, your control',
    'Set up without the hassle',
    'One login, everything ready',
  ],
  ScreenType.home: [
    'Everything that matters, at a glance',
    'Your day starts here',
    'The essentials on one screen',
    'Find it without searching',
    'Your routine in one place',
    'Shortcuts to what you use',
    'Open it and know what is next',
    '{app}, organized for you',
  ],
  ScreenType.list: [
    'Find what you need fast',
    'Everything sorted your way',
    'Clear lists, easy decisions',
    'Filter and find in seconds',
    'Nothing gets left behind',
    'Every item in its place',
    'See it all, stay focused',
    'Your list, always tidy',
  ],
  ScreenType.detail: [
    'Every detail within reach',
    'Know more before deciding',
    'Complete and clear information',
    'Understand it at a glance',
    'Details that make a difference',
    'Decide with more confidence',
    'Look closer at what matters',
    'More clarity in every choice',
  ],
  ScreenType.map: [
    'Get there without getting lost',
    'See what is nearby',
    'The right path in hand',
    'Follow every trip live',
    'Discover places around you',
    'Your route, step by step',
    'Always know where you are',
    'Plan the way with ease',
  ],
  ScreenType.chat: [
    'Chat without the hassle',
    'Answers right on time',
    'Stay close to your people',
    'All conversations in one place',
    'Reach whoever you need',
    'Simple and direct messages',
    'Plan everything right here',
    'Never lose a message',
  ],
  ScreenType.profile: [
    'A space that feels yours',
    'Your profile, your way',
    'Your information always handy',
    'Personalize your experience',
    'All about you, organized',
    'Adjust every profile detail',
    'Your account under control',
    'Show who you are',
  ],
  ScreenType.cart: [
    'Check out in a few taps',
    'Pay with peace of mind',
    'Review everything before paying',
    'Your order, no surprises',
    'From cart to doorstep',
    'Choose how you pay',
    'Simple shopping, start to finish',
    'Watch the total as you go',
  ],
  ScreenType.chart: [
    'Understand your numbers at a glance',
    'See your progress clearly',
    'Turn data into decisions',
    'Track every single result',
    'Your results, no spreadsheets',
    'See where you are heading',
    'Reports that make sense',
    'Compare and spot patterns',
  ],
  ScreenType.settings: [
    'Set it up your way',
    'You are in control',
    'Privacy in your hands',
    'Set once, use always',
    'Choose how you get notified',
    'Preferences made easy',
    '{app} adapts to you',
    'Make it feel like yours',
  ],
  ScreenType.other: [
    '{title} made simple',
    'A closer look at {title}',
    'Simple enough for every day',
    'Built to ease your routine',
    'Done in a few taps',
  ],
};

const _categoriesEn = <AppCategory, List<String>>{
  AppCategory.finance: [
    'Your money under control',
    'Know where every dollar goes',
    'Plan the month calmly',
    'Bills on time, no surprises',
    'Save without losing focus',
  ],
  AppCategory.health: [
    'Take care of yourself daily',
    'Small habits, big changes',
    'Your health, closely followed',
    'Progress at your pace',
    'Wellness that fits your day',
  ],
  AppCategory.education: [
    'Learn a little every day',
    'Study at your own pace',
    'Progress you can see',
    'Lessons that fit your day',
    'Really understand each subject',
  ],
  AppCategory.productivity: [
    'Do more with less effort',
    'Tasks always on track',
    'Focus on what matters today',
    'Plan your week in minutes',
    'Less rush, more results',
  ],
  AppCategory.shopping: [
    'Find what you love fast',
    'Shop with more confidence',
    'Follow your order closely',
    'Favorites always at hand',
    'Choose calmly and safely',
  ],
  AppCategory.food: [
    'Your favorite dish, closer',
    'Choose, order and enjoy',
    'Recipes for every day',
    'Discover flavors near you',
    'From the kitchen to you',
  ],
  AppCategory.travel: [
    'Your whole trip, organized',
    'Plan every stop stress-free',
    'Itineraries that suit you',
    'Your journey in one place',
    'Discover amazing places',
  ],
  AppCategory.social: [
    'Share moments that matter',
    'Stay close to friends',
    'Find people like you',
    'Your community in one place',
    'Real connections every day',
  ],
  AppCategory.entertainment: [
    'Fun for any moment',
    'Find something to enjoy today',
    'Your favorites, one place',
    'Continue where you stopped',
    'Entertainment your way',
  ],
  AppCategory.business: [
    'Your team, same page',
    'Simple management for business',
    'Clients and orders in order',
    'Quick decisions, clear data',
    'Your business in hand',
  ],
};

const _generalEn = [
  'Everything simpler with {app}',
  'Made for your day',
  'Fewer steps, more results',
  'Simple from start to finish',
  'No manual needed here',
  'More time for you',
  'Designed to be easy',
  'One tap and done',
  'Speed on every screen',
  'Light, clear and direct',
  'Works at your pace',
  'Effortless organization every day',
  'A lighter daily routine',
  'Ready when you are',
  'Clarity at every step',
  'Solve it without fuss',
  'Always done your way',
  'What you need, here',
  'Handy for every day',
  'Start and keep going',
  'Everything at your fingertips',
  'Count on {app} daily',
  'One screen, all sorted',
  'Hard things made easy',
];
