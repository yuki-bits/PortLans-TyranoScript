# Segurança do PortLans

O PortLans lê arquivos que você colocou no celular e escreve ports no armazenamento. Use somente cópias de projetos que você possui e baixe o projeto pelo repositório oficial.

## Modelo de confiança

- O `instalar.sh` instala o comando `PortLansTyranoScript` no Termux e valida a sintaxe Bash dos scripts antes de copiá-los.
- `PortLansTyranoScript --atualizar` baixa o script do repositório oficial, confere o shebang, a sintaxe e a versão, faz backup da versão anterior e pede confirmação antes de substituir.
- Backups ficam em `_sistema/backup/`. Ports, logs e `userdata/` nunca são apagados pelo atualizador.
- `PORTLANS_REF` permite fixar uma tag ou um commit específico em vez da branch `main`.

## Boas práticas

- Mantenha backup dos seus scripts e dos seus saves.
- Não compartilhe logs com dados pessoais, nem arquivos de projetos protegidos.
- Nunca coloque tokens, senhas ou chaves privadas em issues, logs ou arquivos do repositório.
- Teste alterações em uma cópia do projeto antes de usar no ambiente principal.

## Reportar uma vulnerabilidade

Abra uma issue privada ou entre em contato com o mantenedor pelo perfil do GitHub. Informe impacto, passos para reproduzir e, se possível, uma correção. Não publique dados pessoais nem arquivos de projetos protegidos.

O PortLans é fornecido "como está", sem garantia de compatibilidade para qualquer uso específico.
