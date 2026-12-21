#!/bin/bash
# SessionStart hook: injeta indice dos comandos do terminal (nome: resumo) no contexto.
d="$(cd "$(dirname "$0")/.." && pwd)"
"$d/scripts/sync.sh" >/dev/null 2>&1
echo "Funcoes zsh do usuario em ~/terminal/terminal_functions. ANTES de qualquer tarefa (gcloud, git, docker, dataform, firestore, kms, npm...), verifique se ja existe comando aqui e use a skill terminal-functions (execucao: zsh -ic '<cmd> --flags'). Indice:"
awk '/^## /{s=substr($0,4)} /^### /{n=substr($0,5); getline; print "- " n " (" s "): " $0}' "$d/references/commands.md"
