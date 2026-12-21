---
name: personal-review-loop
description: Revisa o trabalho recém-feito, corrige os problemas claros e repete no máximo duas vezes, tudo nativo (sem agentes). Use para /personal-review-loop.
disable-model-invocation: true
---

Sem subagentes: você revisa e corrige sozinho. Nunca faça commit durante o loop.

1. Ache o diff: mudanças da working tree contra a branch base, ou os commits recentes da tarefa. Anote os arquivos.
2. Revise o diff com olhos frescos: leia o código real (não confie na sua memória de ter escrito), procure bugs de correção, casos de borda, regressões, segurança e quebra de regras do CLAUDE.md. Não edite nada nesta etapa.
3. Classifique cada achado depois de conferir no código:
   - falso positivo: descarte
   - correção clara: uma única mudança correta e óbvia
   - decisão de julgamento: mais de uma resposta razoável, ou muda escopo/interface
4. Aplique só as correções claras. Rode lint, type check e testes relevantes depois.
5. Repita 2 a 4 uma vez sobre o diff atualizado. Pare após duas rodadas, ou antes se uma rodada não achar nada.
6. Reporte:
   - o que a revisão achou e o que foi corrigido
   - o que continua aberto após duas rodadas
   - cada decisão de julgamento, com sua recomendação
   - cada checagem executada e o resultado
