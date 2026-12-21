---
name: personal-why
description: Explica por que um código é como é, a partir de commits e discussões de PR. Use para /personal-why <alvo>.
disable-model-invocation: true
---

Alvo: `$ARGUMENTS` (arquivo, função, trecho ou comportamento; se vazio, use o que está em foco na conversa).

Responda a partir do histórico, não do código atual. Sem subagentes.

1. Ache a origem: `git log -L`, `git log --follow -- <arquivo>`, `git blame` no trecho.
2. Leia a mensagem e o diff do commit que introduziu o alvo e de cada mudança relevante depois.
3. Para cada commit, busque a PR/issue ligada (`gh pr list --search <sha> --state all`, `gh pr view <n> --comments`) e leia a descrição e a discussão.
4. Se o rastro for fraco, use outras fontes: issues referenciadas, docs, ADRs, comentários no código.

**Resposta:**
- o porquê, citando o que os autores escreveram (commit, PR, autor, data)
- inferências suas, marcadas explicitamente como inferência
- o que o histórico não responde
