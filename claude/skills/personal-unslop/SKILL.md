---
name: personal-unslop
description: Remove "cara de IA" de um texto (PR, docs, commit, write-up). Use para /personal-unslop, com o texto em $ARGUMENTS ou o último texto escrito na conversa.
disable-model-invocation: true
---

Reescreva o texto alvo (`$ARGUMENTS`, ou o último texto que você escreveu) removendo os padrões abaixo. Preserve o significado e o tom pretendido. Mantenha o idioma original. Entregue só o texto reescrito.

- Sem gerúndio decorativo no fim da frase que não acrescenta fato ("destacando...", "garantindo...").
- Sem atribuição vaga ("especialistas acreditam"). Cite a fonte ou apague.
- Sem vocabulário de IA: crucial, fundamental, robusto, aprimorar, fomentar, panorama, essencial, testemunho de, vibrante, "mergulhar" (delve), "ecossistema" como floreio.
- Diga "é" ou "tem", não "serve como", "se destaca como", "conta com", "apresenta".
- Sem "não só X, mas também Y". Afirme o ponto.
- Não force ideias em trios.
- Um nome por coisa. Repita o nome em vez de variar sinônimos.
- Sem "de X a Y" quando X e Y não estão numa escala real.
- Sem travessão, meia-risca, hífen como travessão nem parênteses no lugar. Use ponto ou vírgula.
- Dois-pontos só antes de lista ou exemplo, nunca como conector no meio da frase.
- Não deixe em negrito todo nome próprio ou sigla.
- Sem rótulo em negrito + dois-pontos que repete a linha ("**Desempenho:** o desempenho melhorou..."). Abertura em negrito que termina em ponto e traz detalhe novo é ok.
- Títulos em sentence case.
- Sem emojis decorativos.
- Aspas retas.
- Sem frases de chatbot ("Espero ter ajudado!", "Me avise se...").
- Sem elogio ou concordância na abertura. Responda direto.
- Corte enchimento: "a fim de" vira "para"; apague "é importante notar que".
- No máximo um hedge ("pode").
- Sem conclusão genérica. Diga planos ou fatos específicos.
- Sem substantivo-metáfora abstrato: substrato, vetor, nexo, primitiva, superfície, andaime, paradigma, norte, flywheel. Use a palavra concreta.
- Diga o que faz, não como soa. Nomeie o mecanismo ou o número. Corte frase que caberia igual na doc de outro projeto.
- Uma ideia por frase. Divida a frase que obriga a reler.
- Voz ativa. Nomeie o agente, salvo se desconhecido ou irrelevante.
- Corte advérbios ou use verbo mais forte. Dê o número.
- Use a palavra simples: "usar", não "utilizar" ou "alavancar".
- Sem metáfora, aforismo, código personificado ou verbo figurado quando existe frase literal.
- Escreva frases inteiras, com artigos e verbos. Escreva setas e abreviações por extenso.
