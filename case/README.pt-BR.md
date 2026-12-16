# Caixa do RetroBay Play

[English](README.md)

![Caixa fechada com o nome na tampa](preview-closed.png)

Caixa impressa em 3D para a BeagleBone Black, com **RetroBay Play** gravado na tampa e os botões POWER e RESET identificados. Sem parafusos: a tampa trava por atrito e prende a placa.

## Arquivos para imprimir

Já estão na posição certa; é só abrir no fatiador.

| Arquivo | Tamanho | O que é |
|---|---|---|
| `case-bottom.stl` | 93,2 x 61,4 x 16,8 mm | Fundo, com os pinos que seguram a placa |
| `case-lid.stl` | 93,2 x 61,4 x 9,9 mm | Tampa, impressa de cabeça para baixo |
| `case-buttons.stl` | 3 pininhos | Apertam os botões POWER, RESET e BOOT pela tampa |
| `case-lid-label.stl` | 66,6 x 18,7 x 0,6 mm | Só as letras da tampa (opcional, para a tampa em duas cores) |

**Os textos da tampa** (o nome, e POWER e RESET logo acima dos pininhos) são gravados 0,6 mm para dentro da face de cima (fonte SN Pro Black). Como a tampa é impressa de cabeça para baixo, as letras ficam na mesa e não precisam de suporte. POWER e RESET são pequenos (2,5 mm de altura): ficam mais nítidos em duas cores.

- **Uma cor:** imprima só `case-lid.stl`. Os textos aparecem em baixo-relevo.
- **Duas cores** (impressora com vários filamentos, como uma Bambu Lab com AMS): abra `case-lid.stl` e `case-lid-label.stl` juntos, aceite carregar como um objeto só com várias peças e escolha outro filamento para a peça do texto.

## Configuração sugerida

| Ajuste | Valor |
|---|---|
| Material | PETG (aguenta melhor o calor) ou PLA |
| Camada | 0,2 mm |
| Preenchimento | 20% |
| Paredes | 4 a 6 voltas ("Wall loops" no Bambu Studio; o padrão é 2), para a parede de 2,4 mm sair maciça |
| Suporte | Não precisa |
| Mesa | Cabe em qualquer impressora (menos de 10 x 7 cm) |

## Montagem

1. Encaixe a placa no fundo: os 4 pinos entram nos furos dos cantos da placa.
2. Coloque os 3 pininhos dos botões nos furos da tampa, pelo lado de dentro (a parte larga fica para dentro).
3. Feche a tampa e pressione: ela trava por atrito e prende a placa.

O conector de rede, a fonte, o USB, o HDMI e o cartão microSD ficam acessíveis pelas aberturas. Os conectores de pinos P8/P9 ficam expostos em cima.

## Versões

- **Versão 2 (atual):** paredes de 2,4 mm (eram 1,2) e fundo e tampa de 1,6 mm (eram 1,2). Em volta das aberturas de baixo da placa (micro-HDMI, microSD e mini-USB), a parede tem um rebaixo por fora e afina para 1,2 mm, para os plugues entrarem como na versão 1. O encaixe da tampa e os pinos não mudaram. Nome e os botões POWER/RESET gravados na tampa.
- **Versão 1:** paredes finas, em `v1-thin-walls/`.

## Gerar os arquivos de novo

O desenho é em OpenSCAD, na pasta `src/`. O `./build.sh` gera de novo os STL e a `preview-closed.png` dentro do Docker (Debian trixie, OpenSCAD 2021.01 e a fonte SN Pro). Os textos da tampa, com fonte, tamanho, posição e profundidade, ficam em `src/cases/bbb.scad` (`"labels"`).

## Créditos e licença

A caixa é gerada com o [ShimonBox](https://github.com/ubitux/shimonbox), de Clément Bœsch (commit c644a59, 2019-01-27), cuja caixa da BeagleBone Black já tinha sido impressa e testada pelo autor. As nossas mudanças estão em `src/case.scad` e `src/cases/bbb.scad`, marcadas com comentários "RetroBay Play".

Licença ISC: veja [LICENSE](LICENSE).
