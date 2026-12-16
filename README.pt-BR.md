# RetroBay Play

[English](README.md)

Um videogame retrô para a família, feito com uma **BeagleBone Black** de 2013: liga direto numa tela grande e colorida para escolher o jogo, roda consoles de 8 e 16 bits, Game Boy Advance e fliperama com controles Bluetooth, e fica numa caixa impressa em 3D com o nome na tampa.

| | |
|---|---|
| ![A tela](https://raw.githubusercontent.com/diegofaraujo/retrobay-fusion/main/docs/screenshots/home.png) | ![A caixa](case/preview-closed.png) |

## O que tem dentro

- **Debian 13** (imagem da BeagleBoard.org) rodando do cartão microSD.
- **RetroArch 1.20** compilado para a placa com o **kmsfb**, um driver de vídeo feito para este projeto: a GPU da BeagleBone não tem driver utilizável, e o OpenGL por software do Mesa ou trava a placa ou roda a 2 quadros por segundo. Por isso o kmsfb desenha com o processador direto na tela do KMS. O patch está em [`build/patches/`](build/patches/retroarch-kmsfb.patch).
- **Emuladores** (núcleos libretro) compilados com as opções do Cortex-A8/NEON e com os processadores em assembly ARM quando existem.
- **[RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion)**, a tela das crianças (no submódulo `menu/`): cartões grandes por console, favoritos, últimos jogados, capas, pareamento de controle novo e desligar pela TV. Em inglês, português do Brasil e espanhol.
- **Uma correção do HDMI** da BeagleBone Black: um overlay de device tree que dá à tela um formato de 32 bits ([`board/overlay/`](board/overlay/)).
- **Uma caixa impressa em 3D** ([`case/`](case/)), sem parafusos, com "RetroBay Play" gravado na tampa.

## O que roda

Velocidade medida na placa (60 = velocidade normal):

| Console | Quadros por segundo | Emulador |
|---|---|---|
| NES | 176 | FCEUmm |
| Super Nintendo | 119 a 145 | Snes9x 2005 |
| Mega Drive / Master System / Game Gear | 266 | PicoDrive |
| Game Boy / Color | — | Gambatte (pacote do Debian) |
| Game Boy Advance | ~500 | gpSP |
| Atari 5200 | ~450 (sem vídeo) | a5200 |
| Fliperama Capcom CPS1 / CPS2 | 67 a 90 | MAME 2003 (0.78) |
| Fliperama Neo Geo | 35 a 76 (os pesados pulam quadros) | FinalBurn Neo |
| PlayStation | alguns jogos | PCSX ReARMed |
| Nintendo 64 | não roda | — |

## Peças

- BeagleBone Black (testado na Rev A5C), 512 MB de RAM, AM335x de 1 GHz, sem GPU utilizável.
- Cartão microSD (usamos 32 GB), fonte de 5 V / 2 A com plugue redondo (positivo no centro), cabo micro-HDMI.
- Adaptador Bluetooth USB (um "CSR 4.0" com chip CSR8510 funciona direto).
- Controles Bluetooth no estilo do controle de PS4 (clones funcionam; veja as notas sobre o SSP no guia de manutenção).

## Documentação

- [Manual de uso](docs/manual-de-uso.md): para a família. Ligar, os botões, jogar, conectar um controle, desligar.
- [Guia de manutenção](docs/manutencao.md): para adultos com um computador. Acesso pelo USB, copiar jogos, recompilar e **instalar tudo do zero**.

## Organização do repositório

| Pasta | O que tem |
|---|---|
| `menu/` | [RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion), como submódulo do git |
| `board/` | Arquivos instalados na placa: ajustes do RetroArch, perfil do controle, serviços, overlay do HDMI, guia da pasta de jogos, medição de velocidade e teste do controle |
| `build/` | Ambiente de compilação no Docker, download dos códigos-fonte (versões fixas), scripts de compilação dos núcleos, do RetroArch e da tela, e o patch do kmsfb |
| `case/` | A caixa impressa em 3D: arquivos STL, prévias e o desenho em OpenSCAD |
| `homebrew/` | Um script que baixa jogos homebrew gratuitos direto dos autores, para testar sem nenhum jogo comercial |
| `scripts/` | Gravar o cartão SD e atalhos de SSH/SCP para a placa pelo USB |
| `docs/` | Manual de uso e guia de manutenção, em inglês e português |

Para baixar com o submódulo:

```bash
git clone --recurse-submodules https://github.com/diegofaraujo/retrobay-play.git
```

## Jogos

Nenhum jogo vem com o projeto. Use jogos que você tem (dos seus cartuchos e CDs originais) ou jogos distribuídos de graça pelos autores: o [`homebrew/fetch-homebrew.sh`](homebrew/) baixa 13 desses, com os [créditos e licenças](homebrew/CREDITS.md).

## Licenças

| Parte | Licença |
|---|---|
| Scripts, configurações e arquivos de compilação | [GPL-3.0-or-later](LICENSE) |
| RetroBay Fusion (`menu/`) | GPL-3.0-or-later, no repositório dela |
| Patch do kmsfb para o RetroArch | GPL-3.0-or-later (a mesma do RetroArch) |
| Overlay do HDMI (`board/overlay/`) | GPL-2.0-only (derivado do overlay da BeagleBoard.org) |
| Caixa (`case/`) | [ISC](case/LICENSE) (derivada do ShimonBox) |
| Documentação (`docs/`) | [CC BY 4.0](docs/LICENSE) |

O RetroBay Play é um projeto pessoal, sem ligação com a BeagleBoard.org, o RetroArch/libretro ou qualquer fabricante de videogame.

## Agradecimentos

À [BeagleBoard.org](https://www.beagleboard.org/) pela placa e pelas imagens do Debian, à equipe do [libretro](https://www.libretro.com/) pelo RetroArch e pelos núcleos, a Clément Bœsch pelo [ShimonBox](https://github.com/ubitux/shimonbox), aos autores da fonte SN Pro e a cada autor de homebrew listado nos [créditos](homebrew/CREDITS.md).
