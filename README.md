# Pingulino Aventureiro · blog

Blog de viagens da marca Pingulino Aventureiro, feito para ser **útil**: roteiro dia a dia, o que deu e o que não deu certo, preços na moeda original com a cotação do dia da viagem, e localização precisa de cada lugar.

Também é um projeto de portfólio de **desenvolvimento com IA**: o código é escrito em par com o [Claude Code](https://claude.com/claude-code), e os posts nascem como rascunhos do Claude, revisados e publicados por pessoas. Veja [como a IA é usada](docs/uso-de-ia.md).

## O que tem aqui

- **Painel de escrita** com editor visual (sem Markdown), salvamento automático e prévia, para autores não técnicos.
- **Página do post** com roteiro por dia, dicas por lugar e tabela prática de horários, preços e mapa.
- **Modelo de viagem**: lugares em árvore, paradas com resultado, preços com data e fonte, câmbio manual por viagem.
- **Ambiente local em uma linha** (`bin/pingo`), com testes e prints de tela automáticos.
- **Próximo passo:** um servidor MCP para o Claude dos autores criar rascunhos direto no blog.

## Stack

Rails 8.1 · Ruby 3.4 · PostgreSQL 18 · Hotwire · Tailwind v4 · Action Text com Lexxy · Solid Queue/Cache/Cable · Docker Compose para desenvolvimento · Railway (planejado).

## Rodar localmente

Precisa só do Docker:

```bash
bin/pingo iniciar
```

O passo a passo para quem não é técnico está em [`COMO-RODAR.md`](COMO-RODAR.md). Os dados locais são uma viagem **fictícia** de exemplo.

## Documentação

- [Arquitetura e modelo de dados](docs/arquitetura.md)
- [Uso de IA](docs/uso-de-ia.md)
- [Regras para o Claude neste repositório](CLAUDE.md)
- [Segurança](SECURITY.md)

## Licença

Código sob [MIT](LICENSE). Nome, personagem, logo e conteúdo do blog são reservados: veja [`MARCA.md`](MARCA.md).
