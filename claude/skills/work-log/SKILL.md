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

3 níveis, sub-itens com TAB. Sem título, sem data no corpo, sem prosa.

```
* Google (Gemini B2C)
	* GOOGLE-LQKBKAX5: region X
		* Validei tabela X region
		* Criei 01-region-twitter com diff UNKNOWN
		* Pendente: carregar historico

	* GOOGLE-RFJ98HS5: pc_country crossplan
		* Fallback do country da planilha

* Openx
	* OPENX-P3PXGPH9: imageURL NULL Meta
		* Causa: auth_error get_video_info
```

- Nível 1: grupo (cliente, API ou tema).
- Nível 2: task (ID do chamado + título curto; sem chamado, só título curto do assunto).
- Nível 3: o que foi feito, 1 a 3 bullets curtos, só o resultado. Sem causa, SQL, números ou nomes de arquivo, a menos que essenciais.
- `Pendente: ...` como último bullet da task, só se houver.
- Linha em branco entre tasks do mesmo grupo e entre grupos.

## Regras

- Frases curtas, estilo anotação; sem explicação longa.
- Grupo já existe no arquivo: acrescente a task dentro dele. Task já existe: acrescente bullets nela.
- Não reescreva nem reformate o conteúdo antigo do arquivo.
- Itens marcados com `x - ` no arquivo são pendências concluídas: preserve.
- Escreva em português.
