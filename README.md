# EcoHabits

Aplicacao web colaborativa para registrar e acompanhar habitos sustentaveis, desenvolvida com Elixir/Phoenix LiveView.

## Requisitos

- Elixir 1.15+
- Erlang/OTP 26+
- PostgreSQL 14+

## Configuracao

```bash
# Instalar dependencias
mix deps.get

# Criar e migrar o banco de dados
mix ecto.create
mix ecto.migrate

# Popular com dados de exemplo
mix run priv/repo/seeds.exs

# Iniciar o servidor
mix phx.server
```

Acesse [http://localhost:4000](http://localhost:4000).

## Usuarios de teste (seeds)

| Email | Senha |
|-------|-------|
| ana@ecohabits.com | senha123456789 |
| bruno@ecohabits.com | senha123456789 |

## Modulos implementados

### Modulo A — Autenticacao e Perfil
- Registro com nome, email e senha (`mix phx.gen.auth`)
- Login/logout com sessao persistente (remember me)
- Pagina de perfil com bio editavel e pontuacao total

### Modulo B — Gestao de Habitos
- CRUD de habitos com categorias (alimentacao, transporte, energia, agua, residuos)
- Listagem com filtro por categoria
- Edicao/remocao apenas dos habitos criados pelo usuario

### Modulo C — Registro e Acompanhamento
- Check-in diario (maximo 1 por habito por dia)
- Dashboard pessoal com historico e pontuacao semanal
- Feed comunitario em tempo real via Phoenix PubSub

## Requisitos tecnicos

| ID | Implementacao |
|----|---------------|
| RT01 | Phoenix LiveView |
| RT02 | PostgreSQL + Ecto |
| RT03 | `mix phx.gen.auth` |
| RT04 | HEEx + Tailwind CSS |
| RT05 | CommunityLive com PubSub |
| RT06 | Changesets com validacoes |
| RT07 | Router com multiplas LiveViews |
