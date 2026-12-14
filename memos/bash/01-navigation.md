# 01 — Navigation dans le système de fichiers

Fichier autonome : tout ce qu'il faut pour se déplacer et lister des répertoires en bash.

## `pwd`

**À quoi ça sert** : afficher le chemin absolu du répertoire courant.

**Comment ça marche** : `pwd` (print working directory) interroge le shell et écrit le chemin courant sur la sortie standard. Il retourne 0 en cas de succès. En cas de doute sur un chemin avec des liens symboliques, `pwd -P` affiche le chemin physique réel.

Syntaxe : `pwd [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Affiche le répertoire courant (logique, suit `cd`) | `pwd` |
| `-P` | Affiche le chemin physique, liens symboliques résolus | `pwd -P` |
| `-L` | Affiche le chemin logique (comportement par défaut) | `pwd -L` |

### Exemples commentés

```bash
$ pwd                      # affiche par ex. /home/alice/projets
$ cd /tmp                  # va dans /tmp
$ pwd                      # affiche /tmp
```

### Pièges

- Sur macOS, `/tmp` est un lien vers `/private/tmp` : `pwd` affiche `/tmp`, `pwd -P` affiche `/private/tmp`.

---

## `cd`

**À quoi ça sert** : changer de répertoire courant.

**Comment ça marche** : `cd` est une commande *interne* au shell (builtin), elle modifie l'environnement du shell lui-même. Elle retourne 0 si le changement a réussi, 1 sinon (répertoire inexistant, pas de droits). Sans argument, `cd` va dans le répertoire personnel (`$HOME`).

Syntaxe : `cd [RÉP]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `RÉP` | Répertoire de destination (absolu ou relatif) | `cd /var/log` |
| (aucun) | Va dans `$HOME` | `cd` |
| `-` | Retourne au répertoire précédent | `cd -` |
| `..` | Remonte d'un niveau | `cd ..` |
| `~` | Va dans le répertoire personnel | `cd ~` |

### Exemples commentés

```bash
$ cd /tmp                  # va dans /tmp
$ cd docs                  # va dans ./docs s'il existe, sinon erreur
$ cd                       # retourne dans $HOME
$ cd -                     # retourne là où on était juste avant
```

### Pièges

- `cd` échoue silencieusement dans un script si le répertoire n'existe pas : enchaînez avec `&&` (`cd /tmp && ls`) ou utilisez `set -e` (voir `04-variables.md`).
- Un chemin avec des espaces doit être quoté : `cd "Mes Documents"`, sinon bash coupe en deux arguments.

---

## `ls`

**À quoi ça sert** : lister le contenu des répertoires.

**Comment ça marche** : `ls` lit les entrées du/des répertoires donnés et les écrit sur la sortie standard, triés alphabétiquement par défaut. Code de sortie 0 en succès, 2 si un répertoire est inaccessible. C'est aussi lui qui décide de mettre en couleur selon que la sortie est un terminal ou un tube.

