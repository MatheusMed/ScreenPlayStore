# Decisões

## Regras da Google Play

Página oficial conferida em 28/12/2026. Diferenças em relação ao pedido:

- **Mínimo de imagens em tela grande é aviso, não erro.** Duas imagens bastam para
  publicar; quatro são recomendação para telas grandes.
- **Lado máximo de 3840 px.** A página cita 7680 px para telas grandes em um trecho
  e 3840 px em outro. O app usa o menor, aceito nos dois.
- **Proporção**: o lado maior não passa de 2,3 vezes o menor.

## Pacotes trocados

| Pedido | Usado | Motivo |
|---|---|---|
| `flutter_rust_bridge` | interface C própria, com `dart:ffi` e Web Worker | na web ele exige Rust nightly e memória compartilhada, que depende dos cabeçalhos COOP/COEP; o app precisa funcionar sem eles |
| `flutter_onnxruntime` na web | chamada direta ao ONNX Runtime Web | o plugin falha na compilação em WebAssembly e não acha os modelos na web; continua em uso no nativo |
| `gal` em todas | só Android e iOS | não tem suporte a Linux e web |

`desktop_drop` e `flutter_onnxruntime` ainda aplicam o plugin Kotlin antigo. O
build do Android funciona, mas o Flutter avisa que versões futuras vão recusar.

## Arquitetura

- **Núcleo Rust**: compilado pelo `hook/build.dart` junto com o app. Sem Rust na
  máquina, ou se uma chamada falhar, a versão em Dart assume.
- **Windows sem ATL**: o `flutter_secure_storage` inclui `<atlstr.h>` só por dois
  conversores de texto. `windows/compat/atlstr.h` os fornece.
- **Prints nunca esticam**: a camada guarda centro e largura; a altura vem da
  proporção do original.
- **Desfoque faz parte do print**: é pintado junto com ele. Zoom e troca de ordem
  não revelam a área sensível.
- **Aparelho cortado na borda** é um modelo permitido. Textos e região principal
  ficam sempre dentro da imagem.
- **Fundo sempre opaco**: a transparência é composta no próprio renderizador, e a
  prévia fica igual ao arquivo.
- **Arraste**: move a camada já pintada; o documento muda ao soltar. Um gesto ou
  controle deslizante gera um único passo de desfazer.
- **JPEG**: qualidade 95, reduzida até 80 se passar de 8 MB, sem subamostragem de
  cor, para o texto não borrar.
- **IA em nuvem**: não há SDK oficial da Anthropic em Dart, por isso o app usa HTTP
  direto. O modelo `claude-opus-5-6` exige retenção de dados de 30 dias.

## OCR

PP-OCRv5 (detector móvel e reconhecedor latino), licença Apache 2.0. Dentro do app
Windows e no Chrome, leu "Saldo disponível" e "Transações" sem erro. No Windows
também leu "Últimas transações", "Configurações" e "Cartão de crédito". São telas
desenhadas por código; prints reais com letras pequenas ou fotos podem ter erros.

## Desempenho

Medido em 28/12/2026, em modo profile, no Windows 11, Ryzen 7 5700G, GeForce RTX
5060 e 16 GB. Build + raster por quadro; dados completos em
[desempenho-windows.json](desempenho-windows.json).

| Cenário | Média | p90 | p99 | Pior | Acima de 16,6 ms |
|---|---|---|---|---|---|
| Processar 8 prints (3,3 s no total) | 2,1 ms | 4,7 | 10,5 | 15,2 | 0 |
| Rolar a grade | 1,4 ms | 2,5 | 2,8 | 3,0 | 0 |
| Arrastar | 3,2 ms | 3,3 | 7,1 | 7,3 | 0 |
| Inclinar | 3,8 ms | 6,4 | 7,1 | 9,2 | 0 |
| Zoom | 3,2 ms | 5,4 | 6,2 | 6,7 | 0 |

Este computador é mais rápido que um notebook comum. **A meta de 60 fps não foi
medida em celular, em notebook comum nem no navegador.**

### Dart × Rust

Mediana de 9 execuções no mesmo computador, incluindo a cópia dos dados.

| Operação | Dart | Rust | Ganho |
|---|---|---|---|
| Reduzir 1080 × 1920 | 8,9 ms | 7,1 ms | 1,2× |
| Paleta | 1,8 ms | 0,8 ms | 2,2× |
| Bordas | 2,9 ms | 2,1 ms | 1,4× |
| Componentes | 0,8 ms | 0,4 ms | 2,0× |
| Caixas de texto | 13,4 ms | 4,8 ms | 2,8× |
| Tensor do OCR | 21,4 ms | 18,1 ms | 1,2× |
| PNG RGB | 139,8 ms | 47,6 ms | 2,9× |
| JPEG | 87,7 ms | 36,2 ms | 2,4× |

O Rust ficou em todas. Na web, reduzir e calcular a paleta levam quase o mesmo
tempo nas duas versões, mas o Rust roda em um worker e libera a interface.

### Web

`tool/web_selftest` abre o app real em um Chrome sem janela, processa dois prints,
gera miniatura, exporta e reabre o projeto. Passou nas quatro combinações:
WebAssembly e JavaScript, com e sem COOP/COEP. A versão WebAssembly processou os
dois prints em 1,5 s com os cabeçalhos e em 2,1 s sem eles.

Durante o OCR a interface web ainda tem **pausas de até 170 ms** nesse ambiente, que
desenha sem placa de vídeo. O modelo e o Rust já rodam em workers; a causa das
pausas restantes não foi isolada.

## O que foi verificado

| Item | Situação |
|---|---|
| Windows | build de release; motores reais e desempenho executados no app |
| Web (WebAssembly e JavaScript) | build e autoteste no Chrome; Firefox e Safari não testados |
| Android | build de release do APK; **não executado em aparelho ou emulador** |
| Linux, macOS e iOS | **não compilados nem executados**: exigem outro sistema; a primeira execução do CI parou antes dos builds, por falta do `clippy`, já corrigida |
| Galeria, compartilhamento e janelas de arquivos do sistema | testados só com substitutos nos testes |
| IA em nuvem | testada com respostas simuladas; **nenhuma chamada real foi feita** |
| 60 fps em celular e notebook comum | **não medido** |
