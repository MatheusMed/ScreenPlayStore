// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ScreenPlayStore';

  @override
  String get homeEmptyTitle => 'Turn screenshots into store images';

  @override
  String get homeEmptyBody =>
      'Create a project, add your app screenshots and get images in the exact Google Play size.';

  @override
  String get newProject => 'New project';

  @override
  String get projects => 'Projects';

  @override
  String imagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
      zero: 'No images',
    );
    return '$_temp0';
  }

  @override
  String get webStorageNote =>
      'Projects are saved only in this browser. Clearing site data deletes everything.';

  @override
  String get deleteProject => 'Delete project';

  @override
  String deleteProjectConfirm(String name) {
    return 'Delete “$name” and all its images? This cannot be undone.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get settings => 'Settings';

  @override
  String get loadFailed => 'Could not open saved data.';

  @override
  String get projectMissing => 'This project no longer exists.';

  @override
  String get goHome => 'Go to home';

  @override
  String get saveFailed =>
      'Your latest changes were not saved. Check your disk space.';

  @override
  String get appData => 'App details';

  @override
  String get appDataHint =>
      'Only the name is required. The rest improves taglines and colors.';

  @override
  String get appName => 'App name';

  @override
  String get appNameRequired => 'Enter the app name';

  @override
  String get shortDescription => 'Short description';

  @override
  String get category => 'Category';

  @override
  String get notInformed => 'Not set';

  @override
  String get phraseLanguage => 'Tagline language';

  @override
  String get languageSystem => 'Automatic';

  @override
  String get portuguese => 'Portuguese';

  @override
  String get english => 'English';

  @override
  String get brandColor => 'Brand color';

  @override
  String get brandColorNone => 'Use screenshot colors';

  @override
  String get hexColor => 'Color code';

  @override
  String get invalidColor => 'Use the #RRGGBB format';

  @override
  String get catFinance => 'Finance';

  @override
  String get catHealth => 'Health and wellness';

  @override
  String get catEducation => 'Education';

  @override
  String get catProductivity => 'Productivity';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catFood => 'Food and drink';

  @override
  String get catTravel => 'Travel and transport';

  @override
  String get catSocial => 'Social and communication';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catBusiness => 'Business';

  @override
  String get catOther => 'Other';

  @override
  String get images => 'Images';

  @override
  String get addImages => 'Add images';

  @override
  String get dropHere => 'Drop images here';

  @override
  String get imagesEmpty => 'Choose your app screenshots in PNG, JPEG or WebP.';

  @override
  String get imagesEmptyDrop =>
      'Drag screenshots here or choose files (PNG, JPEG or WebP).';

  @override
  String get reorderHint => 'Drag to change the store order.';

  @override
  String get removeImage => 'Remove image';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String rejectedUnsupported(String name) {
    return '$name: unrecognized format. Use PNG, JPEG or WebP.';
  }

  @override
  String rejectedCorrupted(String name) {
    return '$name: corrupted or incomplete file.';
  }

  @override
  String rejectedTooSmall(String name) {
    return '$name: too small. The shorter side must be at least 320 px.';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String get destination => 'Destination and mode';

  @override
  String get storeFormat => 'Store format';

  @override
  String get fmtPhonePortrait => 'Phone, portrait';

  @override
  String get fmtPhoneLandscape => 'Phone, landscape';

  @override
  String get fmtTablet7Portrait => '7\" tablet, portrait';

  @override
  String get fmtTablet7Landscape => '7\" tablet, landscape';

  @override
  String get fmtTablet10Portrait => '10\" tablet, portrait';

  @override
  String get fmtTablet10Landscape => '10\" tablet, landscape';

  @override
  String get fmtChromebook => 'Chromebook';

  @override
  String sizePx(int w, int h) {
    return '$w × $h px';
  }

  @override
  String get largeScreenNote =>
      'Google asks for no extra text in this format. Images are created without a tagline.';

  @override
  String get mode => 'Mode';

  @override
  String get modeAutomatic => 'Automatic';

  @override
  String get modeAutomaticBody =>
      'The app picks layout, colors, highlight and tagline. You can edit everything later.';

  @override
  String get modeManual => 'Manual';

  @override
  String get modeManualBody =>
      'Starts from a neutral layout and you build each image.';

  @override
  String get changeDiscards =>
      'Changing the format or mode discards generated images, including edited ones.';

  @override
  String get generate => 'Generate images';

  @override
  String get processing => 'Generating images';

  @override
  String get stageWaiting => 'Queued';

  @override
  String get stageDecoding => 'Opening image';

  @override
  String get stageReading => 'Reading text';

  @override
  String get stageAnalyzing => 'Finding the key area';

  @override
  String get stageComposing => 'Composing image';

  @override
  String get stageDone => 'Ready';

  @override
  String get stageFailed => 'Could not generate';

  @override
  String progressOf(int done, int total) {
    return '$done of $total ready';
  }

  @override
  String get seeResults => 'See results';

  @override
  String get processingCancelled =>
      'Generation cancelled. Finished images were kept.';

  @override
  String get resume => 'Resume generation';

  @override
  String get review => 'Review';

  @override
  String reviewSummary(int ready, int total) {
    return '$ready of $total without warnings';
  }

  @override
  String get statusReady => 'Ready';

  @override
  String statusWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String get statusError => 'Error';

  @override
  String get edit => 'Edit';

  @override
  String editImage(int n) {
    return 'Edit image $n';
  }

  @override
  String get regenerate => 'Generate another version';

  @override
  String get regenerateAll => 'Regenerate all';

  @override
  String get regenerateConfirm =>
      'This image was edited. Generating another version discards your edits.';

  @override
  String regenerateAllConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images were edited by hand.',
      one: '1 image was edited by hand.',
    );
    return '$_temp0 What should happen to them?';
  }

  @override
  String get keepEdited => 'Keep edited ones';

  @override
  String get replaceAll => 'Replace all';

  @override
  String get replace => 'Replace';

  @override
  String get export => 'Export';

  @override
  String get moreOptions => 'More options';

  @override
  String get viewWarnings => 'View warnings';

  @override
  String issueWrongDimensions(String d) {
    return 'Wrong size: $d';
  }

  @override
  String issueSideTooSmall(String d) {
    return 'Side below the minimum: $d';
  }

  @override
  String issueSideTooLarge(String d) {
    return 'Side above the maximum: $d';
  }

  @override
  String issueRatioTooLong(String d) {
    return 'Longer side exceeds 2.3 times the shorter: $d';
  }

  @override
  String get issueHasAlpha => 'The image has transparency';

  @override
  String get issueUnsupportedFile => 'The file is neither PNG nor JPEG';

  @override
  String issueFileTooLarge(String d) {
    return 'The file has $d MB and the limit is 8 MB';
  }

  @override
  String issueTooManyImages(String d) {
    return 'The store accepts at most $d images per format. Remove some.';
  }

  @override
  String get issueNoScreenshot => 'The image has no visible screenshot';

  @override
  String issueTooFewImages(String d) {
    return 'This format needs at least $d images';
  }

  @override
  String issueBelowRecommendedCount(String d) {
    return 'With $d or more images, the app can be featured in the store';
  }

  @override
  String issueTextTooLarge(String d) {
    return 'Text covers $d% of the image; 20% is the recommended limit';
  }

  @override
  String get issueTextOutside => 'Part of the text is outside the image';

  @override
  String get issueLowContrast => 'Text has low contrast with the background';

  @override
  String issueDiscouragedTerm(String d) {
    return 'Google discourages the term “$d”';
  }

  @override
  String get issueTextOnLargeScreen =>
      'Google asks for no extra text in this format';

  @override
  String get issuePhoneShotOnLargeScreen =>
      'The screenshot looks like a phone one and does not show the app on a large screen';

  @override
  String issueUpscaled(String d) {
    return 'The screenshot was enlarged $d times and may look blurry';
  }

  @override
  String get issueBusyStatusBar =>
      'The status bar shows notifications or a carrier. Use the clean bar.';

  @override
  String get issuePersonalData =>
      'Personal data may be visible. Consider blurring it.';

  @override
  String get issueAnalysisDegraded =>
      'Text reading failed; the tagline is generic';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportValidating => 'Generating and checking each file';

  @override
  String get exportAllValid => 'All files were reopened and checked';

  @override
  String get exportSomeFailed => 'Some images failed. The others are ready.';

  @override
  String get exportWaiting => 'Queued';

  @override
  String get exportWorking => 'Generating';

  @override
  String get exportUnexpected => 'Unexpected failure generating this image';

  @override
  String get exportAsJpeg => 'Export as JPEG';

  @override
  String fileSize(String mb) {
    return '$mb MB';
  }

  @override
  String get deliverFolder => 'Save to a folder';

  @override
  String get deliverZip => 'Download ZIP';

  @override
  String get deliverZipDesktop => 'Save ZIP';

  @override
  String get deliverEach => 'Download each image';

  @override
  String get deliverGallery => 'Save to gallery';

  @override
  String get deliverShare => 'Share';

  @override
  String get delivered => 'Files delivered';

  @override
  String get deliverFailed =>
      'Could not write the files. Check permission and free space, then try again.';

  @override
  String get appLanguage => 'App language';

  @override
  String get cloudTitle => 'Cloud AI taglines';

  @override
  String get cloudBody =>
      'Optional and off by default. When on, a reduced version of each screenshot is sent to generate taglines.';

  @override
  String get cloudConsentTitle => 'Send screenshots to the cloud?';

  @override
  String get cloudConsentBody =>
      'A reduced version of each screenshot plus the app name and description will be sent to the Anthropic API. Screenshots are sent unblurred: do not use screens with real personal data. Usage is billed to your key and you can turn this off at any time.';

  @override
  String get cloudAccept => 'I agree, turn it on';

  @override
  String get apiKey => 'API key';

  @override
  String get apiKeyHelp => 'Kept in this device\'s secure storage.';

  @override
  String get apiKeySaved => 'Key saved';

  @override
  String get apiKeyRemove => 'Remove key';

  @override
  String get backendUrl => 'Your backend address';

  @override
  String get backendHelp =>
      'On the web, the key stays on your server. See the README.';

  @override
  String get licenses => 'Licenses';

  @override
  String specsChecked(String date) {
    return 'Google Play rules checked on $date';
  }

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'Edits to this image have not been saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get compare => 'Hold to see the generated version';

  @override
  String get restoreAuto => 'Restore generated version';

  @override
  String get applyStyleAll => 'Apply style to all';

  @override
  String get styleApplied => 'Style applied to all images';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get zoomFit => 'Fit to screen';

  @override
  String get layers => 'Layers';

  @override
  String get add => 'Add';

  @override
  String get layerScreenshot => 'Screenshot';

  @override
  String get layerText => 'Text';

  @override
  String get layerHighlight => 'Highlight';

  @override
  String get layerShape => 'Element';

  @override
  String get layerBlur => 'Blur';

  @override
  String get background => 'Background';

  @override
  String get bringForward => 'Bring forward';

  @override
  String get sendBackward => 'Send backward';

  @override
  String get lock => 'Lock';

  @override
  String get unlock => 'Unlock';

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get newText => 'Image text';

  @override
  String get textContent => 'Text';

  @override
  String get suggestions => 'Suggested taglines';

  @override
  String get font => 'Font';

  @override
  String get size => 'Size';

  @override
  String get weight => 'Weight';

  @override
  String get color => 'Color';

  @override
  String get alignment => 'Line alignment';

  @override
  String get alignLeft => 'Left';

  @override
  String get alignCenter => 'Center';

  @override
  String get alignRight => 'Right';

  @override
  String get letterSpacing => 'Letter spacing';

  @override
  String get lineHeight => 'Line height';

  @override
  String get shadow => 'Shadow';

  @override
  String get emphasisWord => 'Emphasized word';

  @override
  String get none => 'None';

  @override
  String get emphasisColor => 'Emphasis color';

  @override
  String get position => 'Position';

  @override
  String get posX => 'Horizontal (%)';

  @override
  String get posY => 'Vertical (%)';

  @override
  String get widthPct => 'Width (%)';

  @override
  String get heightPct => 'Height (%)';

  @override
  String get rotation => 'Tilt (°)';

  @override
  String get centerH => 'Center horizontally';

  @override
  String get centerV => 'Center vertically';

  @override
  String get replaceImage => 'Replace image';

  @override
  String get frame => 'Frame';

  @override
  String get frameNone => 'No frame';

  @override
  String get framePhone => 'Phone';

  @override
  String get frameTablet => 'Tablet';

  @override
  String get frameLaptop => 'Laptop';

  @override
  String get frameColor => 'Frame color';

  @override
  String get corners => 'Corners';

  @override
  String get crop => 'Crop';

  @override
  String get cropLeft => 'Left';

  @override
  String get cropTop => 'Top';

  @override
  String get cropRight => 'Right';

  @override
  String get cropBottom => 'Bottom';

  @override
  String get cropReset => 'Reset crop';

  @override
  String get cleanBar => 'Clean status bar';

  @override
  String get blurSensitive => 'Blur personal data';

  @override
  String get effect => 'Effect';

  @override
  String get effectZoom => 'Zoom';

  @override
  String get effectOutline => 'Outline';

  @override
  String get effectShadow => 'Shadow';

  @override
  String get effectGlow => 'Glow';

  @override
  String get effectDim => 'Dim the rest';

  @override
  String get intensity => 'Intensity';

  @override
  String get bgSolid => 'Color';

  @override
  String get bgGradient => 'Gradient';

  @override
  String get bgPattern => 'Pattern';

  @override
  String get bgImage => 'Image';

  @override
  String colorN(int n) {
    return 'Color $n';
  }

  @override
  String get angle => 'Angle';

  @override
  String get patternDots => 'Dots';

  @override
  String get patternGrid => 'Grid';

  @override
  String get patternDiagonal => 'Diagonals';

  @override
  String get patternCircles => 'Circles';

  @override
  String get patternWaves => 'Waves';

  @override
  String get patternColor => 'Pattern color';

  @override
  String get patternScale => 'Pattern size';

  @override
  String get chooseImage => 'Choose image';

  @override
  String get blurAmount => 'Blur';

  @override
  String get darken => 'Darken';

  @override
  String get shapeRectangle => 'Rectangle';

  @override
  String get shapeEllipse => 'Ellipse';

  @override
  String get shapeLine => 'Line';

  @override
  String get shapeArrow => 'Arrow';

  @override
  String get shapeBadge => 'Badge';

  @override
  String get badgeLabel => 'Badge text';

  @override
  String get badgeDefault => 'Highlight';

  @override
  String get labelColor => 'Text color';

  @override
  String get filled => 'Filled';

  @override
  String get stroke => 'Thickness';

  @override
  String get noSelection => 'Tap part of the image to edit it.';

  @override
  String get imageLoadFailed => 'Could not open the original image.';

  @override
  String get opacity => 'Opacity';

  @override
  String canvasLabel(int n) {
    return 'Image $n being edited';
  }

  @override
  String get sizeDown => 'Make smaller';

  @override
  String get sizeUp => 'Make larger';

  @override
  String get placeLeft => 'Align left';

  @override
  String get placeCenter => 'Align center';

  @override
  String get placeRight => 'Align right';

  @override
  String get quickHint => 'Tap a text or image to adjust it';
}
