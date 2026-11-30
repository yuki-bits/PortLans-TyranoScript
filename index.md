---
title: PortLans TyranoScript 1.0
description: Wiki e automação de ports TyranoScript/HTML5 para RG35XX e R36S, direto do Termux.
---

# PortLans TyranoScript 1.0

Ferramenta e wiki aberta para gerar, a partir de **uma cópia sua**, um port nativo ARM64 de **uso pessoal** para **Anbernic RG35XX 2024 (H700) / R36S** com Knulli/ArkOS + NW.js + Westonpack — tudo pelo **Termux**, sem PC.

> Não inclui jogos, nomes de títulos específicos nem links de download. Não envie ports ao PortMaster.

## Começo rápido

```sh
pkg install -y git
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
bash instalar.sh
PortLansTyranoScript --verificar
```

1. Coloque o NW.js ARM64 em `3 - Base NWjs e Westonpack/nwjs/` (escolha da versão é sua).
2. Coloque seu APK, ZIP ou pasta em `1 - Coloque seu APK ou jogo aqui`.
3. Rode `PortLansTyranoScript "Nome do Jogo"`.
4. Copie a pasta amarela e o `.sh` de `2 - Jogos portados` para `roms/ports/` do console.

O que é **manual** (você): o projeto, o NW.js e o nome.
O que é **automático** (script): ~282 libs ARM64, casca, launcher GPU, `game.gptk`, auditoria e proteção de saves.

## A wiki

- [README completo](https://github.com/yuki-bits/PortLans-TyranoScript#readme)
- [Tutorial para leigos](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/TUTORIAL.md)
- [Como funciona, etapa por etapa](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/COMO-FUNCIONA.md)
- [Instalação no Termux](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/INSTALACAO-NO-TERMUX.md)
- [Correção automática por log](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/docs/CORRECAO-AUTOMATICA.md)
- [Compatibilidade e desempenho](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/COMPATIBILIDADE.md)
- [Bugs conhecidos](https://github.com/yuki-bits/PortLans-TyranoScript/blob/main/KNOWN_ISSUES.md)

## Teto conhecido

Em hardware de 1 GB com Xwayland em software, o resultado medido em projeto pesado foi **mediano**: média ~22 FPS, mediana ~17, pico ~57 e queda a ~1 na troca de cena. O modo headless chegou a ~44 FPS, mas sem imagem — por isso não é usado. As classes **liso / mediano / travado** e o motivo técnico estão no README.

## Baixar

[Release v1.0](https://github.com/yuki-bits/PortLans-TyranoScript/releases/tag/v1.0) · [Repositório](https://github.com/yuki-bits/PortLans-TyranoScript)

Projeto hobista de [yuki-bits](https://github.com/yuki-bits).
