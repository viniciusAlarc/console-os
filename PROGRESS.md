# Console OS — Progresso

> Memória oficial do projeto (guardrail G5). Toda mudança de código entra aqui,
> na mesma resposta que a produziu. Mais recente no topo.

## 2026-12-29 — Base do projeto

**O que mudou:** repositório criado no padrão dos outros projetos, com o blueprint revisado, a tabela de consoles, o plano
de fases, o modelo da ficha de jogo e o processador de destino num arquivo só.
**Arquivos:** `CLAUDE.md` (regras), `docs-dev/context/01-blueprint.md`, `docs-dev/context/02-consoles.md`,
`docs-dev/a-codar/01-plano-fases.md`, `config/alvo.toml`, `jogos/_modelo/ficha.toml`, `.gitignore` (bloqueia arquivo de jogo)
**Decisões (Vinícius):** tudo mira o Mini PC com Linux; consoles anteriores ao N64 também entram.
Repositório público, para mostrar o trabalho; nada sensível entra nele.
**Testes:** ainda não há suíte; auditor de referências, leitura dos TOML e bloqueio do `.gitignore` conferidos.
**Aberto:** P1-1 (lista de favoritos) e P2-1 (só recompilação ou modelo misto).
