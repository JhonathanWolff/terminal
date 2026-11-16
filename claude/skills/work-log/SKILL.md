---
name: work-log
description: resume em bullets o que foi feito na sessão e grava no diário de trabalho (ano/mês/semana/dia)
disable-model-invocation: true
---

Registre de forma resumida o que foi feito nesta sessão no diário do dia.

## Local

Raiz: `/mnt/c/Users/JhonathanWolff/Documents/work_notes/diario`

Arquivo: `<raiz>/<ano>/<Mês>/<Semana>/<YYYY-MM-DD>.md`

- Ano: `2026`
- Mês: nome em português (`Janeiro`, `Fevereiro`, `Marco`...). Rode `ls` em `<raiz>/<ano>` e reuse a pasta existente (grafia varia: `Marco`/`Março`, `junho`/`Junho`). Só crie se não existir.
- Semana: semanas começam na segunda; Semana 1 = a que contém o primeiro dia útil do mês (ex.: 1º numa domingo → a semana seguinte é a 1). Rode `ls` no mês e reuse a grafia existente (`Week 2` ou `Week1`; se o mês usa `Week1`, siga). Se o mês só tem `Week 2..`, use `Week N`.
- Dia: data de hoje (`date +%F`).

## Passos

1. Descubra o caminho com `date` e `ls`; crie pastas faltantes com `mkdir -p`.
2. Se o arquivo do dia existe, **leia antes** e acrescente; não apague o que já está lá (nem reordene).
3. Resuma o que foi feito na conversa. Se for pouco claro, olhe `git log`/`git status` do repo atual.
4. Grave no formato abaixo e informe o caminho do arquivo.

## Formato

Bullets curtos, agrupados por projeto/cliente/tema. Sub-itens com TAB. Sem título, sem data no corpo, sem prosa.

```
* Openx
	* Troca relatorio de truview
	* Reprocessamento de contas

* LATAM
	* fix cors no stagging
```

## Regras

- Frases curtas, estilo anotação; sem explicação longa.
- Um bloco por projeto; se o projeto já tem bloco no arquivo, acrescente nele.
- Itens marcados com `x - ` no arquivo são pendências concluídas: preserve.
- Escreva em português.
