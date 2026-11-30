# Instalação no Termux — guia completo

Este guia assume que você nunca usou o Termux. Cada comando é copiar e colar.

---

## 1. Instalar o Termux

- Baixe pelo **F-Droid** (f-droid.org → procure "Termux") ou pelos *releases* oficiais no GitHub.
- A versão da Play Store é antiga; prefira as outras opções.
- Abra o Termux. Aparece uma tela preta com cursor: é o terminal.

> Para colar no Termux, toque e segure na tela e escolha **Paste**.

---

## 2. Baixar o PortLans

```sh
pkg install -y git
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
```

Sem git: no site do repositório, **Code → Download ZIP**, depois:

```sh
termux-setup-storage
cp /storage/emulated/0/Download/PortLans-TyranoScript-main.zip ~/
pkg install -y unzip
unzip PortLans-TyranoScript-main.zip
cd PortLans-TyranoScript-main
```

---

## 3. Rodar o instalador

```sh
bash instalar.sh
```

O que acontece, em ordem:

1. Pede acesso ao armazenamento — toque em **Permitir**.
2. Instala `python`, `curl`, `ffmpeg`, `coreutils` e companhia.
3. Copia o script para `_sistema/` e cria o comando `PortLansTyranoScript` no `$PREFIX/bin`.
4. Cria a estrutura de pastas em `/storage/emulated/0/PortLans-Tyrano/`.
5. Rode `PortLansTyranoScript --verificar` no final.

> Nada é apagado: jogos, logs, correções e `userdata/` permanecem intactos.

---

## 4. Colocar o NW.js (uma vez, manual)

O PortLans **não escolhe versão** por você.

1. Escolha uma versão ARM64 em `https://dl.nwjs.io/`.
2. Baixe `nwjs-<versao>-linux-arm64.tar.gz` e extraia.
3. Copie a pasta `nwjs/` (com o executável `nw` e a pasta `lib/`) para:
   ```
   /storage/emulated/0/PortLans-Tyrano/3 - Base NWjs e Westonpack/nwjs/
   ```
4. Rode:
   ```sh
   PortLansTyranoScript --montar-base
   ```
   As ~282 bibliotecas ARM64 são baixadas automaticamente.

**Você deve ver:** `Base pronta: NW.js (manual) + libs (automaticas).`

Se faltar o `nw`, o script para e explica. Ele não inventa versão nem substitui o seu arquivo.

---

## 5. Conferir tudo

```sh
PortLansTyranoScript --verificar
```

Linhas `[OK]` significam que está pronto. Para cada `[FALTA]`, o comando mostra o `pkg install ...` correspondente.

---

## 6. Primeiro port

1. Coloque seu APK/ZIP/pasta em `1 - Coloque seu APK ou jogo aqui`.
2. Rode:
   ```sh
   PortLansTyranoScript "Nome do Jogo"
   ```
3. Resultado em `2 - Jogos portados`: pasta amarela + `.sh` com o mesmo nome.
4. Copie os dois para `roms/ports/` do console, mesclando e sem apagar saves.

---

## Atualizando depois

```sh
cd PortLans-TyranoScript
git pull
bash instalar.sh
```

Ou, direto do comando:

```sh
PortLansTyranoScript --atualizar
```

O atualizador baixa o script do GitHub, confere shebang/sintaxe/versão, faz backup em `_sistema/backup/` e pede confirmação antes de substituir.

Para fixar uma versão: use `PORTLANS_REF=v1.0` com `git fetch` ou aponte `PORTLANS_URL_ATUALIZACAO` para a raw da tag.

---

## Desinstalar

O PortLans não apaga seus dados automaticamente. Para remover só os comandos:

```sh
rm -f "$PREFIX/bin/PortLansTyranoScript" "$PREFIX/bin/portlans-tyrano" "$PREFIX/bin/correcao-tyrano"
```

A pasta `/storage/emulated/0/PortLans-Tyrano/` fica onde está — com jogos, logs e saves. Remova-a manualmente se quiser.
