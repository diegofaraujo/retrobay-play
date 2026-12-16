# Guia de manutenção do RetroBay Play

[English](maintenance.md)

Para quem cuida do videogame pelo computador: acessar a placa, copiar jogos, recompilar, instalar tudo do zero e diagnosticar problemas.

Caminhos como `scripts/` ou `build/` são relativos a este repositório no PC. Caminhos como `~/games` são na placa (usuário `beagle`).

---

## Acesso à placa

### Pelo cabo USB

O cabo mini-USB entre a placa e o PC cria uma rede só entre os dois:

| Máquina | Endereço |
|---|---|
| Placa (BeagleBone) | `192.168.7.2` |
| PC | `192.168.7.1` |

Os atalhos do projeto usam a chave `~/.ssh/beaglebone_ed25519` e guardam a chave da placa em `.known_hosts_beagle`, na raiz do repositório (`BEAGLE_HOST` e `BEAGLE_KEY` mudam isso):

```bash
scripts/bssh                                    # abre um terminal na placa (usuário beagle)
scripts/bssh 'systemctl status retrobay-fusion' # roda um comando e volta
scripts/bssh -t 'sudo ...'                      # com terminal, para comandos que pedem a senha do sudo
scripts/bscp jogo.sfc games/snes/               # copia do PC para a placa
```

A senha do usuário `beagle` é a que foi escolhida na instalação. Ela não fica guardada em nenhum arquivo do projeto e só é pedida para comandos com `sudo`.

### Internet na placa sem cabo de rede

A placa não tem Wi-Fi. Se o cabo de rede também não for usado, a internet dela pode passar pelo PC, por um túnel SSH reverso (SOCKS na porta 1080 da placa):

```bash
ssh -i ~/.ssh/beaglebone_ed25519 -o IdentitiesOnly=yes \
    -o UserKnownHostsFile=$PWD/.known_hosts_beagle -N -R 127.0.0.1:1080 beagle@192.168.7.2
```

Enquanto esse comando estiver rodando, o `apt` da placa funciona se for configurado para usar o túnel. Por exemplo, com um arquivo `/etc/apt/apt.conf.d/80proxy-tunel-pc` contendo `Acquire::http::Proxy "socks5h://127.0.0.1:1080"; Acquire::https::Proxy "socks5h://127.0.0.1:1080";`. Apague esse arquivo quando a placa tiver rede própria.

---

## Onde fica cada coisa na placa

| Caminho | O que é |
|---|---|
| `~/games/<console>/` | Jogos. A tela lê daqui. `LEIA-ME.txt` / `README.txt` têm a tabela de pastas. |
| `~/games/<console>/covers/` | Capas (PNG/JPG com o mesmo nome do jogo) |
| `~/games/{cps1,cps2,neogeo}/names.txt` | Nome de cada jogo de arcade (`arquivo<TAB>nome`) |
| `~/games/saves/`, `~/games/states/` | Saves de bateria e estados salvos (save states) |
| `~/games/bios/` | BIOS opcionais (o PS1 roda sem, mas alguns jogos precisam) |
| `~/.config/retrobay-fusion/` | Favoritos, últimos jogados e último console/jogo escolhido (`favorites.txt`, `recent.txt`, `state.txt`); idioma da tela e nome do videogame em `config.txt` (`language=pt-BR`, `name=RetroBay Play`) |
| `~/.config/retroarch/retroarch.cfg` | Configuração do RetroArch |
| `~/.config/retroarch/cores/` | Emuladores (núcleos libretro) compilados no PC |
| `~/.config/retroarch/autoconfig/` | Perfil do controle (`Wireless Controller (PS4).cfg`) |
| `/usr/local/bin/retrobay-fusion` | A tela das crianças |
| `/usr/local/bin/retroarch` | RetroArch 1.20 compilado com o driver de vídeo `kmsfb` |
| `/usr/local/share/retrobay-fusion/` | Fontes da tela, `lang/` (textos) e `retroarch-game.cfg` (ajustes do RetroArch quando aberto pela tela) |
| `/usr/local/sbin/retrobay-fusion-pair` | Script de pareamento usado pelo cartão "Controles" (roda como root) |
| `~/bin/pair-controller.sh` | Pareamento pelo terminal (`sudo ~/bin/pair-controller.sh`) |
| `/etc/systemd/system/` | Serviços (veja abaixo) |
| `/boot/uEnv.txt` | Configuração de boot (overlay do HDMI, resolução) |

---

## Serviços

