# Compatibilidade e expectativas de desempenho

Este arquivo é sobre **categorias de projeto e hardware**, nunca sobre títulos específicos. Use o tipo de projeto (estrutura TyranoScript, quantidade de assets) ao relatar — **não coloque nomes de jogos aqui**.

## Aparelhos de referência

| Aparelho | Chip | Memória | Sistema | Situação |
|---|---|---|---|---|
| Anbernic RG35XX 2024 / Plus | H700 | 1 GB | Knulli + PortMaster + Westonpack | Referência de validação |
| Anbernic R36S | RK3326 | 1 GB | ArkOS / Knulli | Mesma classe de hardware; relatos bem-vindos |

A tela é 640×480. O NW.js usa `--force-device-scale-factor` para encaixar a resolução lógica do projeto nessa grade.

## As três classes de resultado

| Classe | Sintoma | Interpretação |
|---|---|---|
| **Liso** | Abre e navega com fluidez; save funciona | Projeto leve: poucas imagens grandes, áudio comprimido |
| **Mediano** | Abre e dá para jogar, com pausas em trocas de cena e cursor com atraso | Teto do Xwayland em software e do I/O do cartão; esperado neste hardware |
| **Travado** | Não abre, tela preta, fecha sozinho | Projeto pesado para 1 GB, áudio não convertido ou diferença de caixa em arquivos |

> Mesmo no caso **liso**, não espere 60 FPS constantes. O compositor roda em software neste aparelho; o limite é da pilha gráfica, não da versão do NW.js.

## Como adicionar um relato

Abra uma issue usando o modelo **Relato de compatibilidade** ou edite a tabela abaixo com um pull request.

Campos obrigatórios:

- **Tipo de projeto:** estrutura TyranoScript, resolução declarada, presença de `.m4a`
- **Aparelho:** modelo exato
- **Versão do sistema:** como aparece no menu
- **Versão do PortLans:** por exemplo `1.0`
- **Versão do NW.js:** a que você colocou na pasta 3
- **Resultado:** liso / mediano / travado
- **Observação:** uma linha sobre o que você viu (sem nomes de jogos)

## Tabela de relatos

| Tipo de projeto | Aparelho | Sistema | PortLans | NW.js | Resultado | Observação |
|---|---|---|---|---|---|---|
| A preencher | A preencher | A preencher | 1.0 | A preencher | A preencher | A preencher |

> A tabela começa vazia de propósito. O projeto é uma wiki: o objetivo é você aprender a observar e relatar, não receber uma lista pronta.

## Legenda

- **liso:** abre, navega e salva sem problemas visíveis.
- **mediano:** roda, mas com pausas ou atraso de entrada.
- **travado:** não inicia ou para durante o uso.
