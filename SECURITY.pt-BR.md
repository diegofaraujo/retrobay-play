# Política de segurança

[English](SECURITY.md)

O RetroBay Play é um projeto pessoal, mantido por uma pessoa. Só o commit mais recente da `main`
recebe correções: não há versões lançadas nem versões antigas para corrigir.

## Como relatar uma vulnerabilidade

Relate em particular: abra a
[aba Security](https://github.com/diegofaraujo/retrobay-play/security) e escolha
**Report a vulnerability**. Não abra uma issue pública para isso.

Problemas na tela de escolher jogos (a pasta `menu/`) são do
[RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion/security); se não tiver certeza
de onde algo se encaixa, relate aqui.

Diga o que é afetado, como reproduzir e o que um atacante consegue. Respondo assim que puder, mas
faço isso no tempo livre, então pode levar alguns dias. Quando a correção sair, o aviso é
publicado com o seu crédito, se você quiser.

## O que conta

- Os scripts de `scripts/`, `build/` e `homebrew/`, as configurações da placa em `board/` e os
  passos do guia de manutenção, quando deixam a placa ou o PC menos seguros do que deveriam: por
  exemplo, arquivos que qualquer um pode alterar, ou o `scripts/flash-sd.sh` gravando num disco
  diferente do escolhido.
- O patch do driver de vídeo kmsfb para o RetroArch (`build/patches/retroarch-kmsfb.patch`).

## O que não conta

- O RetroArch em si, os cores libretro, BlueZ, o kernel Linux, o Debian e a imagem da
  BeagleBoard.org: relate a esses projetos.
- Quem consegue tocar no console pode jogar, parear um controle, desligá-lo ou tirar o cartão
  microSD: é um videogame da família, que fica do lado da TV.
- Escolhas de Bluetooth feitas para os controles baratos funcionarem, explicadas em `board/`: o
  Secure Simple Pairing fica desligado fora da tela de parear, para os controles PS4 paralelos
  reconectarem com o botão PS, e o `JustWorksRepairing = always` deixa um controle que já foi
  pareado parear de novo sem confirmação.
