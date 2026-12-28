# 📱 ScreenPlayStore

[![CI](https://github.com/MatheusMed/ScreenPlayStore/actions/workflows/ci.yml/badge.svg)](https://github.com/MatheusMed/ScreenPlayStore/actions/workflows/ci.yml)

**Transforme prints do seu app em imagens prontas para a Google Play.**

Você envia as capturas de tela. O ScreenPlayStore encontra a parte importante de cada
uma, escreve uma frase, monta o visual e exporta no tamanho exato que a loja pede.
Tudo pode ser editado antes de exportar.

🔒 **Funciona offline.** Seus prints não saem do aparelho, a menos que você ligue a
IA em nuvem, que é opcional.

## Como funciona

```mermaid
flowchart LR
    A[Envie os prints] --> B[Escolha o formato]
    B --> C[O app monta as imagens]
    C --> D[Revise e edite]
    D --> E[Exporte]
```

1. **Crie um projeto** com o nome do app. Descrição, categoria e cor da marca são
   opcionais e melhoram o resultado.
2. **Adicione os prints** em PNG, JPEG ou WebP e coloque na ordem da loja.
3. **Escolha o formato e o modo.** No automático, o app decide tudo. No manual, você
   parte de um modelo simples.
4. **Revise.** Toque em uma imagem para editar só ela; as outras não mudam.
5. **Exporte** os arquivos, prontos para enviar ao Play Console.

## O que ele faz

- 🔍 **Lê a tela** com OCR em português e destaca a região principal.
- ✍️ **Sugere 3 frases** curtas por imagem, em português ou inglês.
- 🎨 **Combina as cores** do print com a cor da sua marca, com contraste legível.
- 🖼️ **Varia entre 10 modelos**: aparelho inclinado, dois aparelhos, zoom no detalhe,
  panorama contínuo, escuro com brilho e outros.
- 🛠️ **Tem editor completo**: textos, fontes, molduras, fundos, setas, selos,
  alinhamento e desfazer.
- 🙈 **Protege dados pessoais**: encontra e-mail, telefone e CPF e sugere desfocar.
- ✅ **Confere as regras da loja** e avisa antes de exportar.

## Formatos

| Formato | Tamanho em pixels |
|---|---|
| Celular | 1080 × 1920 ou 1920 × 1080 |
| Tablet de 7" | 1080 × 1920 ou 1920 × 1080 |
| Tablet de 10" | 1440 × 2560 ou 2560 × 1440 |
| Chromebook | 1920 × 1080 |

Os arquivos saem em PNG sem transparência ou JPEG, com até 8 MB. As regras foram
conferidas na [página oficial](https://support.google.com/googleplay/android-developer/answer/9866151)
em 28/12/2026.

## Experimente

Ainda não há versão pronta para baixar. Para rodar, instale o
[Flutter](https://docs.flutter.dev/get-started/install) 3.50.4 ou mais novo:

```sh
git clone https://github.com/MatheusMed/ScreenPlayStore.git
cd ScreenPlayStore
flutter pub get
flutter run -d chrome     # ou windows, macos, linux, <id do celular>
```

O [Rust](https://rustup.rs) é opcional e deixa a exportação mais rápida fora do
navegador.

## Plataformas

| Plataforma | Situação |
|---|---|
| Windows | ✅ compilado e testado |
| Web | ✅ compilado e testado no Chrome |
| Android | 🟡 compila; falta testar em aparelho |
| Linux, macOS e iOS | ⚪ configurados; ainda não compilados |

## Perguntas comuns

**Ele envia as imagens para a Google Play?**
Não. Ele gera os arquivos, e você os envia pelo Play Console.

**Onde ficam meus projetos?**
No próprio aparelho. Na web, ficam naquele navegador: limpar os dados do site apaga
os projetos.

**O que muda se eu ligar a IA em nuvem?**
As frases passam a ser escritas pelo Claude, da Anthropic. O app pede consentimento e
envia uma versão reduzida de cada print e os dados do app. No aparelho, você usa a sua
própria chave; na web, é preciso um servidor seu
([como configurar](docs/DESENVOLVIMENTO.md#frases-por-ia-em-nuvem-opcional)).

## Para quem desenvolve

Feito em Flutter, com um núcleo de imagem em Rust e OCR pelo ONNX Runtime.

- [Guia de desenvolvimento](docs/DESENVOLVIMENTO.md): compilar, testar e entender as
  pastas.
- [Decisões técnicas](docs/DECISOES.md): escolhas, desempenho medido e limites
  conhecidos.

Achou um problema ou tem uma ideia? Abra uma
[issue](https://github.com/MatheusMed/ScreenPlayStore/issues).

## Licença

Este projeto ainda não tem uma licença definida. As fontes e os modelos de OCR
incluídos têm licenças próprias, em [assets/licenses](assets/licenses).

---

Projeto independente, sem vínculo com o Google. Google Play é uma marca da Google LLC.
