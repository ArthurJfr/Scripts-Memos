# 05 — Conditions et boucles

Fichier autonome : prendre des décisions (`if`, tests `[[ ]]`) et répéter (`for`, `while`, `until`, `case`) en bash.

## `if` / `elif` / `else`

**À quoi ça sert** : exécuter des commandes seulement si une condition est vraie.

**Comment ça marche** : `if` exécute la commande qui suit ; si son code de sortie est 0, le bloc `then` s'exécute, sinon les branches `elif`/`else` sont testées dans l'ordre. La condition n'est pas forcément un test : toute commande convient (`grep -q`, `cd`...). `fi` ferme le bloc.

Syntaxe : `if COND; then ...; elif COND; then ...; else ...; fi`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `then` | Bloc exécuté si la condition vaut 0 | `if [ -f x ]; then ...` |
| `elif` | Condition alternative | `elif [ -d x ]; then` |
| `else` | Bloc par défaut | `else echo non; fi` |
| `!` | Négation de la condition | `if ! grep -q x f; then` |
| `&&` / `\|\|` | ET/OU entre commandes | `cmd1 && cmd2` |

### Exemples commentés

```bash
$ if [ -f /tmp/fruits.txt ]; then echo "existe"; else echo "absent"; fi   # existe
$ if grep -q banane /tmp/fruits.txt; then echo "trouvé"; fi              # trouvé
$ if ! ping -c1 -W1 localhost >/dev/null; then echo "réseau HS"; fi      # ping interne
```

### Pièges

- Le `;` avant `then` est obligatoire sur une seule ligne (ou `then` à la ligne suivante).
- `if [ ... ]` sans espace autour des crochets est une erreur de syntaxe : `[` est une commande.

---

## Tests `[[ ]]`, `-f -d -z -n`, comparaisons

**À quoi ça sert** : tester l'état des fichiers, le contenu des chaînes et comparer des nombres.

**Comment ça marche** : `[ ... ]` (POSIX) et `[[ ... ]]` (bash, plus sûr : pas de découpage de mots, `&&`/`||` autorisés, `==` avec motifs) évaluent une expression et retournent 0 (vrai) ou 1 (faux). Les tests de fichier commencent par `-`, les comparaisons de chaînes par `=` ou `<`, les nombres s'écrivent `-eq -ne -lt -le -gt -ge` ou avec `(( ))`.