| Serviço | Estado | Função |
|---|---|---|
| `retrobay-fusion.service` | ligado | Abre a tela das crianças no tty1 ao ligar. Reinicia sozinho se fechar. As linhas próprias desta placa ficam em `retrobay-fusion.service.d/retrobay-play.conf`. |
| `retroarch.service` | **desligado** (guardado) | Abre o RetroArch completo direto, sem a tela das crianças |
| `retrobay-fusion-pair.path` + `.service` | ligado | Quando a tela cria `/run/retrobay-fusion/pair`, roda o pareamento como root |
| `retrobay-fusion-poweroff.path` + `.service` | ligado | Quando a tela cria `/run/retrobay-fusion/poweroff`, desliga a placa |
| `bluetooth-ssp-off.service` | ligado | Desliga o SSP do Bluetooth no boot, para os controles reconectarem com o PS |

Os dois `.path` são a ponte entre a tela (que roda como o usuário `beagle`, sem permissão de root) e as duas únicas ações que precisam de root. A pasta `/run/retrobay-fusion` (do `beagle`) e a `/run/retrobay-fusion-state` (do root, onde o pareamento escreve o andamento) são criadas no boot por `/etc/tmpfiles.d/retrobay-fusion.conf`.

Comandos úteis:

```bash
systemctl status retrobay-fusion             # a tela está rodando?
journalctl -u retrobay-fusion -b             # mensagens da tela desde o boot
journalctl -u retrobay-fusion-pair -b        # o que aconteceu no último pareamento
sudo systemctl restart retrobay-fusion       # reinicia a tela
```

### Abrir o RetroArch completo direto, sem a tela das crianças

```bash
sudo systemctl disable --now retrobay-fusion
sudo systemctl enable --now retroarch
```

E para voltar à tela das crianças:

```bash
sudo systemctl disable --now retroarch
sudo systemctl enable --now retrobay-fusion
```

---

## Copiar jogos

Pelo PC, com a placa ligada no USB:

```bash
scripts/bscp "Jogo Novo.sfc" games/snes/
scripts/bscp capa.png "games/snes/covers/Jogo Novo.png"
```

Para muitos arquivos, `rsync` é melhor (continua de onde parou):

```bash
rsync -av --progress -e "ssh -i $HOME/.ssh/beaglebone_ed25519 -o IdentitiesOnly=yes \
  -o UserKnownHostsFile=$PWD/.known_hosts_beagle" meus-jogos/snes/ beagle@192.168.7.2:games/snes/
```

A tela relê as pastas ao voltar para a tela inicial. Não precisa reiniciar.

Também dá para tirar o cartão microSD (com a placa desligada) e copiar direto no PC: os jogos estão na partição maior, em `/home/beagle/games`.

Para testar sem nenhum jogo comercial, `homebrew/fetch-homebrew.sh meus-jogos` baixa 13 jogos homebrew gratuitos em `meus-jogos/<console>/`.

---

## Recompilar

Tudo é compilado no PC, dentro do Docker, com Debian 13 armhf (as mesmas bibliotecas da placa) e as opções do processador da placa (`-mcpu=cortex-a8 -mfpu=neon -mfloat-abi=hard`). No PC só é preciso ter Docker e git.

| Passo | Comando | Resultado |
|---|---|---|
| 1. Baixar os códigos-fonte (versões fixas; aplica o patch do kmsfb) | `build/fetch-sources.sh [nome...]` | `build/src/` |
| 2. Emuladores | `build/build-cores.sh [núcleo...]` | `build/out/*_libretro.so` |
| 3. RetroArch | `build/build-retroarch.sh` | `build/out/retroarch/retroarch` |
| 4. A tela (RetroBay Fusion) | `build/build-menu.sh` | `menu/build/armhf/retrobay-fusion` e as prévias |

As imagens Docker (`retrobay-cross:trixie`, `retrobay-cross-ra:trixie`, `retrobay-fusion-build:trixie`) são criadas na primeira vez. Os registros das compilações ficam em `build/logs/`.

### Instalar uma versão nova na placa

A tela: o `scripts/deploy-menu.sh` compila, copia pelo USB e instala na placa (programa, dados, script de pareamento, arquivos do systemd e o ajuste desta placa), e depois reinicia a tela. Ele pede a senha do `sudo` da placa.

O RetroArch e os núcleos: o `retroarch` vai para `/usr/local/bin/` (com `sudo install -m 755`), os `.so` para `~/.config/retroarch/cores/` (sem `sudo`).

