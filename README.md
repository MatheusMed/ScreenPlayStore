# VitrineShot

Transforma prints crus de um aplicativo em imagens prontas para a ficha da
Google Play. Uma única base Flutter para Web, Windows, macOS, Linux, Android e
iOS. Toda a análise (OCR, cores, região principal e frases) roda no aparelho, sem
internet.

## Requisitos

- Flutter 3.50.4 ou mais novo (Dart 3.14).
- Rust, pelo [rustup](https://rustup.rs). É opcional: sem ele, o app compila e
  usa o núcleo de imagem em Dart.
- O kit de cada plataforma, como indica `flutter doctor`.
- Linux: `clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libsecret-1-dev`.
- Windows: Visual Studio com "Desenvolvimento para desktop com C++". O componente
  ATL não é necessário.

O primeiro build de Windows e Linux baixa o ONNX Runtime.

## Executar

```sh
flutter pub get
flutter run -d windows      # ou macos, linux, chrome, <id do aparelho>
```

## Compilar

| Plataforma | Comando | Observação |
|---|---|---|
| Web | `flutter build web --wasm` | inclui a versão JavaScript para navegadores sem suporte |
| Windows | `flutter build windows` | |
| Linux | `flutter build linux` | |
| macOS | `flutter build macos` | macOS 14 ou mais novo |
| Android | `flutter build appbundle` ou `flutter build apk` | veja a assinatura abaixo |
| iOS | `flutter build ios` | iOS 16 ou mais novo; exige Mac |

**Assinatura do Android**: crie `android/key.properties` com `storeFile`,
`storePassword`, `keyAlias` e `keyPassword`. Sem esse arquivo, o app é assinado
com a chave de debug, que serve para testar, mas a Play Store recusa.

**Núcleo Rust na web**: o WebAssembly compilado fica em `web/vitrine_core/`.
Depois de alterar `rust/`, gere de novo com `sh tool/build_wasm.sh`.

## Cabeçalhos da web

Sirva `build/web` com:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: credentialless
```

Eles liberam várias threads para o Flutter e para o OCR. O app também funciona
sem eles, só que mais devagar. Para testar localmente:

```sh
flutter build web --wasm
dart run tool/serve_web.dart                  # http://localhost:8080
dart run tool/serve_web.dart --no-isolation   # sem os cabeçalhos
```

Na web, os projetos ficam guardados naquele navegador. Limpar os dados do site
apaga os projetos.

## Frases por IA em nuvem (opcional)

Desligada por padrão. Ao ligar em Configurações, o app pede consentimento e
passa a enviar uma versão reduzida de cada print, o nome, a descrição e a
categoria do app. Se a chamada falhar, valem as frases locais.

- **Android, iOS e desktop**: a chave da API da Anthropic fica no armazenamento
  seguro do sistema.
- **Web**: a chave nunca vai para o navegador. O app chama um backend seu, que
  recebe `POST` com JSON (`image` em base64 PNG, `appName`, `description`,
  `category`, `language`, `screenType`, `used`) e responde
  `{"phrases": ["...", "..."]}`. `tool/serve_web.dart` já faz isso em
  `/api/phrases` quando a variável `ANTHROPIC_API_KEY` existe. Ele escuta só na
  própria máquina; em produção, acrescente autenticação e limite de uso.

O modelo usado é o `claude-opus-5-6`, que exige retenção de dados de 30 dias na
Anthropic. Se ele recusar um pedido, a API pode responder com outro modelo Claude
(`fallbacks`).

## Testes

```sh
sh tool/check.sh                 # análise e testes, em partes simultâneas
flutter test --coverage
dart run tool/coverage.dart 85   # mínimo em domain e application
(cd rust && cargo test --release)
```

Os testes não capturam telas e criam as próprias imagens por código.

Motores reais (modelos de OCR, Rust, armazenamento seguro) dentro do app:

```sh
flutter test integration_test/engines_test.dart -d windows
```

Tempos de quadro e comparação Dart × Rust, gravados em
`build/integration_response_data.json`:

```sh
flutter drive --profile -d windows \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/performance_test.dart
```

Autoteste da web em um Chrome sem janela, com e sem os cabeçalhos:

```sh
flutter build web --wasm -t tool/web_selftest/main.dart -o build/selftest_wasm
flutter build web -t tool/web_selftest/main.dart -o build/selftest_js
dart run tool/web_selftest/run.dart build/selftest_wasm build/selftest_js
```

## Organização

```
lib/core        geometria, cores e cache, sem Flutter
lib/features    uma pasta por funcionalidade, em presentation, application,
                domain e infrastructure
  specs         regras da Google Play em um único arquivo e o validador
  document      ShotDocument, histórico e geometria
  render        paintShot, usado na prévia, na miniatura e no arquivo final
rust            núcleo de imagem (nativo e WebAssembly)
```

- Textos da interface: edite `tool/l10n.tsv` e rode `dart run tool/gen_arb.dart`.
- Modelos e banco: `dart run build_runner build` depois de alterar as classes.
- Regras da loja: `lib/features/specs/domain/play_store_specs.dart`, com a data
  da última conferência.

As escolhas técnicas, os números medidos e o que não pôde ser verificado estão em
[docs/DECISOES.md](docs/DECISOES.md).