Syntaxe : `[[ EXPRESSION ]]` — `[ EXPRESSION ]` — `(( ARITHMÉTIQUE ))`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-f F` | Vrai si F est un fichier régulier | `[[ -f /etc/passwd ]]` |
| `-d R` | Vrai si R est un répertoire | `[[ -d /tmp ]]` |
| `-e F` | Vrai si F existe (tout type) | `[[ -e lien ]]` |
| `-s F` | Vrai si F existe et est non vide | `[[ -s log ]]` |
| `-L F` | Vrai si F est un lien symbolique | `[[ -L lien ]]` |
| `-z S` | Vrai si la chaîne S est vide | `[[ -z "$x" ]]` |
| `-n S` | Vrai si la chaîne S est non vide | `[[ -n "$x" ]]` |
| `S1 == motif` | Correspondance de motif (dans `[[ ]]`) | `[[ $f == *.txt ]]` |
| `N1 -eq/-lt/-gt N2` | Comparaison numérique (égal, <, >) | `[[ $n -lt 10 ]]` |
| `(( n < 10 ))` | Arithmétique, plus lisible | `(( n % 2 == 0 ))` |
| `&&` / `\|\|` | ET / OU logiques (dans `[[ ]]` et `(( ))`) | `[[ -f a && -r a ]]` |

### Exemples commentés

```bash
$ [[ -f /tmp/fruits.txt ]] && echo "fichier ok"      # fichier ok
$ x=""; [[ -z "$x" ]] && echo "vide"                 # vide
$ n=5; (( n > 3 )) && echo "grand"                   # grand
$ f="notes.txt"; [[ $f == *.txt ]] && echo "texte"   # texte : motif dans [[ ]]
$ [[ -n "$HOME" && -d "$HOME" ]] && echo "home ok"   # home ok
```

### Pièges

- Toujours quotter la variable côté gauche dans `[ ]` (`[ -z "$x" ]`) : avec `[[ ]]` ce n'est pas requis mais ça reste une bonne habitude.
- Dans `[ ]`, utiliser `<` `>` ou `==` avec motif ne marche pas comme en `[[ ]]` : `[ "$a" \< "$b" ]` exige un antislash.
- Les nombres se comparent avec `-eq`/`(( ))` : `[ "5" > "10" ]` compare des **chaînes** et dit vrai à tort.

---

## `for`

**À quoi ça sert** : répéter un bloc pour chaque élément d'une liste.

**Comment ça marche** : `for VAR in LISTE; do ...; done` assigne chaque élément de la liste à `VAR` tour après tour. La liste peut être une expansion d'accolades, un glob (`*.txt`), le résultat d'une commande `$(...)` ou des mots littéraux. Il existe aussi la forme C : `for ((i=0; i<10; i++))`.

Syntaxe : `for VAR in LISTE; do COMMANDES; done`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `VAR` | Variable de boucle | `for f in *.txt; ...` |
| `in LISTE` | Éléments à parcourir (mots, globs, `$()`) | `for i in 1 2 3; ...` |
| `{1..10}` | Plage numérique (accolades) | `for i in {1..10}; ...` |
| `{debut..fin..pas}` | Plage avec pas (bash 4+) | `for i in {0..20..5}; ...` |
| `for ((...))` | Forme arithmétique type C | `for ((i=0;i<5;i++)); ...` |
| `$@` / `"$@"` | Parcourt les arguments du script | `for a in "$@"; ...` |

### Exemples commentés

```bash
$ for i in 1 2 3; do echo "tour $i"; done        # tour 1 / tour 2 / tour 3
$ for f in /tmp/*.txt; do echo "$f"; done        # chaque .txt, même s'il y a des espaces
$ for ((i=0; i<3; i++)); do echo "i=$i"; done    # i=0 / i=1 / i=2
$ for fruit in $(cat /tmp/fruits.txt); do echo "$fruit"; done   # mot à mot (voir pièges)
```

### Pièges

- Ne parcourez **jamais** la sortie de `ls` : les noms avec espaces cassent la boucle. Utilisez un glob (`for f in *.txt`) ou `find -exec`/`-print0 | xargs -0`.
- `for f in $(cat fichier)` découpe sur les espaces ET les sauts de ligne : pour ligne à ligne, utilisez `while read -r`.
- Boucle infinie involontaire : `for f in $(seq 1 3)` vs `{1..3}` — vérifiez la syntaxe avant de lancer.

---

## `while` / `until`

**À quoi ça sert** : répéter tant qu'une condition est vraie (`while`) ou jusqu'à ce qu'elle le devienne (`until`).

**Comment ça marche** : `while COND; do ...; done` évalue `COND` avant chaque tour et continue tant que le code de sortie est 0 ; `until` continue tant qu'il est non nul. La condition est une commande quelconque : `[[ ]]`, `read`, un ping... Une boucle sans condition de sortie est infinie (`while true`).

Syntaxe : `while COND; do COMMANDES; done` — `until COND; do COMMANDES; done`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `COND` | Commande testée avant chaque tour | `while [[ $i -lt 3 ]]; ...` |
| `read -r ligne` | Lecture d'un flux ligne à ligne | `while read -r l; do ...; done < f` |
| `true` / `:` | Condition toujours vraie (boucle infinie) | `while true; do ...; done` |
| `(( ))` | Condition arithmétique | `while (( n > 0 )); ...` |
| `sleep N` | Rythme la boucle (surveillance) | `while :; do cmd; sleep 5; done` |

### Exemples commentés

```bash
$ i=0; while (( i < 3 )); do echo "i=$i"; (( i++ )); done   # i=0, i=1, i=2
$ while read -r ligne; do echo "-> $ligne"; done < /tmp/fruits.txt   # fichier ligne à ligne
$ n=5; until (( n == 0 )); do echo "$n"; (( n-- )); done    # 5 4 3 2 1
```

### Pièges

- `(( i++ ))` retourne 1 quand `i` valait 0 (valeur de l'expression) : avec `set -e`, préférez `(( i++ )) || true` ou `i=$((i+1))`.
- Le corps d'un `while` dans un **tube** tourne dans un sous-shell : les variables créées sont perdues. Utilisez la redirection `< fichier` (voir `09-pieges.md`).
- Oublier de faire varier la condition (`(( i++ ))`) donne une boucle infinie ; Ctrl+C pour sortir.

---

## `case`

**À quoi ça sert** : aiguiller sur plusieurs valeurs possibles, plus lisible qu'une cascade de `elif`.

**Comment ça marche** : `case VAL in motif) ... ;;` compare `VAL` à chaque motif de haut en bas et exécute le **premier** bloc correspondant (les suivants sont ignorés). Les motifs utilisent les globs (`*`, `?`, `[abc]`, `a|b`). `esac` ferme le bloc ; `*)` est le cas par défaut.

Syntaxe : `case VAL in motif) CMD;; motif2) CMD;; *) CMD;; esac`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `VAL` | Valeur testée (souvent `$1` ou une variable) | `case "$1" in` |
| `motif)` | Branche correspondant au motif | `start) ... ;;` |
| `a\|b)` | Plusieurs motifs pour une branche | `-h\|--help) usage;;` |
| `*` | Motif attrape-tout (défaut) | `*) echo "inconnu";;` |
| `;;` | Fin de branche (obligatoire) | `echo ok;;` |
| `;&` / `;;&` | Continuer dans la branche suivante (bash 4+) | rarement utilisé |

### Exemples commentés

```bash
$ cat > /tmp/case.sh <<'EOF'
#!/usr/bin/env bash
case "$1" in
  start)  echo "démarrage" ;;
  stop)   echo "arrêt" ;;
  -h|--help) echo "usage: $0 {start|stop}" ;;
  *)      echo "commande inconnue: $1" ;;
esac
EOF
$ bash /tmp/case.sh start        # démarrage
$ bash /tmp/case.sh -h           # usage: /tmp/case.sh {start|stop}
$ bash /tmp/case.sh xyz          # commande inconnue: xyz
```

### Pièges

- Oublier `;;` est l'erreur de syntaxe n°1 du `case`.
- Les motifs sont des globs, pas des regex : `*.txt` oui, `^a.*$` non (ou passez par `if [[ =~ ]]`).
- Toujours un cas `*)` pour les valeurs imprévues, surtout sur des arguments utilisateur.

---

## `break` / `continue`

**À quoi ça sert** : sortir d'une boucle (`break`) ou sauter au tour suivant (`continue`).

**Comment ça marche** : `break` termine immédiatement la boucle englobante ; `continue` saute le reste du corps et passe à l'itération suivante. Avec un nombre (`break 2`), ils agissent sur N niveaux de boucles imbriquées. Codes de sortie 0.

Syntaxe : `break [N]` — `continue [N]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Agit sur la boucle la plus interne | `break` |
| `N` | Agit sur N niveaux de boucles imbriquées | `break 2` |

### Exemples commentés

```bash
$ for i in 1 2 3 4 5; do [ "$i" -eq 3 ] && break; echo "$i"; done     # 1 2 (sort à 3)
$ for i in 1 2 3; do [ "$i" -eq 2 ] && continue; echo "$i"; done      # 1 3 (saute 2)
$ for i in 1 2; do for j in a b c; do [ "$j" = b ] && break; echo "$i$j"; done; done   # 1a 2a
```

### Pièges

- `[ cond ] && break` dans un `while` avec `set -e` : quand la condition est fausse, `[ ]` retourne 1 et `set -e` arrête le script. Préférez `if [ cond ]; then break; fi`.
- `break`/`continue` ne marchent que dans une boucle : hors boucle, erreur `break: only meaningful in a for, while or until loop`.
