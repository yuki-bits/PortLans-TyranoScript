---
layout: default
title: PortLans TyranoScript
description: Wiki e automação de ports TyranoScript/HTML5 para RG35XX e R36S, direto do Termux.
---

<section class="hero" id="inicio">
  <p class="eyebrow">Wiki + automação · v1.0</p>
  <h1>PortLans<span>TyranoScript</span></h1>
  <p class="lede">A partir de <strong>uma cópia sua</strong>, gera um port nativo ARM64 de uso pessoal para <strong>RG35XX 2024 (H700)</strong> e <strong>R36S</strong> com Knulli/ArkOS + NW.js + Westonpack — direto do <strong>Termux</strong>, sem PC.</p>
  <div class="actions">
    <a class="btn btn-primary" href="{{ site.github.repository_url }}#readme">Ler a wiki <span aria-hidden="true">↗</span></a>
    <a class="btn btn-ghost" href="{{ site.github.repository_url }}/releases/tag/v1.0">Release v1.0</a>
  </div>
  <p class="hero-meta">Termux · Android · ARM64 · <span>1 GB de RAM</span> · 640×480</p>
</section>

<section class="section">
  <div class="section-head"><span class="idx">01</span><h2>Começo rápido</h2></div>
  <pre><code>pkg install -y git
git clone https://github.com/yuki-bits/PortLans-TyranoScript
cd PortLans-TyranoScript
bash instalar.sh
PortLansTyranoScript --verificar</code></pre>
  <p>Depois: coloque o NW.js ARM64 em <code>3 - Base NWjs e Westonpack/nwjs/</code>, seu APK ou pasta em <code>1 - Coloque seu APK ou jogo aqui</code> e rode <code>PortLansTyranoScript "Nome do Jogo"</code>. Copie a pasta amarela e o <code>.sh</code> para <code>roms/ports/</code> do console, mesclando e sem apagar saves.</p>
</section>

<section class="section">
  <div class="section-head"><span class="idx">02</span><h2>O que é seu, o que é do script</h2></div>
  <div class="grid">
    <div class="card">
      <span class="tag">Manual · você</span>
      <h3>Três decisões suas</h3>
      <ul>
        <li>Colocar o projeto na pasta 1</li>
        <li>Escolher e colocar o <code>nwjs/</code> na pasta 3</li>
        <li>Informar o nome no comando</li>
      </ul>
    </div>
    <div class="card">
      <span class="tag">Automático · script</span>
      <h3>Pronto para abrir de primeira</h3>
      <ul>
        <li>Baixa ~282 libs ARM64 e resolve symlinks</li>
        <li>Gera casca, launcher GPU e <code>game.gptk</code></li>
        <li>Protege saves com perfil em RAM e <code>trap</code></li>
      </ul>
    </div>
  </div>
</section>

<section class="section" id="wiki">
  <div class="section-head"><span class="idx">03</span><h2>A wiki</h2></div>
  <div class="links">
    <a class="link-item" href="{{ site.github.repository_url }}#readme"><span>README completo</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/TUTORIAL.md"><span>Tutorial para leigos</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/COMO-FUNCIONA.md"><span>Como funciona, etapa por etapa</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/INSTALACAO-NO-TERMUX.md"><span>Instalação no Termux</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/docs/CORRECAO-AUTOMATICA.md"><span>Correção automática por log</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/COMPATIBILIDADE.md"><span>Compatibilidade e desempenho</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/KNOWN_ISSUES.md"><span>Bugs conhecidos</span><span class="arrow">↗</span></a>
    <a class="link-item" href="{{ site.github.repository_url }}/blob/main/CHANGELOG.md"><span>Changelog v1.0</span><span class="arrow">↗</span></a>
  </div>
</section>

<section class="section" id="desempenho">
  <div class="section-head"><span class="idx">04</span><h2>Desempenho esperado</h2></div>
  <div class="grid three">
    <div class="card">
      <span class="badge badge-liso">Liso</span>
      <h3>Abre e navega bem</h3>
      <p>Projetos leves, poucas imagens grandes e áudio comprimido. Nada a ajustar.</p>
    </div>
    <div class="card">
      <span class="badge badge-mediano">Mediano</span>
      <h3>Roda, com pausas</h3>
      <p>Troca de cena com atraso e cursor lento. É o teto do Xwayland em software neste hardware.</p>
    </div>
    <div class="card">
      <span class="badge badge-travado">Travado</span>
      <h3>Não abre ou fecha</h3>
      <p>Assets pesados para 1 GB, áudio sem conversão ou diferença de caixa nos arquivos.</p>
    </div>
  </div>
  <div class="card" style="margin-top:16px">
    <span class="tag">Teto medido · sem nome de título</span>
    <p class="metric">RG35XX Plus · H700 · Knulli scarab · Westonpack 0.2.7.1 — média <b>~22 FPS</b>, mediana <b>~17</b>, pico <b>~57</b>, queda a <b>~1</b> ao carregar cena. Headless chegou a <b>~44 FPS</b>, mas <b>sem imagem</b>: por isso o launcher insiste no modo com GPU.</p>
  </div>
</section>

<section class="section">
  <div class="section-head"><span class="idx">05</span><h2>Regras do projeto</h2></div>
  <div class="callout">
    <span class="tag">Uso pessoal</span>
    <p>O port é para o seu aparelho, a partir da sua cópia. O repositório não inclui jogos, nomes de títulos específicos, links de download nem nada que facilite distribuição. Não envie ports ao PortMaster.</p>
  </div>
</section>
