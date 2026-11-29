# PortLans - TyranoScript (v0.2-beta)

Ferramenta de automação via Termux (Android) para gerar ports nativos ARM64 de visual novels em TyranoScript para consoles portáteis Linux (Anbernic RG35XX 2024 / R36S rodando Knulli ou ArkOS).

> 🚨 **Aviso de Uso Pessoal:** Este projeto é destinado estritamente para uso pessoal. Ele **não distribui jogos**, não remove proteções e os ports gerados **não devem ser enviados ao catálogo oficial do PortMaster**. Utilize apenas com cópias originais dos seus jogos.

## 🚀 Quick Start (O básico para começar)
1. Instale o **Termux** no seu celular Android e clone este repositório.
2. Crie a pasta base no seu celular: `/storage/emulated/0/PortLans/`
3. Coloque o APK do seu jogo (ou a pasta extraída) na pasta `1 - Coloque seu APK aqui`.
4. Execute o script no Termux: `bash portlans-tyrano.sh`
5. Copie a pasta gerada para o cartão SD do seu console (ex: `/roms/ports/`) e divirta-se.

*(Para o tutorial completo linha por linha, veja o [TUTORIAL.md](TUTORIAL.md)).*

## 🛠️ O que ele faz?
- **Leitura Flexível:** Aceita o APK original ou a pasta extraída do jogo.
- **Conversão de Mídia:** Otimiza áudios para `.ogg` via FFmpeg e normaliza texturas.
- **Compatibilidade Mobile:** Injeta um shim próprio em `cordova.js` para emular eventos Android (como `deviceready`) que os APKs esperam, evitando tela preta.
- **Fullscreen Forçado:** Usa `MutationObserver` para garantir que a tela do jogo ocupe o console todo sem distorcer.
- **Mapeamento de Controles:** Gera os arquivos `control.txt` e `game.gptk` para o PortMaster/gptokeyb.

### ❌ O que o PortLans NÃO faz
- Não distribui jogos (você precisa da sua cópia original).
- Não roda jogos de PC nativamente (é focado em engines web/mobile).
- Não remove DRM ou criptografia de assets do jogo.
- Não envia automaticamente para o catálogo do PortMaster (isso é feito manualmente por você).

## 🧠 Por que NW.js e não PMJS?
O TyranoScript é baseado em web (HTML5/JS). O PortLans utiliza o **NW.js (linux-arm64)** como runtime, que é o ambiente "oficial" e mais compatível para essa engine. Embora o NW.js seja mais pesado em RAM que o PMJS (usado no RPG Maker), a camada de automação do PortLans aplica otimizações específicas para mitigar o consumo em consoles de 1 GB de RAM.

## ⚠️ Limitações Conhecidas
- Cada port leva a base junto (`nwjs/` + `libs/`, ~650 MB). Compartilhar a base entre ports é uma melhoria futura.
- Vídeos H.264 (`.mp4`) e áudio `.m4a` podem não tocar no NW.js padrão.
- O primeiro carregamento leva de **15 a 20 segundos** de tela preta.
- Com **1 GB de RAM**, visual novels com imagens muito pesadas podem estourar a memória (OOM).

### Como sair do jogo (IMPORTANTE)
- Aperte **Select + Start**. Assim o lançador copia os saves de volta ao cartão SD antes de fechar. Desligar no botão power pode causar perda de progresso.

## 📚 Documentação
- [Bugs conhecidos e limitações](KNOWN_ISSUES.md)
- [Compatibilidade: relatos de aparelhos e jogos](COMPATIBILIDADE.md)
- [Roadmap](ROADMAP.md)
- [Como Contribuir](CONTRIBUTING.md)

## 🏆 Créditos
- **Idealização, scripts e engenharia:** [yuki-bits](https://github.com/yuki-bits)
- **Runtime / Motor:** [NW.js](https://nwjs.io/) (linux-arm64)
- **Compositor:** [Westonpack](https://github.com/PortsMaster/PortMaster-New) (CrustyGBM / OpenGL ES)
- **Integração e Controles:** [PortMaster](https://portmaster.games/) e gptokeyb
- **Bibliotecas Linux ARM64:** Debian Bookworm (arm64)
- **Sistemas Alvo:** Knulli e ArkOS

## 📜 Licença
MIT para os scripts e a documentação do PortLans. As visual novels, o NW.js e o PortMaster pertencem aos seus respectivos autores.
