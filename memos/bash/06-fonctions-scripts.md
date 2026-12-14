# 06 — Fonctions et écriture de scripts

Fichier autonome : structurer un script bash — fonctions, arguments, options, codes de sortie, débogage et here-documents.

## Shebang et en-tête de script

**À quoi ça sert** : la première ligne (`#!/usr/bin/env bash`) indique au système quel interpréteur lancer pour exécuter le fichier.

**Comment ça marche** : le shebang (`#!`) doit être la toute première ligne du fichier ; le noyau lit le chemin qui suit et exécute le script avec cet interpréteur. `#!/bin/sh` = POSIX (pas de tableaux, pas de `[[ ]]`), `#!/usr/bin/env bash` = bash trouvé dans le `PATH` (portable macOS/Linux). Le script doit être exécutable : `chmod +x script.sh`.

Syntaxe : `#!/usr/bin/env bash` (ligne 1 du fichier)

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `#!/usr/bin/env bash` | bash du PATH : recommandé, portable | en tête de script |
| `#!/bin/bash` | bash système (chemin absolu) | scripts Linux uniquement |
| `#!/bin/sh` | shell POSIX (dash sur Debian) : fonctions limitées | scripts simples portables |

### Exemples commentés

```bash
$ cat > /tmp/bonjour.sh <<'EOF'
#!/usr/bin/env bash
echo "bonjour depuis $0"
EOF
$ chmod +x /tmp/bonjour.sh       # rend le script exécutable
$ /tmp/bonjour.sh                # bonjour depuis /tmp/bonjour.sh
```

### Pièges

- Un shebang avec un espace ou une BOM avant `#!` ne fonctionne pas : le système ne reconnaît pas l'interpréteur.
- Scripts écrits sous Windows : les fins de ligne `\r\n` cassent le shebang (`bad interpreter`). Corrigez avec `dos2unix` ou `sed -i 's/\r$//'`.
- `#!/bin/sh` + syntaxe bash = erreurs bizarres : choisissez le bon shebang dès le départ.

---

## Fonctions et `local`

**À quoi ça sert** : regrouper des commandes réutilisables sous un nom, avec des variables locales.

**Comment ça marche** : une fonction se définit par `nom() { ... ; }` et s'appelle comme une commande. Elle partage le shell courant (pas de sous-shell) : utilisez `local` pour que ses variables n'écrasent pas les globales. La valeur de retour est le code de sortie de la dernière commande (`return N`), pas un texte — pour renvoyer du texte, utilisez `echo` et une substitution `$(...)`.

Syntaxe : `nom() { COMMANDES; [return N;] }`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `nom() { ...; }` | Définition de la fonction | `salut() { echo salut; }` |
| `local VAR=valeur` | Variable visible seulement dans la fonction | `local tmp=$(mktemp)` |
| `return N` | Code de sortie de la fonction (0-255) | `return 1` |
| `$1`, `$2`... dans la fonction | Arguments de l'appel (indépendants du script) | `echo "$1"` |
| `$FUNCNAME` | Nom de la fonction en cours | `echo "$FUNCNAME"` |

### Exemples commentés

```bash
$ salut() {
    local nom="${1:-toi}"        # 1er argument, "toi" par défaut
    echo "salut $nom"
  }
$ salut Alice                     # salut Alice
$ salut                           # salut toi
$ est_pair() { return $(( $1 % 2 )); }   # 0 si pair, 1 sinon
$ est_pair 4 && echo pair         # pair
$ double() { echo $(( $1 * 2 )); }; x=$(double 21); echo "$x"   # 42
```

### Pièges

- `local` ne s'utilise que dans une fonction : ailleurs, erreur `local: can only be used in a function`.
- Une fonction masque une commande du même nom : évitez de nommer `ls` ou `test` vos fonctions.
- `echo` dans une fonction appelée via `$( )` écrit dans la capture : tout `echo` de débogage doit aller sur stderr (`echo debug >&2`).

---

## Arguments du script (`$1`, `$#`, `"$@"`)

**À quoi ça sert** : récupérer et traiter les arguments passés en ligne de commande.

**Comment ça marche** : `$1`, `$2`... sont les arguments positionnels, `$#` leur nombre, `"$@"` la liste complète quotée, `$0` le nom du script. `shift` décale tout d'un cran ($2 devient $1). Au-delà de 9, accolez : `${10}`.

