---
name: terminal-functions
description: Know-how dos comandos zsh personalizados do usuário (~/terminal/terminal_functions: GCP, Cloud Build, IAM, Firestore, KMS, Dataform, Docker, git, tmux, npm). Use SEMPRE antes de executar qualquer tarefa de terminal/cloud/git/docker/dataform — verifique se já existe um comando aqui, e rode-o em vez de reescrever a lógica. Também use ao adicionar/alterar funções em terminal_functions.
---

# terminal-functions

Catálogo: `references/commands.md` (gerado). Fonte: `~/terminal/terminal_functions/*.bash`.

## Antes de agir
1. `scripts/sync.sh` (neste diretório): regenera `references/commands.md` dos docstrings. Se imprimir diff com comandos novos/alterados, atualize também a tabela "Comandos com flags" abaixo.
2. Consulte: `zsh -ic 'help'` (tudo), `help <seção>`, `help <função>` (detalhe + flags) ou `grep -A8 '### nome' references/commands.md`.
3. Existe comando que resolve? Use. Senão, faça normal.

## Executar
- Funções só existem em zsh interativo: `zsh -ic '<comando> --flag valor' </dev/null`.
- Sem TTY, função **nunca abre fzf**: falta de flag = erro `missing --x`. Passe todas as flags.
- Listas = separadas por vírgula (`--projects a,b`). `--flag=valor` também vale.
- Comandos que alteram ambiente (iam_add, cloudbuild_*, run_report_v2, firestore_send_document, kms_*, gcp_auth, dt_config) → confirme com o usuário antes.
- Interativos por natureza (sem modo flag): ts, ta, gblame, git_diff, gb, run_report (use run_report_v2), gcp_curl_post -n/-s, gcp_auth.

## Comandos com flags (modo não-interativo)
| comando | flags |
|---|---|
| cloudbuild_republish / cloudbuild_publish_new | `[branch] --projects --triggers` |
| gcp_curl_post | `--project --url --payload --region --no-edit` |
| gcp_impersonate | `--projects --sa` |
| iam_add | `--projects --roles --users --sa` |
| gce_connect | `--project --instance --command` |
| cloudfunction_collectionids | `--project` |
| firestore_send_document `<path>` | `--file --project` |
| firestore_get_document / kms_* | já recebem args (`--project=`) |
| run_report_v2 | `--projects --apis --clients --reports --start --end --granularity --creative-flow --collection-key --collection-ids` |
| gcp_function_copy_envs | `--project --function --region` |
| dt_log | `--region --project --repository --out` |
| dt_config | `--branch` |
| dcc | `--container --command` |
| npm_package | `--script` |

## Manter atualizado
Funções novas precisam de docstring `#:` (primeira linha = resumo, `Usage:` com flags) acima de `function nome`, seção `#@ Nome` no topo do arquivo. Faça `fzf` via `_fzf` e flags via `zparseopts -D -E -A o -- -flag:` com fallback fzf (veja gcp_functions.bash). Depois rode `scripts/sync.sh`.
