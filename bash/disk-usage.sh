#!/usr/bin/env bash
# disk-usage.sh — Usage disque par sous-dossier, trié du plus gros au plus léger.
#
# Usage    : ./disk-usage.sh [-d PROFONDEUR] [chemin]
# OS       : Linux, macOS, Git Bash
# Dépend   : du, sort, awk, getopts
# Exemples : ./disk-usage.sh
#            ./disk-usage.sh -d 2 /var

set -euo pipefail

depth=1

usage() {
    sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
    exit 0
}

while getopts ":d:h" opt; do
    case "$opt" in
        d) depth="$OPTARG" ;;
        h) usage ;;
        *) echo "Option inconnue : -$OPTARG" >&2; usage ;;
    esac
done
shift $((OPTIND - 1))

target="${1:-.}"

if [[ ! -d "$target" ]]; then
    echo "Erreur : '$target' n'est pas un dossier." >&2
    exit 1
fi

du -h -d "$depth" "$target" 2>/dev/null | sort -rh
