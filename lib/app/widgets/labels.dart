import 'package:material_ui/material_ui.dart';

import '../../features/projects/application/project_controller.dart';
import '../../features/projects/domain/item_review.dart';
import '../../features/projects/domain/project.dart';
import '../../features/specs/domain/play_store_specs.dart';
import '../../features/specs/domain/store_validator.dart';
import '../../l10n/gen/app_localizations.dart';

String issueText(AppLocalizations t, StoreIssue i) => switch (i.code) {
  IssueCode.wrongDimensions => t.issueWrongDimensions(i.detail),
  IssueCode.sideTooSmall => t.issueSideTooSmall(i.detail),
  IssueCode.sideTooLarge => t.issueSideTooLarge(i.detail),
  IssueCode.ratioTooLong => t.issueRatioTooLong(i.detail),
  IssueCode.hasAlpha => t.issueHasAlpha,
  IssueCode.unsupportedFile => t.issueUnsupportedFile,
  IssueCode.fileTooLarge => t.issueFileTooLarge(i.detail),
  IssueCode.tooManyImages => t.issueTooManyImages(i.detail),
  IssueCode.noScreenshot => t.issueNoScreenshot,
  IssueCode.tooFewImages => t.issueTooFewImages(i.detail),
  IssueCode.belowRecommendedCount => t.issueBelowRecommendedCount(i.detail),
  IssueCode.textTooLarge => t.issueTextTooLarge(i.detail),
  IssueCode.textOutside => t.issueTextOutside,
  IssueCode.lowContrast => t.issueLowContrast,
  IssueCode.discouragedTerm => t.issueDiscouragedTerm(i.detail),
  IssueCode.textOnLargeScreen => t.issueTextOnLargeScreen,
  IssueCode.phoneShotOnLargeScreen => t.issuePhoneShotOnLargeScreen,
  IssueCode.upscaled => t.issueUpscaled(i.detail),
  IssueCode.busyStatusBar => t.issueBusyStatusBar,
  IssueCode.personalData => t.issuePersonalData,
  IssueCode.analysisDegraded => t.issueAnalysisDegraded,
};

String formatText(AppLocalizations t, StoreFormat f) => switch (f) {
  StoreFormat.phonePortrait => t.fmtPhonePortrait,
  StoreFormat.phoneLandscape => t.fmtPhoneLandscape,
  StoreFormat.tablet7Portrait => t.fmtTablet7Portrait,
  StoreFormat.tablet7Landscape => t.fmtTablet7Landscape,
  StoreFormat.tablet10Portrait => t.fmtTablet10Portrait,
  StoreFormat.tablet10Landscape => t.fmtTablet10Landscape,
  StoreFormat.chromebook => t.fmtChromebook,
};

String categoryText(AppLocalizations t, AppCategory c) => switch (c) {
  AppCategory.finance => t.catFinance,
  AppCategory.health => t.catHealth,
  AppCategory.education => t.catEducation,
  AppCategory.productivity => t.catProductivity,
  AppCategory.shopping => t.catShopping,
  AppCategory.food => t.catFood,
  AppCategory.travel => t.catTravel,
  AppCategory.social => t.catSocial,
  AppCategory.entertainment => t.catEntertainment,
  AppCategory.business => t.catBusiness,
  AppCategory.other => t.catOther,
};

String stageText(AppLocalizations t, ItemStage s) => switch (s) {
  ItemStage.waiting => t.stageWaiting,
  ItemStage.decoding => t.stageDecoding,
  ItemStage.reading => t.stageReading,
  ItemStage.analyzing => t.stageAnalyzing,
  ItemStage.composing => t.stageComposing,
  ItemStage.done => t.stageDone,
  ItemStage.failed => t.stageFailed,
};

/// Ícone, texto e cor da situação; nunca só a cor.
(IconData, String, Color) statusLook(
  BuildContext context,
  AppLocalizations t,
  ItemStatus s,
  int warnings,
) {
  final c = Theme.of(context).colorScheme;
  return switch (s) {
    ItemStatus.ready => (Icons.check_circle, t.statusReady, c.primary),
    ItemStatus.warning => (
      Icons.warning_amber_rounded,
      t.statusWarning(warnings),
      Theme.of(context).brightness == Brightness.light
          ? const Color(0xff8a5300)
          : const Color(0xffffb951),
    ),
    ItemStatus.error => (Icons.error, t.statusError, c.error),
  };
}
