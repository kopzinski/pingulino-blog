# Arquitetura

Blog de viagens do Pingulino Aventureiro. Monólito Rails, sem SPA, pensado para autores não técnicos e para rascunhos escritos por IA.

## Visão geral

```
Leitor ──► páginas públicas (/, /posts/:slug)          ─┐
Autor  ──► painel (/painel), editor visual Lexxy       ─┼─► Rails 8 ──► PostgreSQL
Claude ──► MCP (próxima fase) → cria e edita rascunhos ─┘          └─► Active Storage (R2 em produção)
```

| Camada | Escolha | Por quê |
|---|---|---|
| App | Rails 8.1, Ruby 3.4 | Monólito simples, um time pequeno consegue manter |
| Front | Hotwire (Turbo + Stimulus), importmap, Tailwind v4 | Sem build de JS; interações pequenas (autosave) |
| Editor | Action Text + Lexxy | Visual, sem Markdown, para autores não técnicos |
| Painel | Feito à mão em `app/controllers/painel` | Avo e afins foram descartados: difíceis para quem escreve |
| Banco | PostgreSQL 18 | `jsonb`, decimais precisos para coordenadas e câmbio |
| Jobs, cache, cable | Solid Queue / Cache / Cable | Tudo no Postgres, sem Redis |
| Hospedagem | Railway (planejado) | Deploy simples com Postgres gerenciado |
| Dev local | Docker Compose + `bin/pingo` | Uma linha para rodar, testar e tirar prints |

## Regras de domínio

- **Claude escreve, humano publica.** Post criado por IA tem `origin: claude` e nasce como rascunho. Só uma pessoa, pelo painel, muda o status para publicado.
- **Preço sempre na moeda original.** `Price` guarda centavos, moeda ISO, data em que o valor foi visto e a fonte. Nunca converter na hora de salvar.
- **Câmbio é manual e da viagem.** `ExchangeRate` pertence a uma `Trip` e registra a cotação do dia em que a viagem aconteceu (notação `1 base = rate quote`). A conversão usa a última cotação até a data do preço e pode passar pelo dólar. Cotações marcadas `reference_only` (ex.: dólar blue) aparecem, mas não convertem.
- **Lugar é preciso e reutilizável.** `Place` forma uma árvore (país → estado → região → cidade → ponto), com coordenadas extraídas do link do Google Maps, e tem `info_checked_on` para mostrar quando a ficha envelheceu.
- **Útil antes de bonito.** A página do post monta o roteiro por dia, o que deu e o que não deu certo (`Stop#outcome`), e uma tabela prática com horários, preços e mapa.
- **Métricas sem cookies.** `PostStat` e `UsefulClick` contam visitas e cliques úteis por dia, sem identificar o leitor.

## Modelo de dados

```mermaid
erDiagram
  USER ||--o{ AUTHOR_MEMBERSHIP : ""
  AUTHOR ||--o{ AUTHOR_MEMBERSHIP : ""
  AUTHOR ||--o{ POST : assina
  USER ||--o{ POST : "criou (created_by)"
  TRIP ||--o{ POST : ""
  TRIP ||--o{ ITINERARY_DAY : ""
  ITINERARY_DAY ||--o{ STOP : ""
  PLACE ||--o{ STOP : ""
  PLACE ||--o{ PLACE : "parent"
  TRIP ||--o{ EXCHANGE_RATE : ""
  TRIP ||--o{ PRICE : ""
  PLACE ||--o{ PRICE : ""
  STOP ||--o{ PRICE : ""
  POST ||--o{ TIP : ""
  PLACE ||--o{ TIP : ""
  TRIP ||--o{ PHOTO : ""
  PLACE ||--o{ PHOTO : ""
  POST ||--o{ POST_TAG : ""
  TAG ||--o{ POST_TAG : ""
  POST ||--o{ POST_STAT : ""
  POST ||--o{ USEFUL_CLICK : ""
```

`Author` é a assinatura pública (pode ser um personagem, como o Pingo); `User` é quem entra no painel. Uma pessoa pode escrever por vários autores, e um autor pode ter várias pessoas.

## Organização do código

- `app/controllers/painel/`: o painel de escrita, atrás de login.
- `app/controllers/posts_controller.rb` e `home_controller.rb`: páginas públicas, só posts visíveis.
- `app/models/concerns/sluggable.rb`: slugs estáveis (o slug de um post não muda depois de publicado).
- `app/helpers/posts_helper.rb`: formatação de preço, câmbio, período e mapa.
- `db/seeds/exemplo.rb`: viagem **fictícia** para desenvolvimento. Dados reais ficam só no banco de produção.
- `bin/pingo` e `lib/tasks/prints.rake`: ambiente local e prints de tela.

## Próximas fases

1. MCP para o Claude dos autores criar e editar rascunhos (com token por autor, sem permissão de publicar).
2. Biblioteca de fotos e CRUD de viagens, lugares, preços e cotações no painel.
3. Deploy no Railway, com segredos só em variáveis de ambiente.
