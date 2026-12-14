# Mémo bash

## Navigation et fichiers

```bash
pwd                          # Où suis-je
cd -                         # Retour au répertoire précédent
ls -lah                      # Liste détaillée, tailles humaines, fichiers cachés
cp -iv src dst               # Copie verbeuse, demande avant écrasement
mv -iv src dst               # Déplacement/renommage
mkdir -p a/b/c               # Crée l'arborescence entière
find . -name "*.log" -mtime +7   # Fichiers .log de plus de 7 jours
find . -type f -size +100M       # Fichiers > 100 Mo
du -sh */ | sort -rh             # Taille de chaque sous-dossier, triée
```

## Texte

```bash
grep -rn "motif" .               # Recherche récursive, numéros de ligne
grep -rn --include="*.py" "def " # Limité aux .py
sed -i 's/ancien/nouveau/g' f.txt   # Remplacement en place (BSD/macOS : sed -i '')
awk '{print $1}' fichier         # Première colonne
cut -d: -f1 /etc/passwd          # Premier champ, séparateur ':'
sort -u fichier                  # Dédoublonne
wc -l fichier                    # Compte de lignes
```

## Variables et conditions

```bash
name="monde"                     # PAS d'espaces autour de =
echo "Bonjour $name"             # Toujours des guillemets doubles
"${name,,}"                      # Minuscules (bash 4+)

if [[ -f "$file" ]]; then echo "existe"; fi     # -f fichier, -d dossier, -z vide, -n non vide
if [[ "$a" == "$b" ]]; then ...; fi             # Comparaison de chaînes
if (( n > 3 )); then ...; fi                    # Comparaison numérique
```

## Boucles et fonctions

```bash
for f in *.txt; do echo "$f"; done

while read -r line; do
  echo "$line"
done < fichier.txt

greet() {
  local who="${1:-monde}"        # 1er argument, 'monde' par défaut
  echo "Bonjour $who"
}
greet "toi"                      # $1 $2… $# nombre d'args, "$@" tous les args
```

## Pièges classiques

- **Toujours citer** `"$var"` — sinon les espaces cassent tout.
- **`set -euo pipefail`** en tête de script : stoppe sur erreur, variable non définie, échec dans un pipe.
- `rm -rf "$dir/"` : le `/` final dans une variable vide → `rm -rf /`. Vérifier avant.
- `$( )` plutôt que backticks : imbriquable et lisible.
- `[[ ]]` plutôt que `[ ]` en bash : pas de découpage de mots, `&&` et `||` autorisés.
- Sous macOS, `sed -i` exige un suffixe : `sed -i '' 's/x/y/'`.
- `ls | grep` pour itérer est fragile : préférer `find ... -print0 | xargs -0` ou une boucle glob.

## Réseau et process

```bash
curl -fsSL url -o out            # -f échoue sur 4xx/5xx, -s silencieux, -L suit les redirections
ss -tulpn                        # Ports en écoute (Linux ; macOS : netstat -anv)
ps aux | grep -v grep | grep nom
kill -9 PID                      # En dernier recours : kill -TERM d'abord
command -v git                   # Le programme existe-t-il (portable)
```

## Git Bash sous Windows

- Chemins : `/c/Users/...` dans le shell, `C:/...` dans les programmes Windows.
- `python script.py C:/path` : ne jamais mettre d'antislashs non quotés.
- Les scripts `.sh` se lancent avec `bash script.sh` ou `./script.sh` si exécutables.
