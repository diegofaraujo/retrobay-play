# Como contribuir com o RetroBay Play

[English](CONTRIBUTING.md)

Obrigado por querer ajudar! O RetroBay Play é um projeto pequeno, mantido no tempo livre, então
uma mudança curta e focada é a mais fácil de aceitar. Issues e pull requests podem ser escritos em
português ou em inglês.

Ao participar, você concorda em seguir o [código de conduta](CODE_OF_CONDUCT.pt-BR.md). Problemas
de segurança seguem a [política de segurança](SECURITY.pt-BR.md), não issues públicas.

## Onde cada coisa fica

- A tela de escolher jogos (a pasta `menu/`) é o [RetroBay Fusion](https://github.com/diegofaraujo/retrobay-fusion),
  num repositório próprio: mande as mudanças do menu para lá.
- Todo o resto fica aqui: a caixa, os arquivos da placa, os scripts de compilação e a
  documentação.
- Para um bug, abra uma issue com os passos para ele acontecer. Para uma função nova ou uma
  mudança maior, abra uma issue antes, para a gente combinar antes de você gastar tempo nela.

## Testar

Diga no pull request o que você testou e como.

- **Arquivos da placa e scripts:** se puder, teste numa BeagleBone Black com um cartão novo,
  seguindo o [guia de manutenção](docs/manutencao.md). As compilações rodam no Docker (veja
  "Recompilar" no guia), então não precisa instalar mais nada no PC.
- **Caixa:** altere o código OpenSCAD em `case/src/` e rode `case/build.sh`, que gera de novo os
  arquivos STL e as prévias no Docker. Faça commit só dos STL das peças que você quis mudar: as
  outras saem com a mesma forma, mas numa ordem diferente, o que só deixa a mudança maior. Se você
  imprimiu, uma foto ajuda muito.

## Documentação

O README e os documentos de `docs/` existem em inglês e em português:

| English | Português |
|---|---|
| `README.md` | `README.pt-BR.md` |
| `docs/user-manual.md` | `docs/manual-de-uso.md` |
| `docs/maintenance.md` | `docs/manutencao.md` |

Atualize os dois quando puder; se você não escreve em português, diga isso no pull request e a
tradução é feita depois. O manual de uso é lido por famílias, então deixe ele sem palavras
técnicas.

## Commits e pull requests

- Mensagens de commit em inglês, com uma primeira linha curta dizendo o que mudou.
- Um assunto por pull request.
- Scripts novos começam com `# SPDX-License-Identifier: GPL-3.0-or-later` depois da linha `#!`.
- Nunca adicione nem coloque links para ROMs de jogos, arquivos de BIOS ou outros jogos com
  direitos autorais, nem em imagens de tela ou arquivos de teste. O script de homebrew só baixa
  jogos gratuitos dos próprios autores.

## Licença

Cada parte mantém a sua licença (veja [Licenças](README.pt-BR.md#licenças)): scripts e
configurações GPL-3.0-or-later, caixa ISC, documentação CC BY 4.0, overlay de HDMI GPL-2.0-only.
Ao enviar uma contribuição, você concorda que ela seja publicada sob a licença da parte que ela
altera.