### Testar a tela no PC, sem a placa

O `retrobay-fusion-preview` desenha as telas em arquivos PNG, seguindo uma lista de botões:

```bash
mkdir -p /tmp/fotos /tmp/rbf-config
RETROBAY_FUSION_GAMES=meus-jogos RETROBAY_FUSION_DATA=menu/data RETROBAY_FUSION_CONFIG=/tmp/rbf-config \
  menu/build/native/retrobay-fusion-preview /tmp/fotos right right shot:inicio ok down*5 shot:lista
```

Use `RETROBAY_FUSION_LANG=pt-BR` (ou `en`, `es`) para escolher o idioma das telas. Os passos estão no [README da RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion/blob/main/README.pt-BR.md): `up down left right ok back fav pgup pgdown home`, `nome*N` (repete), `shot:<nome>`, `wait:<ms>`, `controllers:<n>`, `pair:<estado>[:<nome>]` e `bench:<n>`.

### Idioma da tela

Os textos ficam em `menu/data/lang/` (instalados em `/usr/local/share/retrobay-fusion/lang/`): `pt-BR.txt`, `en.txt` e `es.txt`. O idioma vem, nesta ordem, de `RETROBAY_FUSION_LANG`, da linha `language=` em `~/.config/retrobay-fusion/config.txt` ou do idioma do sistema (`LANG`). Na nossa placa, `config.txt` fixa `language=pt-BR` e `name=RetroBay Play` (o nome que aparece ao ligar, no topo da tela inicial e ao desligar).

O menu do PS durante o jogo segue o mesmo idioma: a tela grava `~/.config/retrobay-fusion/retroarch-lang.cfg` com o `user_language` do RetroArch e o passa junto com o `retroarch-game.cfg`.

Para um idioma novo, veja o [README da RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion/blob/main/README.pt-BR.md).

### Medir desempenho na placa

| Variável | Onde | O que mostra |
|---|---|---|
| `RETROBAY_FUSION_STATS=1` | tela | tempo de desenho e de envio de cada quadro |
| `RETROBAY_FUSION_DEMO="right*3 ok down*40 pause*1500"` | tela | aperta botões sozinha (para medir sem controle) |
| `KMSFB_STATS=1` | RetroArch | tempo de desenho do driver e quadros por segundo |

Para medir, pare o serviço antes (`sudo systemctl stop retrobay-fusion`) e rode o programa pelo terminal. O `board/benchmark.sh` mede os emuladores (veja os comentários no começo dele).

---

## Instalar do zero

O que é preciso para montar um cartão novo (ou uma placa nova).

### 1. Gravar o cartão

1. Baixe a imagem Debian 13 da BeagleBoard.org para o AM335x (a "base", de cerca de 4 GB, `am335x-debian-13.x-base-...-armhf-...img.xz`) e o `.sha256sum` dela para a pasta `images/`.
2. `sudo scripts/flash-sd.sh` confere a imagem, lista os cartões encontrados (só discos removíveis, nunca um com partições do sistema montadas), grava no escolhido e lê de volta para conferir. `scripts/flash-sd.sh --list` só lista.
3. Antes do primeiro boot, abra a partição pequena do cartão (`BOOT`) no PC e preencha `sysconf.txt`: usuário `beagle`, a senha, o fuso (por exemplo, `America/Sao_Paulo`) e a região do Wi-Fi (por exemplo, `wifi_regdom=BR`). No primeiro boot o sistema cria o usuário e expande a partição sozinho.

### 2. Iniciar pelo cartão

Uma placa com sistema na eMMC interna só inicia pelo cartão se o botão **BOOT** (S2) ficar apertado ao ligar. Para ela sempre iniciar pelo cartão, dá para apagar o começo da eMMC uma vez, a partir do sistema rodando no cartão:

```bash
lsblk                                    # a eMMC é o disco mmcblk de ~2 GB (ou 4 GB) que NÃO é o cartão
sudo dd if=/dev/zero of=/dev/mmcblk1 bs=1M count=8   # SÓ se mmcblk1 for a eMMC: apaga o carregador de boot dela
```

Isso destrói o sistema da eMMC. Pule este passo se quiser manter aquele sistema e apenas segurar o BOOT.

### 3. Acesso SSH pelo PC

```bash
ssh-keygen -t ed25519 -f ~/.ssh/beaglebone_ed25519
ssh-copy-id -i ~/.ssh/beaglebone_ed25519 -o UserKnownHostsFile=$PWD/.known_hosts_beagle beagle@192.168.7.2
```

