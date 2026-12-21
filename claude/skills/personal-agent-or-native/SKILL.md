---
name: personal-agent-or-native
description: Antes de disparar agentes ou subagentes, pergunta se o usuário quer usar agentes ou rodar nativamente
---

Antes de usar a ferramenta Agent (ou Workflow), pare e pergunte sempre que possível via AskUserQuestion (prompt interativo do Claude CLI), não em texto livre:

- Agentes (Recomendado): delegar a agentes/subagentes.
- Nativo: fazer tudo na thread principal, sem agentes.

Siga a escolha. Não dispare agente antes da resposta. Se o usuário já disse explicitamente como quer, não pergunte.
