# Uso de IA neste projeto

Este repositório é também um portfólio de desenvolvimento com IA. O uso de IA não é escondido: é documentado e rastreável.

## No código

- O projeto é desenvolvido em par com o [Claude Code](https://claude.com/claude-code). Uma pessoa define o que construir, revisa e aprova; o Claude propõe, escreve código, roda testes e tira prints.
- Commits feitos com ajuda do Claude levam o trailer `Co-Authored-By: Claude ... <noreply@anthropic.com>`. Dá para ver a proporção com:

  ```bash
  git log --grep "Co-Authored-By: Claude" --oneline
  ```

- As regras que o Claude segue aqui estão em [`CLAUDE.md`](../CLAUDE.md).
- Antes de cada publicação, o agente [`portfolio-guard`](../.claude/agents/portfolio-guard.md) revisa o repositório procurando segredos, dados pessoais, conteúdo de negócio e desorganização.

## No produto

- Os posts nascem como rascunhos escritos pelo Claude, na voz de cada autor (campo `Author#voice_guide`).
- Todo post guarda a origem (`origin: claude` ou `panel`).
- **A IA nunca publica.** Publicar é sempre um clique de uma pessoa no painel, depois de revisar textos, preços e horários.
- Próxima fase: um servidor MCP para o Claude de cada autor criar e editar rascunhos diretamente, com permissão só de rascunho.

## O que a IA não recebe

- Segredos (`config/master.key`, `.env`, tokens) não são lidos nem colados em conversas.
- Conteúdo real de viagens não vai para o repositório; os exemplos são fictícios (`db/seeds/exemplo.rb`).
