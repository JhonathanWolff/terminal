---
name: personal-second-opinion
description: Segunda opinião independente de um agente novo que recebe um brief neutro e nada desta conversa. Só decide, não implementa. Use para /personal-second-opinion.
disable-model-invocation: true
---

Quero uma segunda opinião sem viés sobre esta decisão (`$ARGUMENTS`, ou a decisão em pauta na conversa). Você carrega o viés desta conversa, então não tome a decisão sozinho.

1. Escreva um brief neutro para uma única decisão. Separe "devemos?" de "como devemos?". Inclua só o necessário: fatos verificados, restrições fixas, perguntas em aberto e evidência direta suficiente para checar seu resumo. Deixe de fora opiniões, conclusões anteriores e qualquer dica da resposta desejada. Liste todas as opções com justiça, inclusive não fazer nada. Se alguém conseguir adivinhar a resposta que esperamos, reescreva.
2. Dispare UM agente `general-purpose` novo, no modelo mais capaz (esta skill já autoriza o agente: não pergunte via personal-agent-or-native). Nunca um fork nem nada que copie esta conversa. Instrua: pensar por conta própria, questionar a premissa, considerar outras opções, buscar evidência contra a própria conclusão, e **não editar nem implementar nada** (somente leitura e pesquisa). Pode levantar fatos que faltam, preferindo fontes diretas e marcando o que não conseguiu verificar. Peça: um veredito, as razões, o argumento mais forte contra, por que ele perde e o que mudaria sua opinião. "Depende" não é resposta.
3. Entregue o veredito sem alterar, mesmo que discorde de você ou de mim. Se ele se apoiar numa premissa sem suporte, corrija o brief e rode de novo com um agente novo. Nunca passe um veredito anterior ao novo agente.
