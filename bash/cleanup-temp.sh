#!/usr/bin/env bash
# cleanup-temp.sh — Liste (ou supprime avec --apply) les fichiers temporaires plus vieux que N jours.
#
# Usage    : ./cleanup-temp.sh [--apply] [--days N] [chemin]
# OS       : Linux, macOS, Git Bash
# Dépend   : find
# Exemples : ./cleanup-temp.sh                      # dry-run : liste seulement
#            ./cleanup-temp.sh --apply --days 30    # supprime les fichiers de +30 jours
#
# Par défaut : DRY-RUN. Rien n'est supprimé sans --apply.

set -euo pipefail

apply=0
days=7

while [[ $# -gt 0 ]]; do
    case "$1" in
        --apply) apply=1; shift ;;
        --days) days="$2"; shift 2 ;;
        -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) target="$1"; shift ;;
    esac
done

target="${target:-/tmp}"

if [[ ! -d "$target" ]]; then
    echo "Erreur : '$target' n'est pas un dossier." >&2
    exit 1
fi

pattern=( -type f -mtime "+$days" )

if (( apply )); then
    echo "Suppression des fichiers de plus de $days jours dans $target..."
    find "$target" "${pattern[@]}" -print -delete
else
    echo "DRY-RUN — fichiers trouvés (ajoutez --apply pour supprimer) :"
    find "$target" "${pattern[@]}" -exec ls -lh {} +
fi
