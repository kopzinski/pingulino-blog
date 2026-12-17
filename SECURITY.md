# Segurança

## Como reportar

Achou uma vulnerabilidade? Não abra issue pública. Use o [aviso privado de segurança do GitHub](../../security/advisories/new) deste repositório. Respondemos assim que possível.

## Como o projeto se protege

- **Segredos fora do código.** `config/master.key` e `.env*` estão no `.gitignore`. Em produção, os segredos ficam em variáveis de ambiente.
- **Sem senha padrão em produção.** Os seeds só criam o usuário de exemplo em desenvolvimento. Em produção, o primeiro admin vem de `ADMIN_EMAIL` e `ADMIN_PASSWORD`.
- **Painel atrás de login**, com limite de tentativas no login e na troca de senha.
- **A IA não publica.** Rascunhos criados pelo Claude só vão ao ar com o clique de uma pessoa.
- **CI** roda Brakeman, bundler-audit, `importmap audit`, RuboCop e os testes a cada pull request. O Dependabot acompanha as dependências.
- **Revisão antes de publicar.** O agente [`portfolio-guard`](.claude/agents/portfolio-guard.md) procura segredos, dados pessoais e conteúdo de negócio no código e no histórico do git.
