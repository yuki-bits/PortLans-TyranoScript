# Como funciona a correção automática

A correção automática lê o `log.txt` de um port que travou e escreve um diagnóstico com o que fazer. Ela **não mexe no seu projeto original** e **não apaga saves**. Entender isso evita erros.

---

## O que ela faz, passo a passo

1. Você copia o `log.txt` da pasta do port no console para o celular.
2. Coloca o arquivo em `5 - Correcao de jogo (coloque os logs aqui)`.
3. Rode no Termux:
   ```sh
   correcao-tyrano
   ```
4. O script lê cada `.txt` e `.log` da pasta 5 (ignora `LEIA-ME.txt`).
5. Para cada log, procura padrões conhecidos e escreve:
   ```
   6 - Correcoes prontas (pegue aqui, por jogo)/<nome-do-log>/DIAGNOSTICO.txt
   ```
6. O log original é copiado para a mesma pasta como `log_original.txt`.
7. Use `PortLansTyranoScript --aplicar-log <arquivo>` para analisar um log específico sem passar pela pasta 5.

---

## Padrões reconhecidos

| Trecho no log | Diagnóstico | Ação sugerida |
|---|---|---|
| `SingletonLock`, `ProcessSingleton` | Perfil travado no cartão | Confirme que o launcher usa `/tmp` (já é o padrão 1.0) |
| `error while loading shared libraries` | Falta uma `.so` | Coloque a ARM64 na pasta `libs/` da base e gere de novo |
| `GLIBC_... not found` | NW.js/Westonpack de base incompatível | Use binário compilado para a mesma base do sistema |
| `segmentation fault`, `SIGSEGV` | Crash do navegador | Gere sem `--esticar`, com `--escala` menor e `PORTLANS_V8_MB=192` |
| `out of memory`, `Killed`, `std::bad_alloc` | 1 GB insuficiente | Feche apps, ative ZRAM, use `--diag` |
| `Unknown GL option` | westonwrap com menos de 4 parâmetros | Gere o `.sh` de novo (padrão: `drm gl kiosk crusty_x11egl`) |
| `pixman` | Compositor em software puro | Gere o `.sh` de novo com o modo EGL |
| `falling back to sw`, `glamor ... not available` | Xwayland em software | Já é o melhor modo; compare o `[PortLans-diag]` |
| `event processing lagging behind` | CPU saturada | Limit known; veja o medidor de FPS |
| `Can't load EGL/GL library` | `LD_LIBRARY_PATH` global errado | O caminho deve ir só no `env ... nw` |
| `Function not implemented (38)` | exFAT/FAT32 sem symlink | O launcher 1.0 já usa `/tmp` |
| `ERR_FILE_NOT_FOUND`, `404` | Arquivo não encontrado | Gere de novo com `--ajustar-caixa` |
| `Uncaught`, `TypeError`, `SyntaxError` | Erro de JS do projeto ou do shim | Se citar `cordova`/`device`, o shim precisa cobrir a chamada |
| `[PortLans-diag]` | Medidor de desempenho | Últimas leituras de FPS/memória |

Se nenhum padrão for encontrado, o diagnóstico diz para enviar o log completo para análise manual.

---

## O que ela NÃO faz

- **Não tira o port da pasta 2.** O original continua em `2 - Jogos portados`.
- **Não altera seu APK nem sua cópia original.**
- **Não apaga `userdata/`.** Seus saves estão a salvo.
- **Não copia para o console sozinha.** Você lê o `DIAGNOSTICO.txt` e decide.
- **Não funciona sem o port na pasta 2?** Neste caso ela ainda analisa o log e escreve o diagnóstico — mas não há arquivos para corrigir. Guarde sempre a pasta do port.

---

## Por que manter a fonte do port

Quando você copia o port para o console, está levando **uma cópia**. O que vale como fonte é a pasta em `2 - Jogos portados` no celular. Se você apagar essa pasta, perde a referência para gerar uma versão nova com as opções certas.

---

## Como usar sem internet

A correção é **100% local**. Ela só lê arquivos que já estão no celular. Pode rodar com o celular em modo avião.

---

## Dicas

- Gere um port novo com a opção indicada no diagnóstico em vez de editar o `.sh` na mão. Assim você mantém o `trap` de save e as flags GPU corretas.
- Se um port piorar depois de uma mudança, a versão anterior continua na pasta 2 — você pode recopiar.
- Relate o resultado em [COMPATIBILIDADE.md](../COMPATIBILIDADE.md), **sem citar nomes de projetos**.