Syntaxe : `script.sh ARG1 ARG2 ...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `$1`, `$2`... | 1er, 2e... argument | `fichier="$1"` |
| `$#` | Nombre d'arguments | `if (( $# < 1 )); ...` |
| `"$@"` | Tous les arguments, chacun quoté | `for a in "$@"; ...` |
| `$0` | Nom du script tel qu'appelé | `echo "usage: $0"` |
| `shift [N]` | Décale les arguments de N positions | `shift` |
| `${1:-defaut}` | Argument avec valeur par défaut | `rep="${1:-/tmp}"` |
| `${1:?message}` | Erreur et arrêt si l'argument manque | `f="${1:?fichier requis}"` |

### Exemples commentés

```bash
$ cat > /tmp/args.sh <<'EOF'
#!/usr/bin/env bash
if (( $# == 0 )); then
  echo "usage: $0 <fichier>" >&2   # message d'erreur sur stderr
  exit 1
fi
fichier="$1"; shift                # consomme $1, les suivants deviennent $1, $2...
echo "fichier: $fichier, reste: $# arguments: $*"
EOF
$ bash /tmp/args.sh a.txt b.txt    # fichier: a.txt, reste: 1 arguments: b.txt
```

### Pièges

- Toujours quoter : `"$1"` et `"$@"`, jamais `$1` ou `$@` nus.
- `$0` dans une fonction appelée depuis un script **source** reste le nom du script appelant.
- Un `$1` inexistant donne une chaîne vide : avec `set -u`, il faut `${1:-}` ou `${1:?}` explicitement.

---

## `getopts`

**À quoi ça sert** : analyser les options courtes (`-v`, `-f fichier`) d'un script de façon standard.

**Comment ça marche** : `getopts CHAÎNE VAR` est un builtin qui parcourt les options une par une dans une boucle `while` ; `OPTARG` reçoit la valeur d'une option à argument, `OPTIND` l'index de progression. La chaîne `f:v` signifie : `-f` prend un argument, `-v` n'en prend pas. Une option commençant par `:` en tête rend les erreurs silencieuses. Les options `--` longues ne sont pas gérées par `getopts`.

