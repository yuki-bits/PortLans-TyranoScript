# Changelog

## 1.0

- **Comando único:** `PortLansTyranoScript "Nome do Jogo"`. Você informa o nome; o script nunca inventa.
- **Entrada simplificada:** com um único item na pasta 1, o script o escolhe sozinho. Com vários, use `--entrada=caminho` ou deixe só o desejado na pasta.
- **Saída pronta:** gera a pasta amarela e o launcher `.sh` com o nome informado, já com `nwjs/` e `libs/` dentro.
- **NW.js manual:** o script não baixa nem escolhe versão. Você coloca `nwjs/` na pasta 3; o script baixa as ~282 libs automaticamente.
- **Launcher GPU definitivo:** `drm gl kiosk crusty_x11egl`, `--use-gl=egl`, sem `--disable-gpu`, `env -u DBUS_SESSION_BUS_ADDRESS`, `CRUSTY_FPS=1`, `--enable-logging=stderr`.
- **Saves preservados:** perfil do Chromium em `/tmp`, `userdata/` restaurado por trap na saída e preservado ao refazer um port.
- **Controles sem analógico:** `game.gptk` dentro da pasta do port — D-pad move o cursor, A clica, Start Enter, Select Esc.
- **Aviso de desempenho:** o port impresso no log classifica o resultado esperado em **liso / mediano / travado** e explica o limite do Xwayland em software. O teto medido em projeto pesado (média ~22 FPS, headless sem imagem) está registrado em `COMPATIBILIDADE.md` e `KNOWN_ISSUES.md`, sem nome de título.
- **Documentação wiki reestruturada:** Tutorial, Como funciona, Instalação, Correção por log, Compatibilidade, Known Issues, Roadmap, Contribuindo e Segurança.
- **Aula completa (`docs/AULA.md` e `/aula/`):** 12 capítulos que explicam pastas, etapas, bibliotecas ARM64, NW.js, launcher, controles e o dicionário dos termos técnicos, sem nome de título. O aviso final registra que a aula é viva: muda quando aparece uma rota de otimização melhor.
- **Regras do repositório:** nenhum nome de projeto específico em código, mensagens, documentação ou testes.

## Correções incorporadas antes da 1.0

- Regex de `scWidth`/`scHeight` em `Config.tjs` com `;` opcional.
- Validação de escala e de `package.json` na auditoria.
- Conversão opcional de `.m4a`/`.aac` para `.ogg` com ajuste de referências.
- Checagem de `control.txt` antes de iniciar e guardas para `pm_finish` / `pm_platform_helper`.
- Morte do `gptokeyb` no trap de saída.
- Reescrita do `cordova.js` do zero a cada port (sem medidor duplicado).
- `WESTON_MODE` configurável sem editar o corpo do launcher.