Syntaxe : `ls [OPTIONS] [FICHIERS...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-l` | Format long : droits, propriétaire, taille, date | `ls -l` |
| `-a` | Inclut les fichiers cachés (commençant par `.`) | `ls -a` |
| `-h` | Tailles lisibles (Ko, Mo) avec `-l` | `ls -lh` |
| `-t` | Trie par date de modification (plus récent d'abord) | `ls -lt` |
| `-r` | Inverse l'ordre de tri | `ls -rt` |
| `-R` | Récursif : descend dans les sous-répertoires | `ls -R` |
| `-1` | Une entrée par ligne | `ls -1` |
| `-S` | Trie par taille décroissante | `ls -lS` |

### Exemples commentés

```bash
$ ls                       # liste simple du répertoire courant
$ ls -la                   # tout, au format long, y compris . et ..
$ ls -lh *.txt             # détails des .txt, tailles lisibles
$ ls -lt | head            # les 10 fichiers modifiés les plus récemment
```

### Pièges

- `ls` seul ne montre pas les fichiers cachés : c'est `-a` ou `-A` (sans `.` et `..`).
- En script, préférez les globs (`for f in *.txt`) à `ls | grep` : voir `09-pieges.md`.
- Les alias interactifs (`ls --color=auto -F`) ne s'appliquent pas dans les scripts : le `ls` d'un script est nu.

---

## `mkdir`

**À quoi ça sert** : créer des répertoires.

**Comment ça marche** : `mkdir` crée chaque répertoire demandé et retourne 0 si tout a été créé. Sans `-p`, il échoue (code 1) si un répertoire parent manque ou si la cible existe déjà ; avec `-p`, il crée toute l'arborescence et ne se plaint pas si la cible existe déjà.

Syntaxe : `mkdir [OPTIONS] RÉP...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-p` | Crée les parents manquants, tolère l'existant | `mkdir -p a/b/c` |
| `-v` | Verbeux : affiche ce qui est créé | `mkdir -pv test/sous` |
| `-m MODE` | Fixe les permissions à la création | `mkdir -m 700 prive` |

### Exemples commentés

```bash
$ mkdir test                                       # crée ./test (échoue s'il existe)
$ mkdir -p projet/{src,doc,tests}                  # crée projet, src, doc, tests d'un coup
$ mkdir -p sauvegardes/2024 && echo ok            # idempotent : ok même si ça existe déjà
```

### Pièges

- `mkdir a/b` échoue si `a` n'existe pas : c'est le cas d'usage de `-p`.
- Les accolades `{src,doc}` sont une expansion bash, pas une option de `mkdir` : elles ne marchent pas dans `sh`.

---

## `tree`

**À quoi ça sert** : afficher une arborescence de répertoires sous forme d'arbre.

**Comment ça marche** : `tree` parcourt récursivement les répertoires et dessine la hiérarchie avec des barres verticales et des coins. Il affiche un récapitulatif (nb de répertoires, nb de fichiers). Ce n'est **pas** installé par défaut : `sudo apt install tree` (Debian/Ubuntu), `brew install tree` (macOS).

Syntaxe : `tree [OPTIONS] [RÉP]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-L N` | Profondeur maximale de N niveaux | `tree -L 2` |
| `-a` | Inclut les fichiers cachés | `tree -a` |
| `-d` | N'affiche que les répertoires | `tree -d` |
| `-I MOTIF` | Exclut les motifs (séparés par `\|`) | `tree -I 'node_modules\|.git'` |
| `-h` | Tailles lisibles des fichiers | `tree -h` |
| `--dirsfirst` | Liste les répertoires avant les fichiers | `tree --dirsfirst` |

### Exemples commentés

```bash
$ tree                     # arbre du répertoire courant
$ tree -L 2 projet/        # 2 niveaux seulement dans projet/
$ tree -d /etc             # uniquement les répertoires de /etc
```

### Pièges

- `tree: command not found` : il faut l'installer, ce n'est pas un builtin ni un outil standard POSIX.
- Sur une grosse arborescence (`node_modules`), `tree` sans `-L` ni `-I` peut produire des dizaines de milliers de lignes.

---

## `pushd` / `popd`

**À quoi ça sert** : empiler/dépiler des répertoires pour faire des allers-retours sans retenir les chemins.

**Comment ça marche** : `pushd RÉP` change de répertoire comme `cd`, mais empile l'ancien répertoire sur une pile gérée par le shell ; `popd` dépile et y revient ; `dirs` affiche la pile. Ce sont des builtins bash, code de sortie 0 en succès.

Syntaxe : `pushd [RÉP]` — `popd [+N|-N]` — `dirs [-v]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `RÉP` (pushd) | Répertoire de destination, l'ancien est empilé | `pushd /var/log` |
| (aucun) (pushd) | Échange les deux premiers éléments de la pile | `pushd` |
| (aucun) (popd) | Retourne au répertoire en haut de la pile | `popd` |
| `+N` (popd) | Supprime le N-ième élément (0 = sommet) de la pile | `popd +1` |
| `-v` (dirs) | Affiche la pile numérotée | `dirs -v` |

### Exemples commentés

```bash
$ pushd /tmp               # va dans /tmp, l'endroit d'où on vient est empilé
$ pushd /var/log           # va dans /var/log, pile : /var/log /tmp ...
$ popd                     # revient dans /tmp
$ popd                     # revient à l'endroit de départ
$ dirs -v                  # montre la pile numérotée
```

### Pièges

- Pour un simple aller-retour, `cd -` suffit ; `pushd`/`popd` valent pour une pile de plusieurs endroits.
- `popd` sur une pile vide affiche une erreur et retourne 1 : utile à savoir en script.
- `pushd`/`popd` n'existent pas en `sh` POSIX : les scripts `#!/bin/sh` doivent utiliser des variables.
