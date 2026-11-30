# Como o PortLans funciona (as 8 etapas)

Cada etapa aparece no log como `[n/8]`. Ler o log de um port é uma boa forma de aprender o processo — e é exatamente isso que esta wiki quer te ensinar.

---

## As 8 etapas

1. **Origem** — Se a entrada é um APK ou ZIP, o script abri o pacote (é só um ZIP) e procura `assets/www/`. Se é uma pasta, localiza a raiz do projeto (`index.html` + `tyrano/`). Nada é descriptografado.
2. **Limpeza** — Remove sobras de Windows e Android (Thumbs.db, `.DS_Store`, meta-inf de assinatura) sem mudar nomes de arquivos do projeto.
3. **Casca** — Cria `package.json` com `inject-js-end -> cordova.js`, escreve um `cordova.js` do zero (shim de `deviceready`) e um CSS que centraliza a imagem na tela.
4. **Áudio (opcional)** — Com `--audio-ogg` e `ffmpeg` instalado, converte `.m4a`/`.aac` para `.ogg` e atualiza as referências nos `.ks`.
5. **Caixa (opcional)** — Com `--ajustar-caixa`, corrige a grafia de arquivos chamados nos `.ks` que não confere com o nome real no cartão (exFAT/FAT32 não diferenciam MAIÚSCULO de minúsculo).
6. **Base** — Confere o `nwjs/` que você colocou (manual) e baixa as ~282 bibliotecas ARM64 do Debian Bookworm (automático), resolvendo symlinks para exFAT/FAT32.
7. **Launcher e controles** — Gera o `.sh` com as flags GPU que funcionam, o `game.gptk` (D-pad = mouse, A = clique) e copia tudo para dentro da pasta do port.
8. **Auditoria** — Valida a sintaxe do `.sh`, confere `nwjs/nw`, `libs/`, `package.json`, a ordem das etapas e imprime o tamanho final e o desempenho esperado.

> O script **nunca** inventa o nome do port. Ele usa exatamente o nome que você passou no comando.

---

## Por que o `cordova.js` existe

Um projeto TyranoScript de APK espera estar dentro de um app Android. Ele espera um objeto `cordova` e o evento `deviceready` para começar. No NW.js não existe isso — se a página só espera, fica preta para sempre.

O PortLans escreve um `cordova.js` pequeno que:

- define `window.cordova` com os métodos que os projetos costumam chamar;
- dispara `document.dispatchEvent(new Event("deviceready"))` logo após o carregamento;
- intercepta `pause`/`resume` para não quebrar o áudio;
- registra erros no `log.txt`.

O `package.json` liga esse arquivo com `"inject-js-end": "cordova.js"`, então ele entra depois do código do projeto, no momento certo.

> Se um projeto já trazia um `cordova.js` de outro port, o script **sobrescreve** — era exatamente isso que causava tela preta em ports antigos.

---

## Por que o perfil fica em `/tmp`

O Chromium (núcleo do NW.js) cria um `SingletonLock` usando **symlink**. Cartões FAT32 e exFAT, usados pela maioria dos consoles, **não suportam symlink**. Resultado: o navegador acha que já existe outra instância e não abre.

Então o launcher:

1. copia `userdata/` de dentro da pasta do port para `/tmp/<nome>_userdata` (RAM);
2. aponta o Chromium para lá com `--user-data-dir`;
3. ao sair, copia o perfil de volta para `userdata/` com `trap` — inclusive em caso de erro.

**Por isso você deve sair com Select + Start.** Se desligar no botão de energia, o trap não roda e o progresso pode se perder.

---

## Por que `--force-device-scale-factor`

A tela do aparelho é 640×480. Um projeto pode declarar 1280×720 ou 1920×1080 no `Config.tjs`. Em vez de mexer no código do jogo (o que quebraria referências de imagem), o launcher usa o fator de escala do Chromium:

```
escala = 640 / largura_declarada
```

Exemplo: projeto de 1280 → escala `0.5`. O Chromium desenha a página na metade do tamanho e ela cabe na tela. Se você usar `--escala=0.4` em projetos pequenos, sprites e textos ficam finos — por isso o padrão é calculado e não fixo.

---

## Por que as bibliotecas são baixadas

O NW.jslinux-arm64 é um binário de desktop. Ele espera bibliotecas do Debian (GTK, NSS, X11, EGL…). O Knulli/ArkOS não traz todas. O script baixa os `.deb` do Bookworm arm64, extrai os `.so` e monta a pasta `libs/` com os symlinks resolvidos (porque exFAT não guarda symlink).

Você escolhe o NW.js; o script resolve as dependências. Isso é o que faz o port sair **funcionando de primeira**.

---

## Por que o launch é com `crusty_x11egl`

O westonwrap.sh do Westonpack exige **4 parâmetros** antes do comando: `backend renderer shell biblioteca_gl`. O padrão antigo (`system`) fazia o compositor cair para `pixman` (software puro) e a tela ficava preta/congelada.

O launcher 1.0 usa:

```
drm gl kiosk crusty_x11egl
```

Junto com `--use-gl=egl` e **sem** `--disable-gpu`, o NW.js desenha via EGL na Mali-G31. O Xwayland ainda cai para software em alguns pontos — isso é uma limitação do compositor neste hardware, documentada em [KNOWN_ISSUES.md](../KNOWN_ISSUES.md) —, mas é o melhor modo que aparece na tela.

`env -u DBUS_SESSION_BUS_ADDRESS` remove a variável do D-Bus do Termux, que senão faz o NW.js iniciar com um aviso e perder tempo.

---

## Controles

O hardware não tem analógico. O `gptokeyb` lê o `game.gptk` que o script colocou **dentro da pasta do port** e transforma:

| Botão | Ação |
|---|---|
| D-pad | Move o cursor do mouse |
| A | Clique esquerdo (avança diálogo) |
| B | Clique direito |
| L1 / R1 | Clique esquerdo |
| L2 | Cursor lento (clique com `+`) |
| Start | Enter |
| Select | Esc |

O arquivo fica dentro da pasta do port para você ajustar a velocidade (`dpad_mouse_step`) sem precisar recriar o port.

---

## Aprendizado por logs

O modo `correcao-tyrano` lê os `log.txt` da pasta 5 e procura **padrões conhecidos** — biblioteca faltando, `SingletonLock`, `pixman`, `out of memory`, arquivo não encontrado por caixa, erro de JavaScript, etc. Para cada padrão, escreve um `DIAGNOSTICO.txt` com o que foi encontrado e qual opção usar na próxima geração. Veja [CORRECAO-AUTOMATICA.md](CORRECAO-AUTOMATICA.md).

---

## Opções avançadas na prática

| Opção | O que muda internamente |
|---|---|
| `--entrada=caminho` | Escolhe um item específico da pasta 1 |
| `--nome=Nome` | Define o nome sem depender da ordem dos argumentos |
| `--escala=0.5` | Sobrescreve o cálculo automático do `--force-device-scale-factor` |
| `--sem-esticar` | Não injeta o CSS de esticamento; mantém a proporção original |
| `--diag` | Acrescenta um medidor de FPS/memória ao `cordova.js` |
| `--audio-ogg` | Etapa 4: converte áudio com ffmpeg |
| `--ajustar-caixa` | Etapa 5: normaliza a grafia dos arquivos |
| `--montar-base` | Só executa a etapa 6 |
| `--verificar` | Checa Termux, curl, python e a base |
| `--atualizar` | Baixa o script do GitHub com backup |
