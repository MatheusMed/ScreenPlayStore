/// Regras da ficha da Google Play para capturas de tela.
///
/// Fonte: https://support.google.com/googleplay/android-developer/answer/9866151
/// Este é o único lugar onde os limites da loja são definidos.
library;

/// Data da última conferência com a página oficial.
const playStoreSpecsCheckedOn = '2026-12-28';

const playStoreSpecsUrl =
    'https://support.google.com/googleplay/android-developer/answer/9866151';

/// Tamanho máximo de cada arquivo (8 MB).
const maxFileBytes = 8 * 1024 * 1024;

/// O lado maior não pode passar de 2,3 vezes o lado menor.
const maxSideRatio = 2.3;

/// Área máxima ocupada pelas frases.
const maxTextAreaFraction = 0.20;

/// Contraste mínimo entre frase e fundo.
const minTextContrast = 4.5;

/// Ampliação do print a partir da qual o usuário é avisado.
const maxUpscale = 1.5;

/// Menor lado aceito para um print enviado.
const minSourceSide = 320;

enum DeviceType {
  phone(
    slug: 'celular',
    minSide: 320,
    maxSide: 3840,
    minCount: 2,
    recommendedCount: 4,
    allowsTagline: true,
  ),
  tablet7(
    slug: 'tablet7',
    minSide: 1080,
    maxSide: 3840,
    minCount: 4,
    recommendedCount: 4,
    allowsTagline: false,
  ),
  tablet10(
    slug: 'tablet10',
    minSide: 1080,
    maxSide: 3840,
    minCount: 4,
    recommendedCount: 4,
    allowsTagline: false,
  ),
  chromebook(
    slug: 'chromebook',
    minSide: 1080,
    maxSide: 3840,
    minCount: 4,
    recommendedCount: 4,
    allowsTagline: false,
  );

  const DeviceType({
    required this.slug,
    required this.minSide,
    required this.maxSide,
    required this.minCount,
    required this.recommendedCount,
    required this.allowsTagline,
  });

  final String slug;
  final int minSide;

  /// Para telas grandes a página cita 7680 px em uma seção e 3840 px em outra.
  /// Usamos o limite mais restrito.
  final int maxSide;
  final int minCount;
  final int recommendedCount;
  final bool allowsTagline;

  int get maxCount => 8;

  bool get isLargeScreen => !allowsTagline;
}

/// Formato de exportação. Novos formatos só precisam de uma entrada aqui.
enum StoreFormat {
  phonePortrait(DeviceType.phone, 1080, 1920),
  phoneLandscape(DeviceType.phone, 1920, 1080),
  tablet7Portrait(DeviceType.tablet7, 1080, 1920),
  tablet7Landscape(DeviceType.tablet7, 1920, 1080),
  tablet10Portrait(DeviceType.tablet10, 1440, 2560),
  tablet10Landscape(DeviceType.tablet10, 2560, 1440),
  chromebook(DeviceType.chromebook, 1920, 1080);

  const StoreFormat(this.device, this.width, this.height);

  final DeviceType device;
  final int width;
  final int height;

  double get aspect => width / height;
  bool get isPortrait => height > width;

  static StoreFormat byName(String name) =>
      values.firstWhere((f) => f.name == name, orElse: () => phonePortrait);
}
