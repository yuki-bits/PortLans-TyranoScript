# Problemas Conhecidos e Limitações — PortLans TyranoScript / NW.js

1. **Saves não gravados ao desligar no botão Power:** Como o perfil do Chromium roda em RAM (`/tmp`) para evitar travamento de `SingletonLock` em cartões FAT32/exFAT, você deve sempre sair do jogo usando **Select + Start** para o lançador `.sh` copiar `savedata/Default` de volta para o cartão SD.
2. **Estouro de memória em 1 GB de RAM (H700 / R36S):** Visual novels com muitas imagens em `1920×1080` ou áudios longos sem compressão podem fechar sozinhas por falta de RAM. Ative o **ZRAM** no Knulli/ArkOS e acompanhe os avanços em [docs/OTIMIZACOES-FUTURAS.md](docs/OTIMIZACOES-FUTURAS.md).
3. **Tela esticada em jogos não-widescreen:** O `MutationObserver` estica qualquer resolução para `640×480`. Se um jogo já for `4:3` ou tiver layout específico que fique estranho esticado, gere o port com a opção `--sem-esticar`.
