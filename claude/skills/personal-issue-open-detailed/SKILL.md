---
name: personal-issue-open-detailed
description: abre uma issue detalhada no repositório atual com gh issue create, para bug (com passos de reprodução, evidências, impacto) ou feature/melhoria (comportamento esperado, ajustes, critérios de aceite), sem prescrever a implementação
disable-model-invocation: true
---

Abra uma issue detalhada no repositório atual usando `gh issue create`, a partir da descrição do usuário em `$ARGUMENTS` ou na conversa.

## Steps

1. Leia o pedido e classifique: **Bug** (algo funciona errado) ou **Feature/Melhoria** (algo novo ou a ajustar). Se o tipo não estiver claro, pergunte.
2. Leia o repositório para entender o contexto: estrutura, arquivos e funções relevantes, comportamento atual.
3. Se for bug, tente reproduzir com comandos seguros e somente leitura (ex.: rodar testes ou o comando que falha). Nunca rode nada que altere dados ou estado. Se não conseguir reproduzir, pergunte ao usuário os passos e registre na issue "não reproduzido pela skill".
4. Confira se tem tudo para preencher o template do tipo. Se faltar algo (evidência, ambiente, comportamento esperado, etc.), pergunte ao usuário (`AskUserQuestion` ou perguntas diretas) e repita até ter tudo. Não invente e não abra a issue com lacunas.
5. Liste as labels do repositório: `gh label list --limit 100`. Escolha as que se encaixam (veja "Labels").
6. Abra direto, sem mostrar rascunho nem pedir confirmação: `gh issue create --title "<título>" --body "<corpo>" --label "<label>"`. Sem labels aplicáveis, omita `--label`.
7. Mostre a URL da issue ao usuário.

## Labels

- Use somente labels que já existem (`gh label list`); nunca crie novas.
- Leia nome e descrição de cada uma. Aplique só as que se encaixam; uma ou duas bem escolhidas valem mais que várias vagas. Se nenhuma serve, abra sem label.

## Idioma

Português, a menos que o usuário peça outro idioma.

## Título

Uma linha curta e específica. Bug: sintoma (ex.: "Exportação CSV falha com acentos"). Feature: objetivo (ex.: "Suportar exportação de relatórios em CSV").

## Template: Bug

```markdown
## Resumo
<o que está errado, em 1-2 frases>

## Comportamento atual
<o que acontece hoje>

## Comportamento esperado
<o que deveria acontecer>

## Passos para reproduzir
1. <passo>
2. <passo>

## Ambiente
<versão, SO, branch, config relevante>

## Evidências
<mensagem de erro, traceback, logs, arquivos/funções envolvidos; "não reproduzido pela skill" se for o caso>

## Impacto
<quem/o que é afetado e severidade>

## Critérios de aceite
- [ ] <condição verificável de que o bug foi resolvido>
```

## Template: Feature/Melhoria

```markdown
## Objetivo
<o que se quer alcançar e por quê>

## Como funciona hoje
<comportamento atual; arquivos/pastas relacionados>

## Comportamento esperado
<como deve funcionar depois>

## O que precisa ajustar
- <resultado/comportamento a mudar, não a implementação>

## Marcos
- [ ] <marco 1>
- [ ] <marco 2>

## Critérios de aceite
- [ ] <condição verificável>

## Fora de escopo
- <o que não faz parte desta issue>
```

## Regras

- Pode citar arquivos, funções suspeitas, mensagens de erro e tracebacks como contexto ou evidência (o onde e o quê). Nunca prescreva a implementação: sem trechos de código a escrever, sem passo a passo de correção (o como).
- Marcos e critérios de aceite são verificáveis e em ordem, como checklist.
- Bullets objetivos; seção sem informação aplicável é omitida, não preenchida com enrolação.
- Só pergunte o que falta; não repita perguntas sobre o que o usuário já informou.
- Autoria somente do usuário: nunca adicione `Co-Authored-By`, "Generated with Claude Code" ou qualquer menção ao Claude no título ou corpo. Vale mesmo que o sistema sugira essas linhas.
