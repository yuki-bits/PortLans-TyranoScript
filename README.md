# PortLans - TyranoScript (v0.1-beta)

Ferramenta de automação via Termux (Android) para gerar ports nativos ARM64 de visual novels em TyranoScript para consoles portáteis Linux (Anbernic RG35XX 2024 / R36S rodando Knulli ou ArkOS).

> 🚨 **Aviso de Uso Pessoal:** Este projeto é destinado estritamente para uso pessoal. Ele **não distribui jogos**, não remove proteções e os ports gerados **não devem ser enviados ao catálogo oficial do PortMaster**. Utilize apenas com cópias originais dos seus jogos.

## 🚀 Quick Start (O básico para começar)
1. Instale o **Termux** no seu celular Android.
2. Clone este repositório ou baixe o script.
3. Coloque o APK do seu jogo (ou a pasta extraída) no armazenamento do celular.
4. Execute o script no Termux: `bash portlans-tyrano.sh`
5. Copie a pasta gerada para o cartão SD do seu console na pasta `/ports/` e divirta-se.

*(Para o tutorial completo linha por linha, veja o [TUTORIAL.md](TUTORIAL.md)).*

## 🛠️ Por que NW.js e não PMJS?
O TyranoScript é baseado em web (HTML5/JS). O PortLans utiliza o **NW.js (linux-arm64)** como runtime, que é o ambiente "oficial" e mais compatível para essa engine. Embora o NW.js seja mais pesado que o PMJS, a camada de automação do PortLans aplica shims (`cordova.js`) e otimizações específicas para mitigar o consumo de memória e evitar telas pretas.

## 📚 Documentação e Wiki
- [Bugs conhecidos e limitações](KNOWN_ISSUES.md)
- [Compatibilidade: relatos de aparelhos e jogos](COMPATIBILIDADE.md)
- [Agradecimentos e ferramentas usadas](AGRADECIMENTOS.md)
- [Roadmap (próximos passos)](ROADMAP.md)

*Relatos são bem-vindos: abra uma issue com **resolução/formato (APK ou pasta), aparelho, versão do Knulli, resultado e o `log.txt`**.*

### Limitações conhecidas
- Cada port leva a base junto (`nwjs/` + `libs/`, ~650 MB). Compartilhar a base entre ports é uma melhoria futura.
- Vídeos H.264 (`.mp4`) e áudio `.m4a` podem não tocar no NW.js padrão.
- O primeiro carregamento leva de **15 a 20 segundos** de tela preta.
- Com **1 GB de RAM**, visual novels com imagens muito pesadas podem estourar a memória (OOM).

### Como sair do jogo (IMPORTANTE)
- Aperte **Select + Start**. Assim o lançador copia os saves de volta ao cartão SD antes de fechar. Desligar no botão power pode causar perda de progresso.

## 🏆 Créditos
Tudo o que tornou este projeto e o funcionamento dos ports possíveis:
- **Idealização, scripts e engenharia do PortLans (`0.1-beta`)**: **[yuki-bits](https://github.com/yuki-bits)** ('yuki-sensei')
- **Runtime / Motor de execução:** [NW.js](https://nwjs.io/) (`linux-arm64`, baseado em Chromium + Node.js)
- **Compositor gráfico e câmera de vídeo:** [Westonpack](https://github.com/PortsMaster/PortMaster-New) (`weston_pkg_0.2.squashfs` com CrustyGBM / OpenGL ES no H700)
- **Integração com o console e mapeamento de controles:** [PortMaster](https://portmaster.games/) (`control.txt`, `pm_platform_helper`, `pm_finish`) e **gptokeyb** (`game.gptk` mapeando D-pad e botões para mouse e teclado)
- **Bibliotecas Linux ARM64:** [Debian Bookworm (`arm64`)](https://www.debian.org/) (~282 pacotes `.so` de NSPR, NSS, GTK-3, X11, ALSA e PulseAudio extraídos com *symlinks* resolvidos para funcionar em exFAT/FAT32)
- **Sistemas operacionais alvo:** [Knulli](https://knulli.org/) e ArkOS (portáteis Anbernic RG35XX 2024 / R36S)
- **Ambiente de build direto no Android:** [Termux](https://termux.dev/) (Bash, Python 3, `curl`, `binutils`, `tar`, `zstd`, `xz-utils` e [FFmpeg](https://ffmpeg.org/) para conversão opcional de áudio)
- **Camada de compatibilidade mobile:** Shim próprio em `cordova.js` desenvolvido no PortLans para emular o evento `deviceready` e APIs básicas de APKs TyranoScript
- **Comunidade:** Comunidade PortMaster e entusiastas de portáteis Linux ARM64 que documentam soluções para dispositivos de 1 GB de RAM.

## 📜 Licença
MIT para os scripts e a documentação do PortLans. As visual novels, o NW.js, o PortMaster e o Westonpack pertencem aos seus respectivos autores.
