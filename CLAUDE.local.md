# Santé Admin (front) — contexto rápido

Sistema de gestão da Santé Consultórios (locação de salas e turnos para profissionais de saúde, Jatiúca, Maceió): ocupação, contratos, custos, comercial, mercado e redes sociais. Tela e conversa sempre em pt-BR.

- Front: esta pasta. Vue 3 + Vite + D3 + vue-router (hash). Repo github.com/igoralves1/sante-admin (público).
- Backend: /Users/ila/Documents/sante-BE (FastAPI + Postgres), ver o CLAUDE.local.md de lá.
- Destino do deploy: AWS ECS Fargate (dois containers, front e API, atrás de um load balancer). GitHub Pages abandonado.

## Rodar
- API: `cd ../sante-BE && docker compose up -d` (localhost:8000).
- Front: `npm run dev` → http://localhost:5188 (preview "sante-dev" no launch.json de /Users/ila/Documents/robotics-aws/.claude). `npm run build` gera `dist/`.
- O Vite repassa `/api`, `/openapi.json`, `/docs`, `/redoc` para localhost:8000 (`API_PROXY` muda). `VITE_API_URL` só se a API estiver em outro domínio.

## Como os dados funcionam
- Tudo vem do banco pela API. Não existe JSON de dados nem cópia no navegador.
- `src/lib/store.js`: `carregar()` faz GET `/api/dados` (formato do antigo sante.json) + `/api/mercado/concorrentes` e `/social`; watch profundo em `state.data` → `planejar()` (`src/lib/api.js`) gera as operações REST; GET a cada 20 s e ao focar a aba. `substituirDados()` = PUT `/api/dados` (Excel e restaurar backup).
- Contas: `src/lib/calc.js` (normalizar, receitas, custos) e `src/lib/agenda.js` (turnos, capacidade).

## Páginas (src/views) e menu (src/App.vue, rotas em src/main.js)
Inicio, Painel, Situacao (carteira de contratos), Espacos/EspacoDetalhe/EspacoForm (centros de custo + agenda), Profissionais (locatários), Estatisticas (projeções), Marketing (comercial) + Social + Estrategia, Concorrentes (mercado), Financeiro (custos e equilíbrio), Dados (base de dados: situação, Excel, backup), Diagrama, Consultas, ApiDocs.

- Diagrama (`/dados/diagrama`): tabelas arrastáveis em tela infinita (d3.zoom), posições salvas em `/api/banco/diagrama`; setas movem a tabela selecionada; popup ao passar o mouse no nome da tabela na lista (descrição, usos, relações, telas — textos vêm de `/api/banco/esquema`).
- Consultas (`/dados/consultas`): abas Perguntar (português → SQL via `/api/banco/traduzir`), Navegar e Editor SQL; grade em `src/components/GradeDados.vue`; consultas só de leitura.
- Campanha (`/marketing/campanha`): plano de 12 meses (dez/26–nov/27) para todos os profissionais de saúde. Conteúdo em `src/data/campanha.js` (público, redes com dados do Social Media Guide em docs/ + Brasil/Maceió, outros canais, indicadores, fontes); modelo de metas em `src/lib/campanha.js` (orçamento por canal → leads → contratos → ocupação; premissas em PREMISSAS). Aba "IA e automação" (`src/data/ia.js`): análise da Gojiberry (gojiberry.ai, também listada em Análise de mercado e docs/REFERENCIAS.md), sinais de intenção aplicados à Santé, 9 frentes de IA/robôs, roteiro de 90 dias. Abas sincronizadas com `?aba=`. Complementa Estrategia (`/marketing/estrategia`, recém-formados).
- Trafego (`/marketing/trafego`): plano do especialista de tráfego. Conteúdo em `src/data/trafego.js` (escopo, fundação de rastreamento, 11 mídias com ações e KPIs meta/alerta, glossário, rotina, regras, contratação); metas de verba e leads por canal mês a mês vêm de `simularPlano` em `src/lib/campanha.js`.
- Odonto (`/marketing/odontologia`): estudo (nov/2026) da sala de odontologia estética (HOF + cirurgia Tipo I da Res. CFO 286/2026), investimento ≈ R$ 70 mil. Abas: visão geral, concorrência (HOF em Maceió e aluguel de turno odontológico R$ 130–200), SWOT, recém-formados e policlínica, marketing e buzz, planejamento, finanças (cenários e simulador em `src/lib/odonto.js`), regras e exigências (licenças, CRO-AL, sala Tipo I). O usuário é dentista e pediu para NÃO incluir risco jurídico (TRF1/CFM) nas análises. Conteúdo em `src/data/odonto.js`.
- ApiDocs (`/documentacao-api`): Swagger UI (swagger-ui-dist) com `/openapi.json`.
- Ícones: `src/components/Icon.vue`. Cores e tokens: `src/style.css` (claro e escuro).

## Regras
- Nenhuma menção ao Claude/Anthropic em commits, PRs ou arquivos do repositório (este arquivo fica fora do git).
- Commit e push só quando o usuário pedir. Nunca enviar `.env` nem chaves.
- LGPD: dados dos locatários são pessoais.
- Testar no navegador depois de mudar tela.

## Pendente
- `ANTHROPIC_API_KEY` no `.env` do sante-BE para a aba Perguntar (nunca testada de verdade).
- Site antigo no GitHub Pages ainda no ar com dados velhos (desligar só com OK).
- Configuração do ECS/ALB (o Dockerfile do front já existe: nginx sem root na 8080, `docker/`, `API_UPSTREAM` opcional).
