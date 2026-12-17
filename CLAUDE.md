# Regras do projeto para o Claude

Blog Pingulino Aventureiro. Leia [`docs/arquitetura.md`](docs/arquitetura.md) antes de mexer no modelo de dados.

## Este repositório é público

Tudo que entra num commit fica público para sempre (inclusive no histórico). Antes de commitar:

- **Nada de segredos.** Nunca commitar `config/master.key`, `config/credentials/*.key`, `.env*`, tokens, chaves de API, dumps de banco ou cookies. Segredos de produção vão em variáveis de ambiente do Railway.
- **Nada de dados pessoais.** Sem e-mails, telefones, endereços ou nomes reais de autores, leitores, familiares ou terceiros. Em testes e seeds use `@pingulino.test` / `example.com`.
- **Nada de conteúdo real de negócio.** Rascunhos reais, roteiros, fotos, preços negociados, métricas de acesso, guias de voz reais dos autores e planos comerciais ficam no banco de produção, não no repo. Seeds e fixtures são **fictícios** (`db/seeds/exemplo.rb`).
- **Nada de lixo local.** Prints, logs, `tmp/`, `storage/` e arquivos de editor não entram.
- Na dúvida, rode o agente `portfolio-guard` antes de commitar.

## Arquitetura e código

- Monólito Rails 8 + Hotwire. Sem SPA, sem build de JS, sem gem de admin pronta: o painel é feito à mão em `app/controllers/painel`.
- Textos de interface em português do Brasil; identificadores de código em inglês.
- Enums como string (`enum :x, { a: "a" }`), com `prefix:` quando o nome colidir.
- Preço em centavos e na moeda original; câmbio manual por viagem. Nunca converter ao salvar.
- O Claude (no código e no produto) nunca publica post: publicar é ação humana no painel.
- Seeds de produção não podem criar senha padrão (ver `db/seeds.rb`).

## Como rodar e verificar

- `bin/pingo iniciar`, `bin/pingo testes`, `bin/pingo prints` (ver [`COMO-RODAR.md`](COMO-RODAR.md)).
- Antes de dizer que terminou: testes passando, `bin/rubocop` limpo e, se mexeu em tela, prints conferidos.

## Commits

- Mensagem em português, no imperativo, dizendo o que muda para quem usa.
- Commits feitos com o Claude levam o trailer `Co-Authored-By: Claude ...`. O uso de IA é parte do portfólio e não é escondido (ver [`docs/uso-de-ia.md`](docs/uso-de-ia.md)).
