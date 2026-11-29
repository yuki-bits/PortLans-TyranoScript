# Agradecimentos e Ferramentas Usadas

O **PortLans TyranoScript / NW.js** é um projeto hobista que só funciona graças ao trabalho aberto de diversas comunidades e desenvolvedores de software livre. Nenhuma dessas ferramentas é redistribuída dentro deste repositório — o script apenas gera a configuração e a "casca" de compatibilidade para integrá-las no seu aparelho:

## Runtimes, Compositor e Controles (Console Linux ARM64)
- **[PortMaster](https://portmaster.games/)** — pela infraestrutura padrão (`control.txt`, helpers de plataforma e estrutura `roms/ports/`) que permite rodar jogos Linux nativos em portáteis retro.
- **[Westonpack](https://github.com/kloptops/westonpack)** (kloptops e colaboradores) — pelo compositor Wayland/X11 leve empacotado que permite executar aplicações baseadas em Chromium/NW.js com aceleração gráfica em consoles ARM64 de 1 GB de RAM.
- **[gptokeyb](https://github.com/PortsMaster/gptokeyb)** — pelo mapeamento em tempo real dos botões físicos e analógicos do portátil para cursor e cliques de mouse (`.gptk`), essencial para visual novels.
- **[NW.js](https://nwjs.io/)** (Roger Wang e comunidade) — pela runtime Chromium + Node.js que permite executar aplicações HTML5/JavaScript nativamente em arquitetura `aarch64`.

## Sistemas e Ambiente Mobile (Sem PC)
- **[Termux](https://termux.dev/)** — pelo ambiente Linux completo no Android que torna possível extrair, configurar e gerar todo o port direto do celular ou tablet.
- **[Knulli](https://knulli.org/) / [ArkOS](https://github.com/christianhaitian/arkos)** — pelos firmwares Linux da comunidade para dispositivos Allwinner H700 (Anbernic RG35XX 2024) e RK3326 (R36S).
- **[Python 3](https://www.python.org/)**, **[Pillow](https://python-pillow.org/)** e **[FFmpeg](https://ffmpeg.org/)** — pelas ferramentas de código aberto usadas na manipulação de arquivos, redimensionamento de imagens e conversão de áudio.
- **[TyranoScript](https://tyrano.jp/)** (ShikemokuMK) — pela engine de visual novel HTML5/JS cujo funcionamento serviu de referência para os testes de compatibilidade e escala de tela.
