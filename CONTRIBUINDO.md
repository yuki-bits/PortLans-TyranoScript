# Como contribuir

Obrigado por olhar o PortLans! É um projeto hobista, de leigo para leigo. Qualquer ajuda conta, inclusive uma dúvida.

## Tipos de ajuda bem-vindos

- **Relatar um problema:** abra uma issue com o modelo. Anexe o log sem dados pessoais.
- **Explicar o que ficou confuso:** se o guia não foi claro, isso é um bug de documentação. Conte onde travou.
- **Sugerir melhoria:** código, texto, organização de pastas ou segurança.
- **Testar em outro aparelho:** um relato curto ("liso / mediano / travado, aparelho X, sistema Y") já ajuda muito.
- **Corrigir código:** um pull request pequeno e explicado é o ideal.

## Regras rigorosas do repositório

- **Nenhum nome de projeto específico** em código, mensagens, documentação, testes, issues ou exemplos.
- Nada de APKs, jogos, saves, links de download de conteúdo protegido ou logs com dados pessoais.
- Não inclua binários de terceiros sem indicar origem e licença.
- O projeto é para **uso pessoal** com cópias próprias. Não aceitamos mudanças que facilitem distribuir ports.

## Antes de enviar um pull request

1. Rode `bash -n PortLansTyranoScript.sh` e `bash -n instalar.sh`.
2. Rode `bash tests/test_installer.sh`.
3. Confira com `grep -Ri` que você não introduziu nomes de projetos específicos.
4. Explique no texto o que mudou e por quê, em linguagem simples.
