// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'ScreenPlayStore';

  @override
  String get homeEmptyTitle => 'Transforme prints em imagens da loja';

  @override
  String get homeEmptyBody =>
      'Crie um projeto, envie os prints do seu app e receba as imagens no tamanho exato da Google Play.';

  @override
  String get newProject => 'Novo projeto';

  @override
  String get projects => 'Projetos';

  @override
  String imagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens',
      one: '1 imagem',
      zero: 'Nenhuma imagem',
    );
    return '$_temp0';
  }

  @override
  String get webStorageNote =>
      'Os projetos ficam salvos somente neste navegador. Limpar os dados do site apaga tudo.';

  @override
  String get deleteProject => 'Excluir projeto';

  @override
  String deleteProjectConfirm(String name) {
    return 'Excluir “$name” e todas as suas imagens? Não é possível desfazer.';
  }

  @override
  String get delete => 'Excluir';

  @override
  String get cancel => 'Cancelar';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get back => 'Voltar';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get close => 'Fechar';

  @override
  String get save => 'Salvar';

  @override
  String get settings => 'Configurações';

  @override
  String get loadFailed => 'Não foi possível abrir os dados salvos.';

  @override
  String get projectMissing => 'Este projeto não existe mais.';

  @override
  String get goHome => 'Ir para o início';

  @override
  String get saveFailed =>
      'As últimas alterações não foram salvas. Verifique o espaço em disco.';

  @override
  String get appData => 'Dados do app';

  @override
  String get appDataHint =>
      'Só o nome é obrigatório. O resto melhora as frases e as cores.';

  @override
  String get appName => 'Nome do app';

  @override
  String get appNameRequired => 'Informe o nome do app';

  @override
  String get shortDescription => 'Descrição curta';

  @override
  String get category => 'Categoria';

  @override
  String get notInformed => 'Não informada';

  @override
  String get phraseLanguage => 'Idioma das frases';

  @override
  String get languageSystem => 'Automático';

  @override
  String get portuguese => 'Português';

  @override
  String get english => 'Inglês';

  @override
  String get brandColor => 'Cor da marca';

  @override
  String get brandColorNone => 'Usar as cores do print';

  @override
  String get hexColor => 'Código da cor';

  @override
  String get invalidColor => 'Use o formato #RRGGBB';

  @override
  String get catFinance => 'Finanças';

  @override
  String get catHealth => 'Saúde e bem-estar';

  @override
  String get catEducation => 'Educação';

  @override
  String get catProductivity => 'Produtividade';

  @override
  String get catShopping => 'Compras';

  @override
  String get catFood => 'Comida e bebida';

  @override
  String get catTravel => 'Viagem e transporte';

  @override
  String get catSocial => 'Social e comunicação';

  @override
  String get catEntertainment => 'Entretenimento';

  @override
  String get catBusiness => 'Negócios';

  @override
  String get catOther => 'Outra';

  @override
  String get images => 'Imagens';

  @override
  String get addImages => 'Adicionar imagens';

  @override
  String get dropHere => 'Solte as imagens aqui';

  @override
  String get imagesEmpty =>
      'Escolha os prints do seu app em PNG, JPEG ou WebP.';

  @override
  String get imagesEmptyDrop =>
      'Arraste os prints para cá ou escolha os arquivos (PNG, JPEG ou WebP).';

  @override
  String get reorderHint => 'Arraste para mudar a ordem na loja.';

  @override
  String get removeImage => 'Remover imagem';

  @override
  String get moveUp => 'Mover para cima';

  @override
  String get moveDown => 'Mover para baixo';

  @override
  String rejectedUnsupported(String name) {
    return '$name: formato não reconhecido. Use PNG, JPEG ou WebP.';
  }

  @override
  String rejectedCorrupted(String name) {
    return '$name: arquivo corrompido ou incompleto.';
  }

  @override
  String rejectedTooSmall(String name) {
    return '$name: pequena demais. O menor lado precisa ter pelo menos 320 px.';
  }

  @override
  String get dismiss => 'Dispensar';

  @override
  String get destination => 'Destino e modo';

  @override
  String get storeFormat => 'Formato na loja';

  @override
  String get fmtPhonePortrait => 'Celular, retrato';

  @override
  String get fmtPhoneLandscape => 'Celular, paisagem';

  @override
  String get fmtTablet7Portrait => 'Tablet 7\", retrato';

  @override
  String get fmtTablet7Landscape => 'Tablet 7\", paisagem';

  @override
  String get fmtTablet10Portrait => 'Tablet 10\", retrato';

  @override
  String get fmtTablet10Landscape => 'Tablet 10\", paisagem';

  @override
  String get fmtChromebook => 'Chromebook';

  @override
  String sizePx(int w, int h) {
    return '$w × $h px';
  }

  @override
  String get largeScreenNote =>
      'A Google pede imagens sem texto extra neste formato. As imagens são criadas sem frase.';

  @override
  String get mode => 'Modo';

  @override
  String get modeAutomatic => 'Automático';

  @override
  String get modeAutomaticBody =>
      'O app escolhe layout, cores, destaque e frase. Você pode editar tudo depois.';

  @override
  String get modeManual => 'Manual';

  @override
  String get modeManualBody =>
      'Começa com um modelo neutro e você monta cada imagem.';

  @override
  String get changeDiscards =>
      'Mudar o formato ou o modo descarta as imagens já geradas, inclusive as editadas.';

  @override
  String get generate => 'Gerar imagens';

  @override
  String get processing => 'Gerando imagens';

  @override
  String get stageWaiting => 'Na fila';

  @override
  String get stageDecoding => 'Abrindo a imagem';

  @override
  String get stageReading => 'Lendo os textos';

  @override
  String get stageAnalyzing => 'Procurando a parte importante';

  @override
  String get stageComposing => 'Montando a imagem';

  @override
  String get stageDone => 'Pronta';

  @override
  String get stageFailed => 'Não foi possível gerar';

  @override
  String progressOf(int done, int total) {
    return '$done de $total prontas';
  }

  @override
  String get seeResults => 'Ver resultados';

  @override
  String get processingCancelled =>
      'Geração cancelada. O que já ficou pronto foi mantido.';

  @override
  String get resume => 'Continuar geração';

  @override
  String get review => 'Revisão';

  @override
  String reviewSummary(int ready, int total) {
    return '$ready de $total sem avisos';
  }

  @override
  String get statusReady => 'Pronta';

  @override
  String statusWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String get statusError => 'Com erro';

  @override
  String get edit => 'Editar';

  @override
  String editImage(int n) {
    return 'Editar imagem $n';
  }

  @override
  String get regenerate => 'Gerar outra versão';

  @override
  String get regenerateAll => 'Gerar outra versão de todas';

  @override
  String get regenerateConfirm =>
      'Esta imagem foi editada. Gerar outra versão descarta suas edições.';

  @override
  String regenerateAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imagens foram editadas à mão.',
      one: '1 imagem foi editada à mão.',
    );
    return '$_temp0 O que fazer com elas?';
  }

  @override
  String get keepEdited => 'Manter as editadas';

  @override
  String get replaceAll => 'Substituir todas';

  @override
  String get replace => 'Substituir';

  @override
  String get export => 'Exportar';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get viewWarnings => 'Ver avisos';

  @override
  String issueWrongDimensions(String d) {
    return 'Tamanho incorreto: $d';
  }

  @override
  String issueSideTooSmall(String d) {
    return 'Lado menor que o mínimo: $d';
  }

  @override
  String issueSideTooLarge(String d) {
    return 'Lado maior que o máximo: $d';
  }

  @override
  String issueRatioTooLong(String d) {
    return 'Lado maior passa de 2,3 vezes o menor: $d';
  }

  @override
  String get issueHasAlpha => 'A imagem tem transparência';

  @override
  String get issueUnsupportedFile => 'O arquivo não é PNG nem JPEG';

  @override
  String issueFileTooLarge(String d) {
    return 'O arquivo tem $d MB e o limite é 8 MB';
  }

  @override
  String issueTooManyImages(String d) {
    return 'A loja aceita no máximo $d imagens por formato. Remova algumas.';
  }

  @override
  String get issueNoScreenshot => 'A imagem está sem nenhum print visível';

  @override
  String issueTooFewImages(String d) {
    return 'Este formato pede pelo menos $d imagens';
  }

  @override
  String issueBelowRecommendedCount(String d) {
    return 'Com $d imagens ou mais, o app pode aparecer em destaques da loja';
  }

  @override
  String issueTextTooLarge(String d) {
    return 'O texto ocupa $d% da imagem; o recomendado é até 20%';
  }

  @override
  String get issueTextOutside => 'Parte do texto está fora da imagem';

  @override
  String get issueLowContrast => 'O texto tem pouco contraste com o fundo';

  @override
  String issueDiscouragedTerm(String d) {
    return 'A Google desaconselha o termo “$d”';
  }

  @override
  String get issueTextOnLargeScreen =>
      'Neste formato, a Google pede para não incluir texto extra';

  @override
  String get issuePhoneShotOnLargeScreen =>
      'O print parece ser de celular e não representa o app em tela grande';

  @override
  String issueUpscaled(String d) {
    return 'O print foi ampliado $d vezes e pode ficar borrado';
  }

  @override
  String get issueBusyStatusBar =>
      'A barra de status mostra notificações ou operadora. Use a barra limpa.';

  @override
  String get issuePersonalData =>
      'Pode haver dados pessoais visíveis. Considere desfocar.';

  @override
  String get issueAnalysisDegraded =>
      'A leitura de textos falhou; a frase é genérica';

  @override
  String get exportTitle => 'Exportação';

  @override
  String get exportValidating => 'Gerando e conferindo cada arquivo';

  @override
  String get exportAllValid => 'Todos os arquivos foram abertos e conferidos';

  @override
  String get exportSomeFailed =>
      'Algumas imagens falharam. As outras estão prontas.';

  @override
  String get exportWaiting => 'Na fila';

  @override
  String get exportWorking => 'Gerando';

  @override
  String get exportUnexpected => 'Falha inesperada ao gerar esta imagem';

  @override
  String get exportAsJpeg => 'Exportar em JPEG';

  @override
  String fileSize(String mb) {
    return '$mb MB';
  }

  @override
  String get deliverFolder => 'Salvar em uma pasta';

  @override
  String get deliverZip => 'Baixar ZIP';

  @override
  String get deliverZipDesktop => 'Salvar ZIP';

  @override
  String get deliverEach => 'Baixar cada imagem';

  @override
  String get deliverGallery => 'Salvar na galeria';

  @override
  String get deliverShare => 'Compartilhar';

  @override
  String get delivered => 'Arquivos entregues';

  @override
  String get deliverFailed =>
      'Não foi possível gravar. Verifique a permissão e o espaço e tente de novo.';

  @override
  String get appLanguage => 'Idioma do app';

  @override
  String get cloudTitle => 'Frases por IA em nuvem';

  @override
  String get cloudBody =>
      'Opcional e desligado por padrão. Quando ligado, uma versão reduzida de cada print é enviada para gerar as frases.';

  @override
  String get cloudConsentTitle => 'Enviar os prints para a nuvem?';

  @override
  String get cloudConsentBody =>
      'Uma versão reduzida de cada print, o nome e a descrição do app serão enviados à API da Anthropic. Os prints vão sem desfoque: não use telas com dados reais de pessoas. Você paga pelo uso da sua chave e pode desligar quando quiser.';

  @override
  String get cloudAccept => 'Concordo e quero ligar';

  @override
  String get apiKey => 'Chave da API';

  @override
  String get apiKeyHelp => 'Fica no armazenamento seguro deste aparelho.';

  @override
  String get apiKeySaved => 'Chave salva';

  @override
  String get apiKeyRemove => 'Remover chave';

  @override
  String get backendUrl => 'Endereço do seu backend';

  @override
  String get backendHelp =>
      'Na web, a chave fica no seu servidor. Veja o README.';

  @override
  String get licenses => 'Licenças';

  @override
  String specsChecked(String date) {
    return 'Regras da Google Play conferidas em $date';
  }

  @override
  String get discardTitle => 'Descartar as alterações?';

  @override
  String get discardBody => 'As edições desta imagem ainda não foram salvas.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get undo => 'Desfazer';

  @override
  String get redo => 'Refazer';

  @override
  String get compare => 'Segure para ver a versão gerada';

  @override
  String get restoreAuto => 'Restaurar a versão gerada';

  @override
  String get applyStyleAll => 'Aplicar o estilo a todas';

  @override
  String get styleApplied => 'Estilo aplicado a todas as imagens';

  @override
  String get zoomIn => 'Aproximar';

  @override
  String get zoomOut => 'Afastar';

  @override
  String get zoomFit => 'Ajustar à tela';

  @override
  String get layers => 'Camadas';

  @override
  String get add => 'Adicionar';

  @override
  String get layerScreenshot => 'Print';

  @override
  String get layerText => 'Texto';

  @override
  String get layerHighlight => 'Destaque';

  @override
  String get layerShape => 'Elemento';

  @override
  String get layerBlur => 'Desfoque';

  @override
  String get background => 'Fundo';

  @override
  String get bringForward => 'Trazer para a frente';

  @override
  String get sendBackward => 'Enviar para trás';

  @override
  String get lock => 'Bloquear';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get show => 'Mostrar';

  @override
  String get hide => 'Ocultar';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get newText => 'Texto da imagem';

  @override
  String get textContent => 'Texto';

  @override
  String get suggestions => 'Frases sugeridas';

  @override
  String get font => 'Fonte';

  @override
  String get size => 'Tamanho';

  @override
  String get weight => 'Peso';

  @override
  String get color => 'Cor';

  @override
  String get alignment => 'Alinhamento das linhas';

  @override
  String get alignLeft => 'À esquerda';

  @override
  String get alignCenter => 'Ao centro';

  @override
  String get alignRight => 'À direita';

  @override
  String get letterSpacing => 'Espaço entre letras';

  @override
  String get lineHeight => 'Altura da linha';

  @override
  String get shadow => 'Sombra';

  @override
  String get emphasisWord => 'Palavra em destaque';

  @override
  String get none => 'Nenhuma';

  @override
  String get emphasisColor => 'Cor do destaque';

  @override
  String get position => 'Posição';

  @override
  String get posX => 'Horizontal (%)';

  @override
  String get posY => 'Vertical (%)';

  @override
  String get widthPct => 'Largura (%)';

  @override
  String get heightPct => 'Altura (%)';

  @override
  String get rotation => 'Inclinação (°)';

  @override
  String get centerH => 'Centralizar na horizontal';

  @override
  String get centerV => 'Centralizar na vertical';

  @override
  String get replaceImage => 'Trocar imagem';

  @override
  String get frame => 'Moldura';

  @override
  String get frameNone => 'Sem moldura';

  @override
  String get framePhone => 'Celular';

  @override
  String get frameTablet => 'Tablet';

  @override
  String get frameLaptop => 'Notebook';

  @override
  String get frameColor => 'Cor da moldura';

  @override
  String get corners => 'Cantos';

  @override
  String get crop => 'Recorte';

  @override
  String get cropLeft => 'Esquerda';

  @override
  String get cropTop => 'Topo';

  @override
  String get cropRight => 'Direita';

  @override
  String get cropBottom => 'Base';

  @override
  String get cropReset => 'Desfazer recorte';

  @override
  String get cleanBar => 'Barra de status limpa';

  @override
  String get blurSensitive => 'Desfocar dados pessoais';

  @override
  String get effect => 'Efeito';

  @override
  String get effectZoom => 'Ampliar';

  @override
  String get effectOutline => 'Contorno';

  @override
  String get effectShadow => 'Sombra';

  @override
  String get effectGlow => 'Brilho';

  @override
  String get effectDim => 'Escurecer o resto';

  @override
  String get intensity => 'Intensidade';

  @override
  String get bgSolid => 'Cor';

  @override
  String get bgGradient => 'Gradiente';

  @override
  String get bgPattern => 'Padrão';

  @override
  String get bgImage => 'Imagem';

  @override
  String colorN(int n) {
    return 'Cor $n';
  }

  @override
  String get angle => 'Ângulo';

  @override
  String get patternDots => 'Pontos';

  @override
  String get patternGrid => 'Grade';

  @override
  String get patternDiagonal => 'Diagonais';

  @override
  String get patternCircles => 'Círculos';

  @override
  String get patternWaves => 'Ondas';

  @override
  String get patternColor => 'Cor do padrão';

  @override
  String get patternScale => 'Tamanho do padrão';

  @override
  String get chooseImage => 'Escolher imagem';

  @override
  String get blurAmount => 'Desfoque';

  @override
  String get darken => 'Escurecer';

  @override
  String get shapeRectangle => 'Retângulo';

  @override
  String get shapeEllipse => 'Círculo';

  @override
  String get shapeLine => 'Linha';

  @override
  String get shapeArrow => 'Seta';

  @override
  String get shapeBadge => 'Selo';

  @override
  String get badgeLabel => 'Texto do selo';

  @override
  String get badgeDefault => 'Destaque';

  @override
  String get labelColor => 'Cor do texto';

  @override
  String get filled => 'Preenchido';

  @override
  String get stroke => 'Espessura';

  @override
  String get noSelection => 'Toque em uma parte da imagem para editar.';

  @override
  String get imageLoadFailed => 'Não foi possível abrir a imagem original.';

  @override
  String get opacity => 'Opacidade';

  @override
  String canvasLabel(int n) {
    return 'Imagem $n em edição';
  }

  @override
  String get sizeDown => 'Diminuir';

  @override
  String get sizeUp => 'Aumentar';

  @override
  String get placeLeft => 'Alinhar à esquerda';

  @override
  String get placeCenter => 'Alinhar ao centro';

  @override
  String get placeRight => 'Alinhar à direita';

  @override
  String get quickHint => 'Toque em um texto ou imagem para ajustar';
}