Syntaxe : `while getopts ":f:v" opt; do ... done`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `CHAÎNE` | Options attendues, `:` après la lettre = argument requis | `":f:vh"` |
| `opt` | Variable recevant la lettre d'option en cours | `do case $opt in` |
| `OPTARG` | Valeur de l'option à argument | `fichier="$OPTARG"` |
| `OPTIND` | Index du prochain argument à analyser | `shift $((OPTIND-1))` |
| `:` en tête de chaîne | Mode silencieux (pas de message d'erreur auto) | `":f:v"` |
| `?` (cas du case) | Option inconnue reçue | `\?) echo "usage" >&2;;` |
| `:` (cas du case) | Argument manquant pour une option | `:) echo "-$opt attend valeur";;` |

### Exemples commentés

```bash
$ cat > /tmp/opt.sh <<'EOF'
#!/usr/bin/env bash
verbose=0; fichier=""
while getopts ":vf:" opt; do
  case $opt in
    v) verbose=1 ;;
    f) fichier="$OPTARG" ;;
    \?) echo "option invalide: -$OPTARG" >&2; exit 1 ;;
    :) echo "-$opt attend un argument" >&2; exit 1 ;;
  esac
done
shift $((OPTIND - 1))            # retire les options, garde les arguments restants
echo "verbose=$verbose fichier=$fichier reste=$*"
EOF
$ bash /tmp/opt.sh -v -f log.txt reste1   # verbose=1 fichier=log.txt reste=reste1
```

### Pièges

- Les arguments restants (non-options) sont dans `"$@"` **après** `shift $((OPTIND-1))`, pas dans `OPTARG`.
- `getopts` ne gère pas les options longues (`--verbose`) : pour ça, utilisez un `case` manuel ou GNU `getopt` (attention, différent de `getopts`).
- Toujours `:` en tête de chaîne + cas `:`/`\?` : sinon `getopts` affiche ses propres erreurs peu claires.

---

## Codes de sortie et `exit`

**À quoi ça sert** : signaler au système (et aux scripts appelants) si le script a réussi.

**Comment ça marche** : le script retourne le code de sortie de sa dernière commande ; `exit N` le fixe explicitement (0 = succès, 1-255 = erreur). Convention : 1 = erreur générique, 2 = mauvais usage, 126 = non exécutable, 127 = commande introuvable. Le code se lit avec `$?` juste après l'exécution.

Syntaxe : `exit [N]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Sort avec le code de la dernière commande | `exit` |
| `0` | Succès explicite | `exit 0` |
| `1`-`255` | Échec (conventions ci-dessus) | `exit 1` |
| `trap ... EXIT` | Exécuter du nettoyage à la sortie, quel qu'en soit le chemin | `trap cleanup EXIT` |

### Exemples commentés

```bash
$ cat > /tmp/exit.sh <<'EOF'
#!/usr/bin/env bash
[ -f "$1" ] || { echo "fichier manquant: $1" >&2; exit 2; }
echo "ok: $1"
trap 'echo nettoyage' EXIT         # s'exécute à toute sortie du script
EOF
$ bash /tmp/exit.sh; echo "code=$?"    # code=2 : argument manquant
$ bash /tmp/exit.sh /tmp/fruits.txt; echo "code=$?"   # ok + nettoyage + code=0
```

### Pièges

- `exit` sans argument après une commande en échec propage ce code : explicitez `exit 0`/`exit 1` quand le sens compte.
- Codes > 255 tronqués modulo 256 : restez dans 0-2 pour la clarté.
- `exit` dans un **sous-shell** (tube, `(...)`) ne sort que du sous-shell, pas du script.

---

## `set -x` (débogage)

**À quoi ça sert** : afficher chaque commande exécutée avec ses arguments développés, pour comprendre ce que fait un script.

**Comment ça marche** : `set -x` active le mode trace : chaque commande est écrite sur stderr précédée de `+` après expansion des variables. `set +x` la désactive ; on peut donc tracer seulement une section. Bash affiche aussi `+` pour les commandes internes (tests, affectations).

Syntaxe : `set -x [au début du script ou d'une section]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-x` | Active la trace | `set -x` |
| `+x` | Désactive la trace | `set +x` |
| `PS4` | Préfixe de la trace (par défaut `+ `) | `PS4='+ L$LINENO: '` |
| `bash -x script` | Trace tout le script sans le modifier | `bash -x /tmp/opt.sh` |

### Exemples commentés

```bash
$ cat > /tmp/trace.sh <<'EOF'
#!/usr/bin/env bash
set -x                      # trace activée
nom="test"
echo "valeur: $nom"
set +x                      # trace désactivée
echo "fin sans trace"
EOF
$ bash /tmp/trace.sh 2>/dev/null    # 2>/dev/null : ne montre que la vraie sortie
$ bash -x /tmp/args.sh a            # trace complète d'un autre script
```

### Pièges

- La trace va sur **stderr** : pour la séparer du résultat, redirigez `2>trace.log`.
- La trace expose les valeurs des variables, y compris mots de passe : à désactiver en production.
- `set -x` rend les scripts lents sur les grosses boucles : activez-le seulement pour déboguer.

---

## Here-documents (`<<`)

**À quoi ça sert** : injecter un bloc de texte multi-lignes dans une commande ou un fichier.

**Comment ça marche** : `cmd <<MOTIF ... MOTIF` envoie tout le texte entre les deux marqueurs sur l'entrée standard de `cmd`. Par défaut, le shell développe `$variables` dans le bloc ; quoter le marqueur (`<<'EOF'`) désactive le développement. La variante `<<<CHAÎNE` (here-string) envoie une seule chaîne.

Syntaxe : `cmd <<MOTIF ... MOTIF` — `cmd <<< "chaîne"`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<<MOTIF` | Bloc multi-lignes, variables développées | `cat <<EOF` |
| `<<'MOTIF'` | Bloc sans développement (texte littéral) | `cat <<'EOF'` |
| `<<-MOTIF` | Retire les tabulations en tête de lignes | `cat <<-EOF` |
| `<<<CHAÎNE` | Here-string : une seule ligne en entrée | `wc -l <<< "a b c"` |
| `> fichier` + heredoc | Écrit le bloc dans un fichier | `cat > f <<EOF` |

### Exemples commentés

```bash
$ cat > /tmp/conf.txt <<'EOF'     # texte littéral, $x NON développé
host = example
port = 8080
EOF
$ x="monserveur"
$ cat <<EOF                        # $x développé cette fois
serveur: $x
EOF
$ grep -c . <<< "une ligne"        # here-string : 1
```

### Pièges

- Le marqueur de fermeture doit être **seul sur sa ligne**, sans espace avant (sauf avec `<<-` et des tabulations).
- Sans quotes autour du marqueur, `$`, backticks et `\` sont développés : surprise garantie si le texte contient du code.
- Heredoc dans une fonction : attention à l'indentation, préférez `<<-'EOF'` avec de vraies tabulations.
