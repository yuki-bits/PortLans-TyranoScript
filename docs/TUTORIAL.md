# Tutorial completo — PortLans TyranoScript 1.0

Este tutorial é para quem nunca programou. Siga na ordem. Cada passo diz **o que fazer**, **o que você deve ver** e **o que não fazer**.

> **Baixe sempre a versão mais recente:** [Release mais nova](https://github.com/yuki-bits/PortLans-TyranoScript/releases/latest).
> As releases antigas ficam no histórico só como registro. Não baixe delas: podem faltar correções e proteções da versão atual.
> Se você chegou aqui por um link antigo, ignore a versão antiga e use o link acima.

---

## Parte 1 — Preparar o celular (uma vez)

1. Instale o **Termux pelo F-Droid** (f-droid.org). A versão da Play Store costuma ser antiga.
2. Abra o Termux e rode:
   ```sh
   pkg update -y && pkg upgrade -y
   pkg install -y git python curl ffmpeg
   ```
   - `git`: baixa e atualiza o PortLans.
   - `python`: gera a casca e lê os arquivos do projeto.
   - `curl`: atualiza o script.
   - `ffmpeg`: converte `.m4a` para `.ogg` quando você usa `--audio-ogg`.
3. Dê permissão de armazenamento:
   ```sh
   termux-setup-storage
   ```
   Toque em **Permitir**. Sem isso, o PortLans não vê seus arquivos.

---

## Parte 2 — Instalar o PortLans

```sh
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
bash instalar.sh
PortLansTyranoScript --verificar
```

- Se preferir baixar um pacote em vez do `git clone`, use **somente** a [release mais recente](https://github.com/yuki-bits/PortLans-TyranoScript/releases/latest). Na lista de releases, escolha sempre a primeira — as antigas não têm os ajustes atuais.
- **Você deve ver:** mensagem de instalação concluída e linhas `[OK]` na verificação.
- Se algo aparecer como `[FALTA]`, o próprio comando mostra o `pkg install ...` correspondente.
- **Não faça:** não apague a pasta do repositório se quiser atualizar depois com `git pull`.

---

## Parte 3 — Colocar o NW.js (manual)

O PortLans decidiu deixar essa escolha com você. Ele **não baixa e não escolhe versão**.

1. Baixe o tar.gz oficial ARM64 em `https://dl.nwjs.io/<versao>/nwjs-<versao>-linux-arm64.tar.gz`.
2. Extraia.
3. Coloque a pasta `nwjs/` — aquela que contém o executável `nw` e a pasta `lib/` — em:
   ```
   /storage/emulated/0/PortLans-Tyrano/3 - Base NWjs e Westonpack/nwjs/
   ```
4. Rode uma vez:
   ```sh
   PortLansTyranoScript --montar-base
   ```
   Isso confere o `nw` e baixa as ~282 bibliotecas ARM64 automaticamente.

**Você deve ver:** `Base pronta: NW.js (manual) + libs (automaticas).`

> Se o `nw` não estiver lá, o script para e explica. Ele não inventa versão nem substitui o seu NW.js.

---

## Parte 4 — Gerar o port

1. Copie **seu** APK, ZIP ou pasta de projeto para:
   ```
   /storage/emulated/0/PortLans-Tyrano/1 - Coloque seu APK ou jogo aqui
   ```
2. No Termux, digite **somente** o comando com o nome que você quer:
   ```sh
   PortLansTyranoScript "Nome do Jogo"
   ```
3. As 8 etapas aparecem no log:
   1. origem
   2. limpeza
   3. casca (`package.json`, `cordova.js`, CSS)
   4. áudio (opcional)
   5. caixa (MAIÚSCULO/minúsculo)
   6. base (`nwjs/` + `libs/`)
   7. launcher e `game.gptk`
   8. auditoria
4. **Você deve ver:** `>> PRONTO` e, em `2 - Jogos portados`, a **pasta amarela** com o nome informado e o arquivo `.sh` com o mesmo nome.

### E se houver mais de um item na pasta 1?

O script avisa e lista os itens. Deixe apenas o projeto desejado na pasta 1 ou informe o caminho:

```sh
PortLansTyranoScript "Nome do Jogo" --entrada=/storage/emulated/0/PortLans-Tyrano/1\ -\ Coloque\ seu\ APK\ ou\ jogo\ aqui/meu-apk.apk
```

---

## Parte 5 — Levar para o console

1. Copie **a pasta amarela e o `.sh`** para `roms/ports/` do cartão SD (em geral `/userdata/roms/ports/`).
2. Mescle com o que já existe. **Não apague `userdata/`** — são os seus saves.
3. No Knulli, atualize a lista de jogos e abra o port pelo menu **Ports**.
4. Aguarde o carregamento — pode levar alguns segundos.
5. Para sair, aperte **Select + Start**. Isso salva o progresso de volta no cartão.

### Controles

| Botão | Ação |
|---|---|
| D-pad | Move o cursor |
| A | Clique esquerdo / avança |
| B | Clique direito |
| L1 / R1 | Clique esquerdo |
| L2 | Cursor lento |
| Start | Enter |
| Select | Esc |

O console não tem analógico: o `game.gptk` transforma a cruzinha em mouse.

---

## Parte 6 — Entender o que o script fez

Leia **[COMO-FUNCIONA.md](COMO-FUNCIONA.md)**. Em resumo:

- o APK é só um ZIP: o script pega `assets/www/`;
- o `cordova.js` finge ser o Android e dispara `deviceready`, para a tela não ficar preta;
- o `--force-device-scale-factor` encaixa a resolução do projeto na tela 640×480;
- as libs do Debian são necessárias porque o console não traz bibliotecas de navegador;
- o perfil do Chromium fica em RAM porque cartões FAT32/exFAT não suportam `SingletonLock`.

---

## Parte 7 — Se travar

1. Copie o `log.txt` da pasta do port no console para o celular.
2. Coloque em `5 - Correcao de jogo (coloque os logs aqui)`.
3. Rode:
   ```sh
   correcao-tyrano
   ```
4. Leia o resultado em `6 - Correcoes prontas (pegue aqui, por jogo)`.
5. Gere o port de novo com a opção indicada no diagnóstico.

Veja **[CORRECAO-AUTOMATICA.md](CORRECAO-AUTOMATICA.md)** para entender o que cada mensagem significa.

---

## Parte 8 — Desempenho esperado

| Classe | O que você vê | O que fazer |
|---|---|---|
| **Liso** | Abre e navega bem | Nada |
| **Mediano** | Abre, mas com pausas e cursor com atraso | Normal neste hardware; use `--diag` para medir |
| **Travado** | Não abre, tela preta ou fecha sozinho | Rode a correção por log; tente `--audio-ogg` / `--ajustar-caixa` |

O limite vem do **Xwayland em software** no H700/R36S. Trocar a versão do NW.js não transforma "mediano" em "liso".

---

## Parte 9 — Perguntas rápidas

**Preciso de PC?** Não. Tudo roda no Termux.

**Posso baixar uma release antiga?** Não. Use sempre a [mais recente](https://github.com/yuki-bits/PortLans-TyranoScript/releases/latest). As antigas ficam no histórico e não têm as correções atuais.

**O script baixa o jogo?** Não. Você fornece a sua cópia.

**O script escolhe o NW.js?** Não. Você coloca o `nwjs/` na pasta 3.

**Posso compartilhar o port?** Não. Ele é para o seu aparelho, a partir da sua cópia.

**Por que o cursor atrasa?** Porque o console não tem analógico e o Xwayland roda em software. Ajuste `dpad_mouse_step` no `game.gptk` se quiser mudar a velocidade.

**Por que faixas pretas?** A resolução lógica do projeto não é 4:3. Use `--sem-esticar` se preferir manter a proporção original.
