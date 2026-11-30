---
layout: default
title: Aula — Como um port é feito
permalink: /aula/
description: "Aula completa e sem nome de jogo. Pastas, etapas, dicionário técnico e decisões de hardware explicadas do zero."
---

<section class="hero aula-hero" id="inicio">
  <p class="eyebrow">Aula completa · TyranoScript + NW.js</p>
  <h1>Aula<span>Como um port é feito</span></h1>
  <p class="lede">O tutorial ensina a <strong>fazer</strong>. Esta aula ensina a <strong>entender</strong>. Aqui cada pasta, cada
  biblioteca, cada flag de vídeo e cada termo técnico é explicado do zero — para você de fato aprender como um port
  nasce, e não só decorar um comando.</p>
  <div class="actions">
    <a class="btn btn-primary" href="#capitulos">Ver os 12 capítulos</a>
    <a class="btn btn-ghost" href="{{ site.github.repository_url }}/blob/main/docs/AULA.md">Abrir no GitHub <span aria-hidden="true">↗</span></a>
  </div>
  <p class="hero-meta">12 capítulos · <span>dicionário técnico completo</span> · 8 etapas comentadas · sem nome de jogo</p>
</section>

<section class="section" id="capitulos">
  <div class="section-head"><span class="idx">01</span><h2>O caminho da aula</h2></div>
  <p>Leia em ordem. Cada capítulo responde uma pergunta que aparece na prática quando você gera um port.</p>
  <div class="toc-grid">
    <a class="toc-item" href="#aula-1"><span class="toc-no">01</span><span>O que é um port, afinal</span></a>
    <a class="toc-item" href="#aula-2"><span class="toc-no">02</span><span>As três camadas de um port</span></a>
    <a class="toc-item" href="#aula-3"><span class="toc-no">03</span><span>O mapa de pastas, uma a uma</span></a>
    <a class="toc-item" href="#aula-4"><span class="toc-no">04</span><span>A montagem, passo a passo</span></a>
    <a class="toc-item" href="#aula-5"><span class="toc-no">05</span><span>Por que as bibliotecas ARM64</span></a>
    <a class="toc-item" href="#aula-6"><span class="toc-no">06</span><span>NW.js manual, resto automático</span></a>
    <a class="toc-item" href="#aula-7"><span class="toc-no">07</span><span>Como o launcher pensa</span></a>
    <a class="toc-item" href="#aula-8"><span class="toc-no">08</span><span>Controles e <code>game.gptk</code></span></a>
    <a class="toc-item" href="#aula-9"><span class="toc-no">09</span><span>Para que tipo de projeto serve</span></a>
    <a class="toc-item" href="#aula-10"><span class="toc-no">10</span><span>Como ler um log como um técnico</span></a>
    <a class="toc-item" href="#aula-11"><span class="toc-no">11</span><span>Dicionário dos termos técnicos</span></a>
    <a class="toc-item" href="#aula-12"><span class="toc-no">12</span><span>Exercícios para fixar</span></a>
  </div>
</section>

<section class="section">
  <div class="section-head"><span class="idx">02</span><h2>A linha do tempo da montagem</h2></div>
  <p>Oito etapas. Cada uma aparece no log como <code>[n/8]</code> — ler o log é ler a história do port.</p>
  <div class="timeline">
    <div class="tl-step"><span class="tl-no">1</span><div><h3>Origem</h3><p>Abrir APK/ZIP ou achar a raiz <code>index.html</code> + <code>tyrano/</code>. Nada é descriptografado.</p></div></div>
    <div class="tl-step"><span class="tl-no">2</span><div><h3>Limpeza</h3><p>Tirar sobras de Windows/Android sem renomear arquivos do projeto.</p></div></div>
    <div class="tl-step"><span class="tl-no">3</span><div><h3>Casca</h3><p>Escrever <code>cordova.js</code> (shim de <code>deviceready</code>), <code>package.json</code> e o CSS de enquadramento.</p></div></div>
    <div class="tl-step"><span class="tl-no">4</span><div><h3>Áudio</h3><p>Opcional: converter <code>.m4a</code> para <code>.ogg</code> com <code>ffmpeg</code>.</p></div></div>
    <div class="tl-step"><span class="tl-no">5</span><div><h3>Caixa</h3><p>Opcional: acertar MAIÚSCULO/minúsculo para cartões exFAT/FAT32.</p></div></div>
    <div class="tl-step"><span class="tl-no">6</span><div><h3>Base</h3><p>Conferir o <code>nwjs/</code> seu e baixar ~282 libs ARM64 com symlinks resolvidos.</p></div></div>
    <div class="tl-step"><span class="tl-no">7</span><div><h3>Launcher</h3><p>Gerar o <code>.sh</code> com flags GPU e o <code>game.gptk</code> dentro da pasta do port.</p></div></div>
    <div class="tl-step"><span class="tl-no">8</span><div><h3>Auditoria</h3><p>Validar sintaxe, arquivos e ordem das etapas antes da cópia para o console.</p></div></div>
  </div>
</section>

<section class="section">
  <div class="section-head"><span class="idx">03</span><h2>Amostras do dicionário</h2></div>
  <p>Seis palavras que aparecem sempre. O dicionário completo está no <a href="#aula-11">capítulo 11</a>.</p>
  <div class="dict-grid">
    <div class="dict-item"><span class="dict-term">symlink</span><span class="dict-tag">Etapa 6</span><p class="dict-def">Um atalho para outro arquivo. ExFAT/FAT32 não guardam atalhos — por isso o script copia o arquivo real.</p></div>
    <div class="dict-item"><span class="dict-term">shim</span><span class="dict-tag">Etapa 3</span><p class="dict-def">Código que finge ser o que o projeto espera. O <code>cordova.js</code> é um shim de <code>deviceready</code>.</p></div>
    <div class="dict-item"><span class="dict-term">ABI</span><span class="dict-tag">Por que Bookworm</span><p class="dict-def">O contrato binário entre programa e sistema. Mesmo com ARM64 dos dois lados, uma libc diferente quebra o contrato.</p></div>
    <div class="dict-item"><span class="dict-term">trap</span><span class="dict-tag">Saves</span><p class="dict-def">Mecanismo do shell que garante uma ação ao sair, mesmo com erro. É o que devolve o perfil da RAM para o cartão.</p></div>
    <div class="dict-item"><span class="dict-term">EGL</span><span class="dict-tag">GPU</span><p class="dict-def">A ponte para falar com a placa de vídeo. <code>crusty_x11egl</code> + <code>--use-gl=egl</code> mantêm a imagem na tela.</p></div>
    <div class="dict-item"><span class="dict-term">gptokeyb</span><span class="dict-tag">Controles</span><p class="dict-def">Traduz botões do console em mouse e clique, lendo o <code>game.gptk</code> dentro da pasta do port.</p></div>
  </div>
</section>

<section class="section" id="mais">
  <div class="section-head"><span class="idx">→</span><h2>Continuar no GitHub</h2></div>
  <div class="links">
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/AULA.md"><span>Aula em Markdown</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/COMO-FUNCIONA.md"><span>Resumo das 8 etapas</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/CORRECAO-AUTOMATICA.md"><span>Correção por log</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/issues"><span>Relatar um problema</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/releases/latest"><span>Release mais recente</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.baseurl }}/"><span>Voltar ao início</span><span class="arrow">↗</span></a>
  </div>
</section>

<div class="doc-header">Aula completa — texto integral</div>

<div class="doc-body" markdown="1">

{% include_relative docs/AULA.md %}

</div>
