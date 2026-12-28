/// Leitura do conteúdo reconhecido: tipo de tela e dados pessoais.
library;

import '../../../core/geometry.dart';
import '../../specs/domain/text_policy.dart';
import 'screen_analysis.dart';

const _keywords = <ScreenType, List<String>>{
  ScreenType.login: [
    'entrar', 'senha', 'login', 'cadastre se', 'criar conta', 'esqueci',
    'esqueceu', 'password', 'sign in', 'sign up', 'log in', 'forgot',
  ],
  ScreenType.home: [
    'inicio', 'bem vindo', 'ola', 'bom dia', 'boa tarde', 'boa noite',
    'home', 'welcome', 'hello', 'good morning', 'acesso rapido', 'atalhos',
  ],
  ScreenType.list: [
    'lista', 'todos', 'filtrar', 'ordenar', 'resultados', 'ver mais',
    'list', 'filter', 'sort', 'results', 'see all', 'tarefas', 'tasks',
  ],
  ScreenType.detail: [
    'detalhes', 'descricao', 'avaliacoes', 'sobre', 'caracteristicas',
    'details', 'description', 'reviews', 'about', 'overview',
  ],
  ScreenType.map: [
    'mapa', 'rota', 'km', 'minutos', 'endereco', 'chegada', 'destino',
    'map', 'route', 'directions', 'arrival', 'nearby', 'perto de voce',
  ],
  ScreenType.chat: [
    'mensagem', 'mensagens', 'digite', 'conversa', 'conversas', 'online',
    'message', 'messages', 'chat', 'typing', 'digitando', 'enviar',
  ],
  ScreenType.profile: [
    'perfil', 'meus dados', 'editar perfil', 'seguidores', 'seguindo',
    'profile', 'edit profile', 'followers', 'following', 'minha conta',
  ],
  ScreenType.cart: [
    'carrinho', 'pagamento', 'finalizar', 'total', 'subtotal', 'frete',
    'cartao', 'pix', 'cart', 'checkout', 'payment', 'shipping', 'comprar',
    'pedido', 'boleto',
  ],
  ScreenType.chart: [
    'grafico', 'relatorio', 'estatisticas', 'desempenho', 'resumo',
    'evolucao', 'chart', 'report', 'statistics', 'analytics', 'summary',
    'despesas', 'receitas', 'expenses', 'income', 'saldo', 'progresso',
  ],
  ScreenType.settings: [
    'configuracoes', 'ajustes', 'preferencias', 'notificacoes', 'idioma',
    'privacidade', 'settings', 'preferences', 'notifications', 'language',
    'privacy', 'tema', 'theme', 'sair',
  ],
};

/// Tipo mais provável da tela, por palavras-chave e forma dos blocos.
ScreenType classifyScreen(Iterable<String> texts, Iterable<BlockKind> blocks) {
  final all = ' ${texts.map((t) => tokenize(t).join(' ')).join(' ')} ';
  var best = ScreenType.other;
  var top = 1.0; // Uma única palavra solta não basta.
  for (final MapEntry(key: type, value: words) in _keywords.entries) {
    var score = 0.0;
    for (final w in words) {
      if (all.contains(' $w ')) score += w.contains(' ') ? 1.5 : 1;
    }
    // Um título como "Configurações" é uma pista forte.
    if (texts.take(3).any((t) => words.contains(tokenize(t).join(' ')))) {
      score += 1;
    }
    if (type == ScreenType.list &&
        blocks.where((b) => b == BlockKind.listItem).length >= 4) {
      score += 1.5;
    }
    if (score > top) {
      top = score;
      best = type;
    }
  }
  return best;
}

final _system = RegExp(
  r'^(\d{1,2}[:.h]\d{2}|\d{1,3}\s?%|[2-5]g\+?|lte|vo\s?lte|h\+?|wi-?fi|am|pm|\W+|\d{1,3})$',
  caseSensitive: false,
);

/// Textos normais em uma barra de status: hora, bateria e tipo de rede.
bool isSystemBarText(String text) => text
    .trim()
    .split(RegExp(r'\s+'))
    .every((p) => p.isEmpty || _system.hasMatch(p));

final _email = RegExp(r'[\w.+-]+\s?@\s?[\w-]+(\.[\w-]+)+');
final _cpf = RegExp(r'\d{3}[. ]?\d{3}[. ]?\d{3}[-. ]?\d{2}');
final _phone = RegExp(r'(\+?55\s?)?(\(\d{2}\)\s?|\b\d{2}\s)9?\s?\d{4}[-. ]?\d{4}\b');

/// Confere os dígitos verificadores do CPF.
bool isValidCpf(String s) {
  final d = s.replaceAll(RegExp(r'\D'), '').split('').map(int.parse).toList();
  if (d.length != 11 || d.toSet().length == 1) return false;
  for (final n in [9, 10]) {
    var sum = 0;
    for (var i = 0; i < n; i++) {
      sum += d[i] * (n + 1 - i);
    }
    if (sum * 10 % 11 % 10 != d[n]) return false;
  }
  return true;
}

/// Possíveis dados pessoais. A área cobre só o trecho encontrado na linha.
List<SensitiveSpot> findSensitive(List<OcrText> texts) {
  final out = <SensitiveSpot>[];
  for (final t in texts) {
    void add(SensitiveKind kind, Match m) {
      final n = t.text.length;
      out.add(
        SensitiveSpot(
          kind: kind,
          rect: NRect(
            t.rect.x + t.rect.w * m.start / n,
            t.rect.y,
            t.rect.w * (m.end - m.start) / n,
            t.rect.h,
          ).inflate(0.012, 0.003).clampUnit(0.005),
        ),
      );
    }

    final emails = _email.allMatches(t.text).toList();
    for (final m in emails) {
      add(SensitiveKind.email, m);
    }
    var found = false;
    for (final m in _cpf.allMatches(t.text)) {
      // Com pontuação de CPF é aceito mesmo que o OCR erre um dígito.
      final formatted = RegExp(r'\d{3}\.\d{3}\.\d{3}').hasMatch(m[0]!);
      if (formatted || isValidCpf(m[0]!)) {
        add(SensitiveKind.cpf, m);
        found = true;
      }
    }
    if (!found) {
      for (final m in _phone.allMatches(t.text)) {
        add(SensitiveKind.phone, m);
      }
    }
  }
  return out;
}
