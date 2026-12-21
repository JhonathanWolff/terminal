---
name: personal-how
description: Explica como uma parte do código funciona. Use para /personal-how <pergunta ou área>.
disable-model-invocation: true
---

Responda "como X funciona?" explorando o código. Pergunta/escopo: `$ARGUMENTS`.

Sem subagentes: explore você mesmo com Read/Grep/Glob. Se o escopo for ambíguo, declare sua interpretação e explore; o usuário redireciona se precisar. Não edite arquivos.

Escreva a explicação para um engenheiro sênior que não conhece a área: ao ler, ele deve sair com um modelo mental sólido, entendendo a arquitetura o bastante para começar a trabalhar ali com confiança. Cubra os componentes, o fluxo de ponta a ponta, as invariantes e as decisões não óbvias, citando `arquivo:linha`.
