import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'ScreenPlayStore'**
  String get appTitle;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Transforme prints em imagens da loja'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In pt, this message translates to:
  /// **'Crie um projeto, envie os prints do seu app e receba as imagens no tamanho exato da Google Play.'**
  String get homeEmptyBody;

  /// No description provided for @newProject.
  ///
  /// In pt, this message translates to:
  /// **'Novo projeto'**
  String get newProject;

  /// No description provided for @projects.
  ///
  /// In pt, this message translates to:
  /// **'Projetos'**
  String get projects;

  /// No description provided for @imagesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhuma imagem} =1{1 imagem} other{{count} imagens}}'**
  String imagesCount(int count);

  /// No description provided for @webStorageNote.
  ///
  /// In pt, this message translates to:
  /// **'Os projetos ficam salvos somente neste navegador. Limpar os dados do site apaga tudo.'**
  String get webStorageNote;

  /// No description provided for @deleteProject.
  ///
  /// In pt, this message translates to:
  /// **'Excluir projeto'**
  String get deleteProject;

  /// No description provided for @deleteProjectConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir “{name}” e todas as suas imagens? Não é possível desfazer.'**
  String deleteProjectConfirm(String name);

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @continueLabel.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// No description provided for @loadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir os dados salvos.'**
  String get loadFailed;

  /// No description provided for @projectMissing.
  ///
  /// In pt, this message translates to:
  /// **'Este projeto não existe mais.'**
  String get projectMissing;

  /// No description provided for @goHome.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o início'**
  String get goHome;

  /// No description provided for @saveFailed.
  ///
  /// In pt, this message translates to:
  /// **'As últimas alterações não foram salvas. Verifique o espaço em disco.'**
  String get saveFailed;

  /// No description provided for @appData.
  ///
  /// In pt, this message translates to:
  /// **'Dados do app'**
  String get appData;

  /// No description provided for @appDataHint.
  ///
  /// In pt, this message translates to:
  /// **'Só o nome é obrigatório. O resto melhora as frases e as cores.'**
  String get appDataHint;

  /// No description provided for @appName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do app'**
  String get appName;

  /// No description provided for @appNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do app'**
  String get appNameRequired;

  /// No description provided for @shortDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição curta'**
  String get shortDescription;

  /// No description provided for @category.
  ///
  /// In pt, this message translates to:
  /// **'Categoria'**
  String get category;

  /// No description provided for @notInformed.
  ///
  /// In pt, this message translates to:
  /// **'Não informada'**
  String get notInformed;

  /// No description provided for @phraseLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma das frases'**
  String get phraseLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get languageSystem;

  /// No description provided for @portuguese.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get portuguese;

  /// No description provided for @english.
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get english;

  /// No description provided for @brandColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor da marca'**
  String get brandColor;

  /// No description provided for @brandColorNone.
  ///
  /// In pt, this message translates to:
  /// **'Usar as cores do print'**
  String get brandColorNone;

  /// No description provided for @hexColor.
  ///
  /// In pt, this message translates to:
  /// **'Código da cor'**
  String get hexColor;

  /// No description provided for @invalidColor.
  ///
  /// In pt, this message translates to:
  /// **'Use o formato #RRGGBB'**
  String get invalidColor;

  /// No description provided for @catFinance.
  ///
  /// In pt, this message translates to:
  /// **'Finanças'**
  String get catFinance;

  /// No description provided for @catHealth.
  ///
  /// In pt, this message translates to:
  /// **'Saúde e bem-estar'**
  String get catHealth;

  /// No description provided for @catEducation.
  ///
  /// In pt, this message translates to:
  /// **'Educação'**
  String get catEducation;

  /// No description provided for @catProductivity.
  ///
  /// In pt, this message translates to:
  /// **'Produtividade'**
  String get catProductivity;

  /// No description provided for @catShopping.
  ///
  /// In pt, this message translates to:
  /// **'Compras'**
  String get catShopping;

  /// No description provided for @catFood.
  ///
  /// In pt, this message translates to:
  /// **'Comida e bebida'**
  String get catFood;

  /// No description provided for @catTravel.
  ///
  /// In pt, this message translates to:
  /// **'Viagem e transporte'**
  String get catTravel;

  /// No description provided for @catSocial.
  ///
  /// In pt, this message translates to:
  /// **'Social e comunicação'**
  String get catSocial;

  /// No description provided for @catEntertainment.
  ///
  /// In pt, this message translates to:
  /// **'Entretenimento'**
  String get catEntertainment;

  /// No description provided for @catBusiness.
  ///
  /// In pt, this message translates to:
  /// **'Negócios'**
  String get catBusiness;

  /// No description provided for @catOther.
  ///
  /// In pt, this message translates to:
  /// **'Outra'**
  String get catOther;

  /// No description provided for @images.
  ///
  /// In pt, this message translates to:
  /// **'Imagens'**
  String get images;

  /// No description provided for @addImages.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar imagens'**
  String get addImages;

  /// No description provided for @dropHere.
  ///
  /// In pt, this message translates to:
  /// **'Solte as imagens aqui'**
  String get dropHere;

  /// No description provided for @imagesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Escolha os prints do seu app em PNG, JPEG ou WebP.'**
  String get imagesEmpty;

  /// No description provided for @imagesEmptyDrop.
  ///
  /// In pt, this message translates to:
  /// **'Arraste os prints para cá ou escolha os arquivos (PNG, JPEG ou WebP).'**
  String get imagesEmptyDrop;

  /// No description provided for @reorderHint.
  ///
  /// In pt, this message translates to:
  /// **'Arraste para mudar a ordem na loja.'**
  String get reorderHint;

  /// No description provided for @removeImage.
  ///
  /// In pt, this message translates to:
  /// **'Remover imagem'**
  String get removeImage;

  /// No description provided for @moveUp.
  ///
  /// In pt, this message translates to:
  /// **'Mover para cima'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In pt, this message translates to:
  /// **'Mover para baixo'**
  String get moveDown;

  /// No description provided for @rejectedUnsupported.
  ///
  /// In pt, this message translates to:
  /// **'{name}: formato não reconhecido. Use PNG, JPEG ou WebP.'**
  String rejectedUnsupported(String name);

  /// No description provided for @rejectedCorrupted.
  ///
  /// In pt, this message translates to:
  /// **'{name}: arquivo corrompido ou incompleto.'**
  String rejectedCorrupted(String name);

  /// No description provided for @rejectedTooSmall.
  ///
  /// In pt, this message translates to:
  /// **'{name}: pequena demais. O menor lado precisa ter pelo menos 320 px.'**
  String rejectedTooSmall(String name);

  /// No description provided for @dismiss.
  ///
  /// In pt, this message translates to:
  /// **'Dispensar'**
  String get dismiss;

  /// No description provided for @destination.
  ///
  /// In pt, this message translates to:
  /// **'Destino e modo'**
  String get destination;

  /// No description provided for @storeFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato na loja'**
  String get storeFormat;

  /// No description provided for @fmtPhonePortrait.
  ///
  /// In pt, this message translates to:
  /// **'Celular, retrato'**
  String get fmtPhonePortrait;

  /// No description provided for @fmtPhoneLandscape.
  ///
  /// In pt, this message translates to:
  /// **'Celular, paisagem'**
  String get fmtPhoneLandscape;

  /// No description provided for @fmtTablet7Portrait.
  ///
  /// In pt, this message translates to:
  /// **'Tablet 7\", retrato'**
  String get fmtTablet7Portrait;

  /// No description provided for @fmtTablet7Landscape.
  ///
  /// In pt, this message translates to:
  /// **'Tablet 7\", paisagem'**
  String get fmtTablet7Landscape;

  /// No description provided for @fmtTablet10Portrait.
  ///
  /// In pt, this message translates to:
  /// **'Tablet 10\", retrato'**
  String get fmtTablet10Portrait;

  /// No description provided for @fmtTablet10Landscape.
  ///
  /// In pt, this message translates to:
  /// **'Tablet 10\", paisagem'**
  String get fmtTablet10Landscape;

  /// No description provided for @fmtChromebook.
  ///
  /// In pt, this message translates to:
  /// **'Chromebook'**
  String get fmtChromebook;

  /// No description provided for @sizePx.
  ///
  /// In pt, this message translates to:
  /// **'{w} × {h} px'**
  String sizePx(int w, int h);

  /// No description provided for @largeScreenNote.
  ///
  /// In pt, this message translates to:
  /// **'A Google pede imagens sem texto extra neste formato. As imagens são criadas sem frase.'**
  String get largeScreenNote;

  /// No description provided for @mode.
  ///
  /// In pt, this message translates to:
  /// **'Modo'**
  String get mode;

  /// No description provided for @modeAutomatic.
  ///
  /// In pt, this message translates to:
  /// **'Automático'**
  String get modeAutomatic;

  /// No description provided for @modeAutomaticBody.
  ///
  /// In pt, this message translates to:
  /// **'O app escolhe layout, cores, destaque e frase. Você pode editar tudo depois.'**
  String get modeAutomaticBody;

  /// No description provided for @modeManual.
  ///
  /// In pt, this message translates to:
  /// **'Manual'**
  String get modeManual;

  /// No description provided for @modeManualBody.
  ///
  /// In pt, this message translates to:
  /// **'Começa com um modelo neutro e você monta cada imagem.'**
  String get modeManualBody;

  /// No description provided for @changeDiscards.
  ///
  /// In pt, this message translates to:
  /// **'Mudar o formato ou o modo descarta as imagens já geradas, inclusive as editadas.'**
  String get changeDiscards;

  /// No description provided for @generate.
  ///
  /// In pt, this message translates to:
  /// **'Gerar imagens'**
  String get generate;

  /// No description provided for @processing.
  ///
  /// In pt, this message translates to:
  /// **'Gerando imagens'**
  String get processing;

  /// No description provided for @stageWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Na fila'**
  String get stageWaiting;

  /// No description provided for @stageDecoding.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo a imagem'**
  String get stageDecoding;

  /// No description provided for @stageReading.
  ///
  /// In pt, this message translates to:
  /// **'Lendo os textos'**
  String get stageReading;

  /// No description provided for @stageAnalyzing.
  ///
  /// In pt, this message translates to:
  /// **'Procurando a parte importante'**
  String get stageAnalyzing;

  /// No description provided for @stageComposing.
  ///
  /// In pt, this message translates to:
  /// **'Montando a imagem'**
  String get stageComposing;

  /// No description provided for @stageDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronta'**
  String get stageDone;

  /// No description provided for @stageFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gerar'**
  String get stageFailed;

  /// No description provided for @progressOf.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} prontas'**
  String progressOf(int done, int total);

  /// No description provided for @seeResults.
  ///
  /// In pt, this message translates to:
  /// **'Ver resultados'**
  String get seeResults;

  /// No description provided for @processingCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Geração cancelada. O que já ficou pronto foi mantido.'**
  String get processingCancelled;

  /// No description provided for @resume.
  ///
  /// In pt, this message translates to:
  /// **'Continuar geração'**
  String get resume;

  /// No description provided for @review.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get review;

  /// No description provided for @reviewSummary.
  ///
  /// In pt, this message translates to:
  /// **'{ready} de {total} sem avisos'**
  String reviewSummary(int ready, int total);

  /// No description provided for @statusReady.
  ///
  /// In pt, this message translates to:
  /// **'Pronta'**
  String get statusReady;

  /// No description provided for @statusWarning.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 aviso} other{{count} avisos}}'**
  String statusWarning(int count);

  /// No description provided for @statusError.
  ///
  /// In pt, this message translates to:
  /// **'Com erro'**
  String get statusError;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @editImage.
  ///
  /// In pt, this message translates to:
  /// **'Editar imagem {n}'**
  String editImage(int n);

  /// No description provided for @regenerate.
  ///
  /// In pt, this message translates to:
  /// **'Gerar outra versão'**
  String get regenerate;

  /// No description provided for @regenerateAll.
  ///
  /// In pt, this message translates to:
  /// **'Gerar outra versão de todas'**
  String get regenerateAll;

  /// No description provided for @regenerateConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Esta imagem foi editada. Gerar outra versão descarta suas edições.'**
  String get regenerateConfirm;

  /// No description provided for @regenerateAllConfirm.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 imagem foi editada à mão.} other{{count} imagens foram editadas à mão.}} O que fazer com elas?'**
  String regenerateAllConfirm(int count);

  /// No description provided for @keepEdited.
  ///
  /// In pt, this message translates to:
  /// **'Manter as editadas'**
  String get keepEdited;

  /// No description provided for @replaceAll.
  ///
  /// In pt, this message translates to:
  /// **'Substituir todas'**
  String get replaceAll;

  /// No description provided for @replace.
  ///
  /// In pt, this message translates to:
  /// **'Substituir'**
  String get replace;

  /// No description provided for @export.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get export;

  /// No description provided for @moreOptions.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get moreOptions;

  /// No description provided for @viewWarnings.
  ///
  /// In pt, this message translates to:
  /// **'Ver avisos'**
  String get viewWarnings;

  /// No description provided for @issueWrongDimensions.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho incorreto: {d}'**
  String issueWrongDimensions(String d);

  /// No description provided for @issueSideTooSmall.
  ///
  /// In pt, this message translates to:
  /// **'Lado menor que o mínimo: {d}'**
  String issueSideTooSmall(String d);

  /// No description provided for @issueSideTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'Lado maior que o máximo: {d}'**
  String issueSideTooLarge(String d);

  /// No description provided for @issueRatioTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Lado maior passa de 2,3 vezes o menor: {d}'**
  String issueRatioTooLong(String d);

  /// No description provided for @issueHasAlpha.
  ///
  /// In pt, this message translates to:
  /// **'A imagem tem transparência'**
  String get issueHasAlpha;

  /// No description provided for @issueUnsupportedFile.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo não é PNG nem JPEG'**
  String get issueUnsupportedFile;

  /// No description provided for @issueFileTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo tem {d} MB e o limite é 8 MB'**
  String issueFileTooLarge(String d);

  /// No description provided for @issueTooManyImages.
  ///
  /// In pt, this message translates to:
  /// **'A loja aceita no máximo {d} imagens por formato. Remova algumas.'**
  String issueTooManyImages(String d);

  /// No description provided for @issueNoScreenshot.
  ///
  /// In pt, this message translates to:
  /// **'A imagem está sem nenhum print visível'**
  String get issueNoScreenshot;

  /// No description provided for @issueTooFewImages.
  ///
  /// In pt, this message translates to:
  /// **'Este formato pede pelo menos {d} imagens'**
  String issueTooFewImages(String d);

  /// No description provided for @issueBelowRecommendedCount.
  ///
  /// In pt, this message translates to:
  /// **'Com {d} imagens ou mais, o app pode aparecer em destaques da loja'**
  String issueBelowRecommendedCount(String d);

  /// No description provided for @issueTextTooLarge.
  ///
  /// In pt, this message translates to:
  /// **'O texto ocupa {d}% da imagem; o recomendado é até 20%'**
  String issueTextTooLarge(String d);

  /// No description provided for @issueTextOutside.
  ///
  /// In pt, this message translates to:
  /// **'Parte do texto está fora da imagem'**
  String get issueTextOutside;

  /// No description provided for @issueLowContrast.
  ///
  /// In pt, this message translates to:
  /// **'O texto tem pouco contraste com o fundo'**
  String get issueLowContrast;

  /// No description provided for @issueDiscouragedTerm.
  ///
  /// In pt, this message translates to:
  /// **'A Google desaconselha o termo “{d}”'**
  String issueDiscouragedTerm(String d);

  /// No description provided for @issueTextOnLargeScreen.
  ///
  /// In pt, this message translates to:
  /// **'Neste formato, a Google pede para não incluir texto extra'**
  String get issueTextOnLargeScreen;

  /// No description provided for @issuePhoneShotOnLargeScreen.
  ///
  /// In pt, this message translates to:
  /// **'O print parece ser de celular e não representa o app em tela grande'**
  String get issuePhoneShotOnLargeScreen;

  /// No description provided for @issueUpscaled.
  ///
  /// In pt, this message translates to:
  /// **'O print foi ampliado {d} vezes e pode ficar borrado'**
  String issueUpscaled(String d);

  /// No description provided for @issueBusyStatusBar.
  ///
  /// In pt, this message translates to:
  /// **'A barra de status mostra notificações ou operadora. Use a barra limpa.'**
  String get issueBusyStatusBar;

  /// No description provided for @issuePersonalData.
  ///
  /// In pt, this message translates to:
  /// **'Pode haver dados pessoais visíveis. Considere desfocar.'**
  String get issuePersonalData;

  /// No description provided for @issueAnalysisDegraded.
  ///
  /// In pt, this message translates to:
  /// **'A leitura de textos falhou; a frase é genérica'**
  String get issueAnalysisDegraded;

  /// No description provided for @exportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportação'**
  String get exportTitle;

  /// No description provided for @exportValidating.
  ///
  /// In pt, this message translates to:
  /// **'Gerando e conferindo cada arquivo'**
  String get exportValidating;

  /// No description provided for @exportAllValid.
  ///
  /// In pt, this message translates to:
  /// **'Todos os arquivos foram abertos e conferidos'**
  String get exportAllValid;

  /// No description provided for @exportSomeFailed.
  ///
  /// In pt, this message translates to:
  /// **'Algumas imagens falharam. As outras estão prontas.'**
  String get exportSomeFailed;

  /// No description provided for @exportWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Na fila'**
  String get exportWaiting;

  /// No description provided for @exportWorking.
  ///
  /// In pt, this message translates to:
  /// **'Gerando'**
  String get exportWorking;

  /// No description provided for @exportUnexpected.
  ///
  /// In pt, this message translates to:
  /// **'Falha inesperada ao gerar esta imagem'**
  String get exportUnexpected;

  /// No description provided for @exportAsJpeg.
  ///
  /// In pt, this message translates to:
  /// **'Exportar em JPEG'**
  String get exportAsJpeg;

  /// No description provided for @fileSize.
  ///
  /// In pt, this message translates to:
  /// **'{mb} MB'**
  String fileSize(String mb);

  /// No description provided for @deliverFolder.
  ///
  /// In pt, this message translates to:
  /// **'Salvar em uma pasta'**
  String get deliverFolder;

  /// No description provided for @deliverZip.
  ///
  /// In pt, this message translates to:
  /// **'Baixar ZIP'**
  String get deliverZip;

  /// No description provided for @deliverZipDesktop.
  ///
  /// In pt, this message translates to:
  /// **'Salvar ZIP'**
  String get deliverZipDesktop;

  /// No description provided for @deliverEach.
  ///
  /// In pt, this message translates to:
  /// **'Baixar cada imagem'**
  String get deliverEach;

  /// No description provided for @deliverGallery.
  ///
  /// In pt, this message translates to:
  /// **'Salvar na galeria'**
  String get deliverGallery;

  /// No description provided for @deliverShare.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get deliverShare;

  /// No description provided for @delivered.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos entregues'**
  String get delivered;

  /// No description provided for @deliverFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível gravar. Verifique a permissão e o espaço e tente de novo.'**
  String get deliverFailed;

  /// No description provided for @appLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma do app'**
  String get appLanguage;

  /// No description provided for @cloudTitle.
  ///
  /// In pt, this message translates to:
  /// **'Frases por IA em nuvem'**
  String get cloudTitle;

  /// No description provided for @cloudBody.
  ///
  /// In pt, this message translates to:
  /// **'Opcional e desligado por padrão. Quando ligado, uma versão reduzida de cada print é enviada para gerar as frases.'**
  String get cloudBody;

  /// No description provided for @cloudConsentTitle.
  ///
  /// In pt, this message translates to:
  /// **'Enviar os prints para a nuvem?'**
  String get cloudConsentTitle;

  /// No description provided for @cloudConsentBody.
  ///
  /// In pt, this message translates to:
  /// **'Uma versão reduzida de cada print, o nome e a descrição do app serão enviados à API da Anthropic. Os prints vão sem desfoque: não use telas com dados reais de pessoas. Você paga pelo uso da sua chave e pode desligar quando quiser.'**
  String get cloudConsentBody;

  /// No description provided for @cloudAccept.
  ///
  /// In pt, this message translates to:
  /// **'Concordo e quero ligar'**
  String get cloudAccept;

  /// No description provided for @apiKey.
  ///
  /// In pt, this message translates to:
  /// **'Chave da API'**
  String get apiKey;

  /// No description provided for @apiKeyHelp.
  ///
  /// In pt, this message translates to:
  /// **'Fica no armazenamento seguro deste aparelho.'**
  String get apiKeyHelp;

  /// No description provided for @apiKeySaved.
  ///
  /// In pt, this message translates to:
  /// **'Chave salva'**
  String get apiKeySaved;

  /// No description provided for @apiKeyRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover chave'**
  String get apiKeyRemove;

  /// No description provided for @backendUrl.
  ///
  /// In pt, this message translates to:
  /// **'Endereço do seu backend'**
  String get backendUrl;

  /// No description provided for @backendHelp.
  ///
  /// In pt, this message translates to:
  /// **'Na web, a chave fica no seu servidor. Veja o README.'**
  String get backendHelp;

  /// No description provided for @licenses.
  ///
  /// In pt, this message translates to:
  /// **'Licenças'**
  String get licenses;

  /// No description provided for @specsChecked.
  ///
  /// In pt, this message translates to:
  /// **'Regras da Google Play conferidas em {date}'**
  String specsChecked(String date);

  /// No description provided for @discardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descartar as alterações?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In pt, this message translates to:
  /// **'As edições desta imagem ainda não foram salvas.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get keepEditing;

  /// No description provided for @undo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In pt, this message translates to:
  /// **'Refazer'**
  String get redo;

  /// No description provided for @compare.
  ///
  /// In pt, this message translates to:
  /// **'Segure para ver a versão gerada'**
  String get compare;

  /// No description provided for @restoreAuto.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar a versão gerada'**
  String get restoreAuto;

  /// No description provided for @applyStyleAll.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar o estilo a todas'**
  String get applyStyleAll;

  /// No description provided for @styleApplied.
  ///
  /// In pt, this message translates to:
  /// **'Estilo aplicado a todas as imagens'**
  String get styleApplied;

  /// No description provided for @zoomIn.
  ///
  /// In pt, this message translates to:
  /// **'Aproximar'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In pt, this message translates to:
  /// **'Afastar'**
  String get zoomOut;

  /// No description provided for @zoomFit.
  ///
  /// In pt, this message translates to:
  /// **'Ajustar à tela'**
  String get zoomFit;

  /// No description provided for @layers.
  ///
  /// In pt, this message translates to:
  /// **'Camadas'**
  String get layers;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @layerScreenshot.
  ///
  /// In pt, this message translates to:
  /// **'Print'**
  String get layerScreenshot;

  /// No description provided for @layerText.
  ///
  /// In pt, this message translates to:
  /// **'Texto'**
  String get layerText;

  /// No description provided for @layerHighlight.
  ///
  /// In pt, this message translates to:
  /// **'Destaque'**
  String get layerHighlight;

  /// No description provided for @layerShape.
  ///
  /// In pt, this message translates to:
  /// **'Elemento'**
  String get layerShape;

  /// No description provided for @layerBlur.
  ///
  /// In pt, this message translates to:
  /// **'Desfoque'**
  String get layerBlur;

  /// No description provided for @background.
  ///
  /// In pt, this message translates to:
  /// **'Fundo'**
  String get background;

  /// No description provided for @bringForward.
  ///
  /// In pt, this message translates to:
  /// **'Trazer para a frente'**
  String get bringForward;

  /// No description provided for @sendBackward.
  ///
  /// In pt, this message translates to:
  /// **'Enviar para trás'**
  String get sendBackward;

  /// No description provided for @lock.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear'**
  String get lock;

  /// No description provided for @unlock.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear'**
  String get unlock;

  /// No description provided for @show.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar'**
  String get hide;

  /// No description provided for @duplicate.
  ///
  /// In pt, this message translates to:
  /// **'Duplicar'**
  String get duplicate;

  /// No description provided for @newText.
  ///
  /// In pt, this message translates to:
  /// **'Texto da imagem'**
  String get newText;

  /// No description provided for @textContent.
  ///
  /// In pt, this message translates to:
  /// **'Texto'**
  String get textContent;

  /// No description provided for @suggestions.
  ///
  /// In pt, this message translates to:
  /// **'Frases sugeridas'**
  String get suggestions;

  /// No description provided for @font.
  ///
  /// In pt, this message translates to:
  /// **'Fonte'**
  String get font;

  /// No description provided for @size.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho'**
  String get size;

  /// No description provided for @weight.
  ///
  /// In pt, this message translates to:
  /// **'Peso'**
  String get weight;

  /// No description provided for @color.
  ///
  /// In pt, this message translates to:
  /// **'Cor'**
  String get color;

  /// No description provided for @alignment.
  ///
  /// In pt, this message translates to:
  /// **'Alinhamento das linhas'**
  String get alignment;

  /// No description provided for @alignLeft.
  ///
  /// In pt, this message translates to:
  /// **'À esquerda'**
  String get alignLeft;

  /// No description provided for @alignCenter.
  ///
  /// In pt, this message translates to:
  /// **'Ao centro'**
  String get alignCenter;

  /// No description provided for @alignRight.
  ///
  /// In pt, this message translates to:
  /// **'À direita'**
  String get alignRight;

  /// No description provided for @letterSpacing.
  ///
  /// In pt, this message translates to:
  /// **'Espaço entre letras'**
  String get letterSpacing;

  /// No description provided for @lineHeight.
  ///
  /// In pt, this message translates to:
  /// **'Altura da linha'**
  String get lineHeight;

  /// No description provided for @shadow.
  ///
  /// In pt, this message translates to:
  /// **'Sombra'**
  String get shadow;

  /// No description provided for @emphasisWord.
  ///
  /// In pt, this message translates to:
  /// **'Palavra em destaque'**
  String get emphasisWord;

  /// No description provided for @none.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma'**
  String get none;

  /// No description provided for @emphasisColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor do destaque'**
  String get emphasisColor;

  /// No description provided for @position.
  ///
  /// In pt, this message translates to:
  /// **'Posição'**
  String get position;

  /// No description provided for @posX.
  ///
  /// In pt, this message translates to:
  /// **'Horizontal (%)'**
  String get posX;

  /// No description provided for @posY.
  ///
  /// In pt, this message translates to:
  /// **'Vertical (%)'**
  String get posY;

  /// No description provided for @widthPct.
  ///
  /// In pt, this message translates to:
  /// **'Largura (%)'**
  String get widthPct;

  /// No description provided for @heightPct.
  ///
  /// In pt, this message translates to:
  /// **'Altura (%)'**
  String get heightPct;

  /// No description provided for @rotation.
  ///
  /// In pt, this message translates to:
  /// **'Inclinação (°)'**
  String get rotation;

  /// No description provided for @centerH.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar na horizontal'**
  String get centerH;

  /// No description provided for @centerV.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar na vertical'**
  String get centerV;

  /// No description provided for @replaceImage.
  ///
  /// In pt, this message translates to:
  /// **'Trocar imagem'**
  String get replaceImage;

  /// No description provided for @frame.
  ///
  /// In pt, this message translates to:
  /// **'Moldura'**
  String get frame;

  /// No description provided for @frameNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem moldura'**
  String get frameNone;

  /// No description provided for @framePhone.
  ///
  /// In pt, this message translates to:
  /// **'Celular'**
  String get framePhone;

  /// No description provided for @frameTablet.
  ///
  /// In pt, this message translates to:
  /// **'Tablet'**
  String get frameTablet;

  /// No description provided for @frameLaptop.
  ///
  /// In pt, this message translates to:
  /// **'Notebook'**
  String get frameLaptop;

  /// No description provided for @frameColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor da moldura'**
  String get frameColor;

  /// No description provided for @corners.
  ///
  /// In pt, this message translates to:
  /// **'Cantos'**
  String get corners;

  /// No description provided for @crop.
  ///
  /// In pt, this message translates to:
  /// **'Recorte'**
  String get crop;

  /// No description provided for @cropLeft.
  ///
  /// In pt, this message translates to:
  /// **'Esquerda'**
  String get cropLeft;

  /// No description provided for @cropTop.
  ///
  /// In pt, this message translates to:
  /// **'Topo'**
  String get cropTop;

  /// No description provided for @cropRight.
  ///
  /// In pt, this message translates to:
  /// **'Direita'**
  String get cropRight;

  /// No description provided for @cropBottom.
  ///
  /// In pt, this message translates to:
  /// **'Base'**
  String get cropBottom;

  /// No description provided for @cropReset.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer recorte'**
  String get cropReset;

  /// No description provided for @cleanBar.
  ///
  /// In pt, this message translates to:
  /// **'Barra de status limpa'**
  String get cleanBar;

  /// No description provided for @blurSensitive.
  ///
  /// In pt, this message translates to:
  /// **'Desfocar dados pessoais'**
  String get blurSensitive;

  /// No description provided for @effect.
  ///
  /// In pt, this message translates to:
  /// **'Efeito'**
  String get effect;

  /// No description provided for @effectZoom.
  ///
  /// In pt, this message translates to:
  /// **'Ampliar'**
  String get effectZoom;

  /// No description provided for @effectOutline.
  ///
  /// In pt, this message translates to:
  /// **'Contorno'**
  String get effectOutline;

  /// No description provided for @effectShadow.
  ///
  /// In pt, this message translates to:
  /// **'Sombra'**
  String get effectShadow;

  /// No description provided for @effectGlow.
  ///
  /// In pt, this message translates to:
  /// **'Brilho'**
  String get effectGlow;

  /// No description provided for @effectDim.
  ///
  /// In pt, this message translates to:
  /// **'Escurecer o resto'**
  String get effectDim;

  /// No description provided for @intensity.
  ///
  /// In pt, this message translates to:
  /// **'Intensidade'**
  String get intensity;

  /// No description provided for @bgSolid.
  ///
  /// In pt, this message translates to:
  /// **'Cor'**
  String get bgSolid;

  /// No description provided for @bgGradient.
  ///
  /// In pt, this message translates to:
  /// **'Gradiente'**
  String get bgGradient;

  /// No description provided for @bgPattern.
  ///
  /// In pt, this message translates to:
  /// **'Padrão'**
  String get bgPattern;

  /// No description provided for @bgImage.
  ///
  /// In pt, this message translates to:
  /// **'Imagem'**
  String get bgImage;

  /// No description provided for @colorN.
  ///
  /// In pt, this message translates to:
  /// **'Cor {n}'**
  String colorN(int n);

  /// No description provided for @angle.
  ///
  /// In pt, this message translates to:
  /// **'Ângulo'**
  String get angle;

  /// No description provided for @patternDots.
  ///
  /// In pt, this message translates to:
  /// **'Pontos'**
  String get patternDots;

  /// No description provided for @patternGrid.
  ///
  /// In pt, this message translates to:
  /// **'Grade'**
  String get patternGrid;

  /// No description provided for @patternDiagonal.
  ///
  /// In pt, this message translates to:
  /// **'Diagonais'**
  String get patternDiagonal;

  /// No description provided for @patternCircles.
  ///
  /// In pt, this message translates to:
  /// **'Círculos'**
  String get patternCircles;

  /// No description provided for @patternWaves.
  ///
  /// In pt, this message translates to:
  /// **'Ondas'**
  String get patternWaves;

  /// No description provided for @patternColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor do padrão'**
  String get patternColor;

  /// No description provided for @patternScale.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho do padrão'**
  String get patternScale;

  /// No description provided for @chooseImage.
  ///
  /// In pt, this message translates to:
  /// **'Escolher imagem'**
  String get chooseImage;

  /// No description provided for @blurAmount.
  ///
  /// In pt, this message translates to:
  /// **'Desfoque'**
  String get blurAmount;

  /// No description provided for @darken.
  ///
  /// In pt, this message translates to:
  /// **'Escurecer'**
  String get darken;

  /// No description provided for @shapeRectangle.
  ///
  /// In pt, this message translates to:
  /// **'Retângulo'**
  String get shapeRectangle;

  /// No description provided for @shapeEllipse.
  ///
  /// In pt, this message translates to:
  /// **'Círculo'**
  String get shapeEllipse;

  /// No description provided for @shapeLine.
  ///
  /// In pt, this message translates to:
  /// **'Linha'**
  String get shapeLine;

  /// No description provided for @shapeArrow.
  ///
  /// In pt, this message translates to:
  /// **'Seta'**
  String get shapeArrow;

  /// No description provided for @shapeBadge.
  ///
  /// In pt, this message translates to:
  /// **'Selo'**
  String get shapeBadge;

  /// No description provided for @badgeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Texto do selo'**
  String get badgeLabel;

  /// No description provided for @badgeDefault.
  ///
  /// In pt, this message translates to:
  /// **'Destaque'**
  String get badgeDefault;

  /// No description provided for @labelColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor do texto'**
  String get labelColor;

  /// No description provided for @filled.
  ///
  /// In pt, this message translates to:
  /// **'Preenchido'**
  String get filled;

  /// No description provided for @stroke.
  ///
  /// In pt, this message translates to:
  /// **'Espessura'**
  String get stroke;

  /// No description provided for @noSelection.
  ///
  /// In pt, this message translates to:
  /// **'Toque em uma parte da imagem para editar.'**
  String get noSelection;

  /// No description provided for @imageLoadFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a imagem original.'**
  String get imageLoadFailed;

  /// No description provided for @opacity.
  ///
  /// In pt, this message translates to:
  /// **'Opacidade'**
  String get opacity;

  /// No description provided for @canvasLabel.
  ///
  /// In pt, this message translates to:
  /// **'Imagem {n} em edição'**
  String canvasLabel(int n);

  /// No description provided for @sizeDown.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir'**
  String get sizeDown;

  /// No description provided for @sizeUp.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar'**
  String get sizeUp;

  /// No description provided for @placeLeft.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar à esquerda'**
  String get placeLeft;

  /// No description provided for @placeCenter.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar ao centro'**
  String get placeCenter;

  /// No description provided for @placeRight.
  ///
  /// In pt, this message translates to:
  /// **'Alinhar à direita'**
  String get placeRight;

  /// No description provided for @quickHint.
  ///
  /// In pt, this message translates to:
  /// **'Toque em um texto ou imagem para ajustar'**
  String get quickHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