### 4. HDMI com formato de 32 bits

Na placa, com o `board/overlay/BB-HDMI-TDA998x-RGB-00A0.dts` copiado para lá:

```bash
sudo apt install device-tree-compiler
dtc -q -I dts -O dtb -o BB-HDMI-TDA998x-RGB-00A0.dtbo BB-HDMI-TDA998x-RGB-00A0.dts
sudo cp BB-HDMI-TDA998x-RGB-00A0.dtbo /lib/firmware/
```

Em `/boot/uEnv.txt` (guarde uma cópia do original):

```
uboot_overlay_addr4=BB-HDMI-TDA998x-RGB-00A0.dtbo
disable_uboot_overlay_video=1
cmdline=... video=HDMI-A-1:1280x720-32@60
```

Acrescente `video=HDMI-A-1:1280x720-32@60` ao fim da linha `cmdline=` que já existe. O controlador de vídeo do AM335x vai no máximo até 1280x720, mesmo que a TV ofereça 1080p.

### 5. Pacotes

```bash
sudo apt install retroarch libretro-gambatte bluez
```

O `retroarch` do Debian traz as bibliotecas de que o RetroArch do projeto precisa e os arquivos de informação dos núcleos (`/usr/share/libretro/info`); o `libretro-gambatte` é o emulador de Game Boy. O RetroArch do projeto é o que abre na tela porque fica em `/usr/local/bin`.

### 6. RetroArch e emuladores

Compile (veja [Recompilar](#recompilar)) e copie:

| Do PC | Para a placa |
|---|---|
| `build/out/retroarch/retroarch` | `/usr/local/bin/retroarch` (`sudo install -m 755`) |
| `build/out/*_libretro.so` | `~/.config/retroarch/cores/` |
| `board/retroarch.cfg` | `~/.config/retroarch/retroarch.cfg` |
| `board/autoconfig/` | `~/.config/retroarch/autoconfig/` |

### 7. Bluetooth

1. Aplique as mudanças de `board/bluetooth/main.conf.changes` em `/etc/bluetooth/main.conf`.
2. Instale o `board/bluetooth-ssp-off.service` em `/etc/systemd/system/` e rode `sudo systemctl enable bluetooth-ssp-off`.
3. Opcional: `board/pair-controller.sh` em `~/bin/`, para parear pelo terminal.

Os controles clones de PS4 pedem o canal do controle antes de a ligação ficar criptografada; com o SSP ligado, o Linux recusa e eles não reconectam ao apertar o PS. Com o SSP desligado depois do pareamento, a reconexão funciona (a ligação continua criptografada). O pareamento pela tela liga o SSP só durante o pareamento.

### 8. A tela das crianças

O `scripts/deploy-menu.sh` instala e liga a tela (veja [Instalar uma versão nova na placa](#instalar-uma-versão-nova-na-placa)). Depois, defina o idioma da tela e o nome do videogame:

```bash
mkdir -p ~/.config/retrobay-fusion
printf 'language=pt-BR\nname=RetroBay Play\n' > ~/.config/retrobay-fusion/config.txt
sudo systemctl restart retrobay-fusion
```

### 9. Jogos

Crie `~/games/` com o `board/games/LEIA-ME.txt` e o `README.txt`, e copie os jogos como em [Copiar jogos](#copiar-jogos).

---

## Limitações conhecidas

- **Relógio:** a placa não tem bateria de relógio nem internet própria, então a hora atrasa o tempo que ficou desligada. Para acertar pelo PC: `scripts/bssh -t "sudo date -u -s @$(date +%s)"`.
- **Desligar com USB no PC:** com o cabo USB do computador ligado, a placa liga de novo depois de desligar, porque o chip de energia vê a tensão do USB. Só com a fonte ela fica desligada e volta a ligar pelo botão POWER.
- **Jogos pesados:** arcade da Neo Geo (por exemplo, KOF 98) e alguns jogos de PS1 ficam no limite do processador. O FBNeo pula quadros sozinho para manter o som certo.
- **Nintendo 64 não roda:** a placa não tem placa de vídeo utilizável, e o N64 desenhado no processador não chega nem a 1 quadro por segundo.
- **Controles clones de PS4:** só reconectam com o PS por causa do ajuste do SSP. Se alguém ligar o SSP de novo (por exemplo, rodando `btmgmt ssp on` e esquecendo de desligar), eles param de reconectar até o próximo boot.
