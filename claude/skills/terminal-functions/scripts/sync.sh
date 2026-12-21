#!/bin/bash
# Regenera references/commands.md dos docstrings (#@ secao, #: doc) em terminal_functions/*.bash.
# Imprime o diff se mudou; "sem mudancas" se igual.
cd "$(dirname "$0")/.."
out=references/commands.md
tmp=$(mktemp)
{
  echo "# Comandos do terminal (gerado por scripts/sync.sh - nao editar)"
  awk '
    FNR==1 { sec = "Tools"; doc = "" }
    /^#@ /  { sec = substr($0, 4); next }
    /^#:/   { doc = doc (doc == "" ? "" : "\001") substr($0, 4); next }
    /^function / {
      name = $2; sub(/\(.*/, "", name)
      if (doc != "") print sec "\t" name "\t" doc
      doc = ""
    }
  ' "$HOME/terminal/terminal_functions"/*.bash | sort -t$'\t' -k1,1 -k2,2 |
  awk -F'\t' '
    $1 != s { s = $1; printf "\n## %s\n", s }
    { n = split($3, p, "\001"); printf "\n### %s\n", $2
      for (i = 1; i <= n; i++) print p[i] }
  '
} > "$tmp"
if [ -f "$out" ] && diff -q "$out" "$tmp" >/dev/null; then
  echo "sem mudancas"; rm "$tmp"
else
  [ -f "$out" ] && diff "$out" "$tmp"
  mv "$tmp" "$out"; echo "references/commands.md atualizado"
fi
