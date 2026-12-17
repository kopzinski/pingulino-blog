# Como rodar o blog do Pingulino no seu computador

Você não precisa instalar Ruby, banco de dados nem nada técnico. Só o Docker.

## Uma vez só: preparar o computador

1. Instale o **Docker Desktop**: https://www.docker.com/products/docker-desktop/
2. Abra o Docker Desktop e espere ele dizer que está rodando.
3. Baixe o projeto (peça o link a quem cuida do código) e abra a pasta dele no **Terminal**.
   No Mac: abra o Terminal, digite `cd ` (com espaço), arraste a pasta do projeto para a janela e aperte Enter.

## Todo dia

Com o Docker Desktop aberto, no Terminal, dentro da pasta do projeto:

```bash
bin/pingo start
```

Na primeira vez demora alguns minutos. Quando terminar, o painel abre sozinho no navegador:

- Blog: http://localhost:3000
- Painel: http://localhost:3000/painel
- Login: `admin@pingulino.test`, senha `pingulino-dev`

Esses dados são só do seu computador. Nada do que você fizer aqui aparece no blog de verdade.

Para desligar:

```bash
bin/pingo stop
```

## Outros comandos

| Comando | Para que serve |
|---|---|
| `bin/pingo status` | Mostra se o blog está rodando |
| `bin/pingo screenshots` | Tira prints das telas principais, no computador e no celular, e abre a pasta `tmp/screenshots` |
| `bin/pingo screenshots /painel /posts/meu-post` | Tira prints só das páginas indicadas |
| `bin/pingo test` | Roda os testes automáticos |
| `bin/pingo logs` | Mostra o que o servidor está fazendo (Ctrl+C para sair) |
| `bin/pingo reset` | Apaga os dados do seu computador e volta para o post de exemplo |

## Deu problema?

- **"O Docker está instalado, mas não está aberto"**: abra o Docker Desktop e rode de novo.
- **A porta 3000 já está em uso**: rode `PINGO_PORT=3001 bin/pingo start` e use http://localhost:3001.
- **Qualquer outra coisa**: rode `bin/pingo logs`, copie as últimas linhas e mande para quem cuida do código (ou para o Claude).

## Para quem é técnico

Também dá para rodar sem Docker, com Ruby 3.4 (via mise) e Postgres 18 locais: `bin/setup` e depois `bin/dev`.
O `bin/pingo` usa `compose.yaml` e `Dockerfile.dev`; o `Dockerfile` é o da produção.
