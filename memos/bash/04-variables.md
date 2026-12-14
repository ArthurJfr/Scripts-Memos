# 04 — Variables en bash

Fichier autonome : affecter, lire, étendre et exporter des variables, et sécuriser un script avec `set -euo pipefail`.

## Affectation et lecture

**À quoi ça sert** : stocker une valeur dans une variable pour la réutiliser.

**Comment ça marche** : `NOM=valeur` affecte, sans espaces autour du `=` ; `$NOM` ou `${NOM}` lit la valeur. Les variables sont des chaînes de caractères ; une variable non définie vaut une chaîne vide. Aucun code de sortie pour une affectation simple (0 sauf erreur de syntaxe).

Syntaxe : `NOM=valeur` — `echo "$NOM"` — `NOM=$(commande)`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `NOM=valeur` | Affecte (pas d'espace autour de `=` !) | `nom="Alice"` |
| `$NOM` | Lit la variable | `echo "$nom"` |
| `${NOM}` | Lit avec accolades (fusion sûr avec du texte) | `echo "${nom}ine"` |
| `$(cmd)` | Substitution de commande : capte la sortie | `d=$(date +%Y)` |
| `` `cmd` `` | Ancienne syntaxe, à éviter au profit de `$()` | ``d=`date` `` |
| `NOM+=suite` | Concatène à la fin | `texte+=" suite"` |
| `NOM=("a" "b")` | Tableau indexé | `fichiers=("a.txt" "b.txt")` |
| `${NOM[0]}` / `${NOM[@]}` | Élément 0 / tous les éléments du tableau | `echo "${fichiers[@]}"` |

### Exemples commentés

```bash
$ nom="Alice"                       # affectation, SANS espaces autour de =
$ echo "Bonjour $nom"               # Bonjour Alice
$ rep=$(pwd)                        # capture la sortie d'une commande
$ echo "je suis dans $rep"          # je suis dans /home/alice
$ fichiers=("a.txt" "b.txt")        # tableau
$ echo "${fichiers[1]}"             # b.txt
```

### Pièges

- `NOM = valeur` (avec espaces) est une erreur : bash cherche une commande `NOM`.
- `echo $nom` sans quotes casse si la valeur contient des espaces : toujours `"$nom"`.
- Affecter dans un tube (`cat f | while read x; n=...` ou `n=$((n+1))`) ne remonte pas : le tube crée un sous-shell, voir `09-pieges.md`.

---

## Expansions `${var:-defaut}`, `${#var}`, `${var:2:3}`...

**À quoi ça sert** : manipuler une variable à la lecture : valeur par défaut, longueur, extraction, remplacement.

**Comment ça marche** : ces expansions sont évaluées par le shell avant l'exécution de la commande. Elles ne modifient pas la variable (sauf les formes `:=` et `:=?`). Chaque forme retourne toujours une chaîne.

Syntaxe : `${var:OPÉRATEUR...}`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `${var:-defaut}` | `defaut` si `var` vide ou non définie | `echo "${rep:-/tmp}"` |
| `${var:-defaut}` (variante) | `${var-defaut}` : defaut seulement si non définie | `echo "${x-0}"` |
| `${var:=defaut}` | Affecte `defaut` à `var` si vide | `: "${REPSORT:=/tmp}"` |
| `${var:?message}` | Arrête le script avec `message` si vide | `: "${CHEMIN:?CHEMIN requis}"` |
| `${#var}` | Longueur de la chaîne | `echo "${#nom}"` |
| `${var:2:3}` | Sous-chaîne : 3 caractères à partir de l'index 2 | `echo "${nom:0:1}"` |
| `${var#motif}` | Supprime le motif au début (le plus court) | `f="${chemin#*/}"` |
| `${var##*/}` | Supprime jusqu'au dernier `/` : le nom de fichier | `f="${chemin##*/}"` |
| `${var%.*}` | Supprime à partir du dernier `.` : sans extension | `b="${fichier%.*}"` |
| `${var//a/b}` | Remplace toutes les occurrences | `s="${texte// /_}"` |
| `${var^^}` / `${var,,}` | Tout en majuscules / minuscules (bash 4+) | `echo "${nom^^}"` |

### Exemples commentés

```bash
$ nom="Alice"                          # chaîne de test
$ echo "${nom:-Inconnu}"               # Alice : var définie, défaut ignoré
$ echo "${pseudo:-Inconnu}"            # Inconnu : pseudo est vide
$ echo "${#nom}"                       # 5 : longueur d'Alice
$ echo "${nom:1:3}"                    # lic : 3 caractères à partir de l'index 1
$ f="/usr/local/bin/grep"; echo "${f##*/}"   # grep : nom de fichier seul
$ echo "${f%.txt}"                     # sans extension (si f finissait par .txt)
```

### Pièges

- `${var:-defaut}` traite une chaîne **vide** comme absente ; pour distinguer, utilisez `${var-defaut}`.
- `${var:2:3}` compte des caractères, pas des octets : sans impact pour de l'ASCII, à savoir pour les accents.
- Les expansions d'en-tête (`##`, `%%`) : `#` = depuis le début, `%` = depuis la fin ; le double = motif le plus long.

---

## Variables spéciales

**À quoi ça sert** : connaître l'état du shell et du script en cours d'exécution.

**Comment ça marche** : ces variables sont remplies par bash lui-même, en lecture seule pour la plupart. `$?` change après **chaque** commande : capturez-le tout de suite si besoin.

Syntaxe : `echo "$VAR_SPÉCIALE"`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `$?` | Code de sortie de la dernière commande (0 = succès) | `grep x f; echo $?` |
| `$#` | Nombre d'arguments passés au script/fonction | `echo "$# arguments"` |
| `$@` | Tous les arguments, chacun quoté séparément | `for a in "$@"; ...` |
| `$*` | Tous les arguments en une seule chaîne | `echo "$*"` |
| `$0` | Nom du script en cours | `echo "usage: $0 fichier"` |
| `$$` | PID du shell courant | `echo $$` |
| `$!` | PID du dernier processus lancé en arrière-plan | `sleep 5 & echo $!` |
| `$1`, `$2`, ... | 1er, 2e... argument positionnel | `echo "$1"` |
| `$LINENO` | Numéro de la ligne en cours (débogage) | `echo "$LINENO"` |
| `$RANDOM` | Entier aléatoire 0-32767 | `echo $((RANDOM % 100))` |

### Exemples commentés

```bash
$ ls /tmp > /dev/null; echo $?        # 0 : ls a réussi
$ ls /inexistant 2>/dev/null; echo $? # 2 : code d'erreur de ls
$ grep -q banane /tmp/fruits.txt; echo $?   # 0 si trouvé, 1 sinon
$ echo "$$"                           # PID du shell courant
```

### Pièges

- `$?` est écrasé par chaque nouvelle commande : `cmd; if [ $? -eq 0 ]` est correct, mais `cmd; ls; echo $?` donne le code de `ls`.
- `"$@"` vs `$@` sans quotes : sans quotes, les arguments contenant des espaces sont re-découpés. Toujours `"$@"`.
- `"$*"` joint avec le premier caractère de `$IFS` : pour itérer, utilisez `"$@"`.

---

## `read`

**À quoi ça sert** : lire une ligne depuis l'entrée standard (clavier, fichier, tube) dans une ou plusieurs variables.

**Comment ça marche** : `read` lit jusqu'au saut de ligne, découpe selon `IFS` et affecte aux variables données (le surplus va dans la dernière). Code de sortie 0 en succès, **1 en fin de fichier** — c'est ce qui termine les boucles `while read`. Sans `-r`, les antislashs sont interprétés : toujours `-r`.

Syntaxe : `read [OPTIONS] VAR...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `VAR` | Variable(s) réceptrice(s) | `read -r nom` |
| `-r` | Désactive l'interprétation des `\` (toujours) | `read -r ligne` |
| `-p "texte"` | Affiche une invite | `read -rp "Nom ? " nom` |
| `-s` | Silencieux (mots de passe) | `read -rs mdp` |
| `-n N` | Lit au plus N caractères | `read -n1 touche` |
| `-t D` | Timeout de D secondes | `read -t 5 rep` |
| `-a TAB` | Lit les mots dans un tableau | `read -ra mots <<< "$phrase"` |

### Exemples commentés

```bash
$ read -rp "Ton prénom ? " prenom     # invite, lit le clavier
$ echo "Bonjour $prenom"              # Bonjour <prénom>
$ while read -r ligne; do echo "-> $ligne"; done < /tmp/fruits.txt   # lit un fichier ligne à ligne
$ read -ra mots <<< "a b c"; echo "${mots[2]}"   # c : découpe une chaîne
```

### Pièges

- Toujours `read -r` : sinon `read` mange les antislashs.
- `while read` sur un **tube** (`cat f | while read`) : la boucle tourne dans un sous-shell, les variables créées disparaissent. Préférez `while read; done < f`.
- La dernière ligne d'un fichier sans `\n` n'est pas lue : ajoutez `[ -n "$ligne" ] && ...` après la boucle, ou `while read ... || [ -n "$ligne" ]`.

---

## `export`

**À quoi ça sert** : rendre une variable visible par les processus enfants (commandes, sous-shells, scripts appelés).

**Comment ça marche** : par défaut, une variable n'existe que dans le shell courant ; `export VAR` la place dans l'environnement transmis aux enfants. Les modifications d'un enfant ne remontent jamais au parent. Code 0 en succès.

Syntaxe : `export NOM[=valeur]...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `NOM=valeur` | Exporte et affecte en un seul temps | `export EDITOR=vim` |
| `NOM` | Exporte une variable déjà définie | `MAVAR=x; export MAVAR` |
| `-n NOM` | Retire la variable de l'environnement exporté | `export -n MAVAR` |
| `-p` | Liste les variables exportées | `export -p` |
| `env` (hors sujet proche) | Lance une commande avec un env ponctuel | `VAR=x cmd` |

### Exemples commentés

```bash
$ MAVAR="locale"               # variable locale au shell
$ bash -c 'echo "$MAVAR"'      # affiche une ligne vide : non exportée
$ export MAVAR="globale"       # exportée
$ bash -c 'echo "$MAVAR"'      # affiche "globale"
$ VAR2=x VAR3=y somecommand    # export ponctuel, pour cette commande seulement
```

### Pièges

- Exporter ne fait rien rétroactivement : les processus déjà lancés ne verront jamais la nouvelle valeur.
- Un script enfant qui `export` ne transmet pas au parent : sourcez (`source script.sh`) pour ça.
- Les variables d'environnement classiques (`PATH`, `LANG`, `HOME`) doivent être exportées pour être vues par tous les outils.

---

## `set -euo pipefail`

**À quoi ça sert** : rendre un script strict : s'arrêter à la première erreur (`-e`), traiter les variables non définies comme des erreurs (`-u`), et détecter les échecs dans un tube (`-o pipefail`).

**Comment ça marche** : `-e` arrête le script dès qu'une commande retourne un code non nul ; `-u` provoque une erreur à l'usage d'une variable non définie ; `pipefail` fait retourner au tube le code de la première commande qui échoue (et non du dernier maillon). On les met en tête de script : `set -euo pipefail`.

Syntaxe : `set -euo pipefail`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-e` | Sort sur la première commande en échec | `set -e` |
| `-u` | Erreur sur variable non définie | `set -u` |
| `-o pipefail` | Échec si un maillon du tube échoue | `set -o pipefail` |
| `-x` | Trace chaque commande exécutée | `set -x` |
| `+e` | Désactive `-e` localement (le `+` inverse) | `set +e` |

### Exemples commentés

```bash
$ cat > /tmp/strict.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
echo "début"
grep -q 'abricot' /tmp/fruits.txt     # absent : code 1, le script S'ARRÊTE ICI
echo "jamais affiché"
EOF
$ bash /tmp/strict.sh; echo "code=$?"   # code=1 : arrêt immédiat sur le grep
```

### Pièges

- Avec `-e`, une commande « normale » sans résultat (`grep`, `diff`...) arrête tout : entourez-la de `if` ou ajoutez `|| true` si l'échec est acceptable.
- Avec `-u`, toute variable optionnelle doit être testée : `${VAR:-}` pour lire sans planter.
- `-e` ne s'applique pas aux commandes dans une condition `if`, `&&`, `||` ni aux commandes précédées de `!`.
- Avec `pipefail`, `cat f | grep x` échoue si `f` manque **ou** si rien ne correspond : explicitez vos attentes.
