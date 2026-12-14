# 01 — Bases de Git

Créer un dépôt, suivre des fichiers, committer et inspecter l'historique.

## `git init`

- **À quoi ça sert** : transformer un dossier existant en dépôt Git (ou en créer un nouveau).
- **Comment ça marche** : crée un sous-dossier caché `.git/` contenant toute la base de données du dépôt (objets, index, historique). Le dossier devient un dépôt mais aucun fichier n'est encore suivi ; le code de sortie est 0 en cas de succès, 128 si le dossier est déjà un dépôt (sauf avec `--force`).

Syntaxe : `git init [OPTIONS] [DOSSIER]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `DOSSIER` | Dossier dans lequel initialiser (créé s'il n'existe pas) ; défaut : dossier courant | `git init mon-projet` |
| `-b <nom>` | Nomme la branche initiale (sinon `master` ou valeur de `init.defaultBranch`) | `git init -b main` |
| `--bare` | Crée un dépôt sans copie de travail (serveur) | `git init --bare repo.git` |
| `--separate-git-dir` | Place le dossier `.git` ailleurs que dans le projet | `git init --separate-git-dir=../cfg` |

### Exemples commentés

```bash
# Créer un dépôt "demo" avec la branche initiale "main"
git init -b main demo

# Entrer dans le dépôt
cd demo

# Vérifier : le dossier .git existe et git répond
ls -a && git status
```

### Pièges

- `git init` dans un sous-dossier d'un dépôt existant crée un dépôt imbriqué : le parent ne suit pas ses fichiers. Vérifier avec `git rev-parse --show-toplevel`.
- `--bare` s'utilise uniquement pour des dépôts "serveur" : jamais pour travailler.

## `git clone`

- **À quoi ça sert** : copier un dépôt distant complet (historique + branches) dans un nouveau dossier local.
- **Comment ça marche** : télécharge tous les objets, crée le dossier, positionne `origin` comme remote et crée une branche locale qui suit la branche par défaut du distant. Retourne 0 en succès ; en échec (URL invalide, droits), il affiche l'erreur et nettoie le dossier partiellement créé.

Syntaxe : `git clone [OPTIONS] URL [DOSSIER]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `URL` | Adresse du dépôt (HTTPS, SSH, ou chemin local) | `git clone https://github.com/user/repo.git` |
| `DOSSIER` | Nom du dossier de destination ; défaut : nom du dépôt | `git clone URL mon-dossier` |
| `-b <branche>` | Ne checkout que cette branche comme branche courante | `git clone -b dev URL` |
| `--depth <n>` | Clone superficiel : ne garde que les `n` derniers commits | `git clone --depth 1 URL` |
| `--recurse-submodules` | Clone aussi les sous-modules | `git clone --recurse-submodules URL` |
| `--single-branch` | Ne récupère l'historique que d'une seule branche | `git clone --single-branch -b main URL` |

### Exemples commentés

```bash
# Cloner un dépôt public dans le dossier courant
git clone https://github.com/octocat/Hello-World.git

# Cloner et renommer le dossier local
git clone https://github.com/octocat/Hello-World.git hw

# Voir le remote configuré automatiquement
cd hw && git remote -v
```

### Pièges

- Un clone superficiel (`--depth`) ne permet pas de pousser ni de voir l'historique complet ; `git fetch --unshallow` pour le compléter.
- Cloner un dossier local copie l'URL en dur dans `origin` : modifier avec `git remote set-url`.

## `git status`

- **À quoi ça sert** : afficher l'état courant : branche active, fichiers modifiés, fichiers en attente de commit, fichiers non suivis.
- **Comment ça marche** : compare l'index, le HEAD et la copie de travail. Code de sortie 0 même s'il y a des modifications ; `--porcelain` donne une sortie stable pour les scripts.

Syntaxe : `git status [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-s` / `--short` | Sortie compacte, une ligne par fichier | `git status -s` |
| `--porcelain` | Sortie machine-stable (idem `-s` sans alias couleur) | `git status --porcelain` |
| `-b` | Inclut la branche et son avancement sur le remote | `git status -sb` |
| `--ignored` | Affiche aussi les fichiers ignorés | `git status --ignored` |

### Exemples commentés

```bash
# État détaillé
git status

# Version compacte : "??" = non suivi, "M " = modifié et indexé, " M" = modifié non indexé
git status -s

# Script : compter les fichiers non suivis
git status --porcelain | grep -c '^??'
```

### Pièges

- Un fichier ignoré par `.gitignore` n'apparaît pas : croire que `git status` est "propre" alors que le build n'est pas ignoré est classique. Utiliser `git status --ignored`.
- `git status` est lent sur les très gros dépôts : activer `core.fsmonitor` (Windows/Mac) pour accélérer.

## `git add`

- **À quoi ça sert** : ajouter des fichiers à l'index (zone de staging) pour les inclure dans le prochain commit.
- **Comment ça marche** : enregistre l'état actuel des fichiers indiqués dans l'index ; le commit prendra l'index, pas la copie de travail. Retourne 0 en succès, 1 si un chemin n'existe pas.

Syntaxe : `git add [OPTIONS] CHEMINS...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `CHEMINS...` | Fichiers ou dossiers à indexer (récursif pour un dossier) | `git add src/main.py` |
| `-A` / `--all` | Indexe toutes les modifications de tout le dépôt (ajouts, modifs, suppressions) | `git add -A` |
| `-p` / `--patch` | Mode interactif : choisir morceau par morceau | `git add -p` |
| `-u` | Indexe seulement les fichiers déjà suivis (modifs + suppressions) | `git add -u` |
| `-f` / `--force` | Force l'ajout d'un fichier ignoré | `git add -f config.local` |
| `-n` / `--dry-run` | Montre ce qui serait ajouté sans le faire | `git add -n .` |

### Exemples commentés

```bash
# Indexer un fichier précis
git add notes.md

# Indexer tout le dossier src
git add src/

# Indexer toutes les modifications du dépôt (y compris suppressions)
git add -A

# Indexer sélectivement : valider l'historique "propre" morceau par morceau
git add -p
```

### Pièges

- `git add .` est relatif au dossier courant, `git add -A` au dépôt entier : depuis un sous-dossier, les deux ne donnent pas le même résultat.
- Réindexer un fichier après l'avoir modifié : sinon le commit contient la version d'avant l'indexation.

## `git commit`

- **À quoi ça sert** : enregistrer le contenu de l'index comme un nouveau commit dans l'historique de la branche courante.
- **Comment ça marche** : crée un objet commit pointant vers l'arbre de l'index, avec parent = HEAD courant, puis avance la branche sur ce commit. Sans message (`-m` absent), Git ouvre l'éditeur et avorte si le message est vide (code de sortie 1).

Syntaxe : `git commit [OPTIONS] [-- CHEMINS...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-m "<message>"` | Fournir le message directement (plusieurs `-m` = paragraphes) | `git commit -m "Ajout du login"` |
| `-a` | Indexer automatiquement les fichiers suivis modifiés avant de committer | `git commit -am "Fix bug"` |
| `--amend` | Remplacer le dernier commit (voir 04-rattrapage.md) | `git commit --amend -m "Nouveau msg"` |
| `-m -m` | Premier `-m` = titre, second = corps du message | `git commit -m "Titre" -m "Détails"` |
| `--allow-empty` | Créer un commit sans changement (repères, CI) | `git commit --allow-empty -m "Trigger CI"` |
| `--dry-run` | Simuler le commit | `git commit --dry-run` |

### Exemples commentés

```bash
# Commit simple avec message
git commit -m "Ajout de la fonction parse"

# Commit de tous les fichiers suivis modifiés (pas les nouveaux)
git commit -am "Corrige le test unitaire"

# Message avec titre et corps
git commit -m "Refactorise le parser" -m "Extrait la logique de tokenisation dans tokenize()."
```

### Pièges

- `-a` n'ajoute pas les fichiers nouveaux (non suivis) : ils restent dehors.
- Committer avec un e-mail mal configuré écrit un auteur faux dans l'historique — vérifier `git config user.email` avant le premier commit (voir 06-config.md).

## `git log`

- **À quoi ça sert** : parcourir l'historique des commits de la branche courante (ou d'un chemin/fichier).
- **Comment ça marche** : affiche les commits depuis HEAD en remontant, triés par parenté, un par ligne par défaut ; chaque option de format change la présentation mais pas le contenu parcouru. Code de sortie 0, même s'il n'y a rien à afficher.

Syntaxe : `git log [OPTIONS] [CHEMIN]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-n <n>` | Limiter aux n derniers commits | `git log -5` |
| `--oneline` | Une ligne par commit (sha court + titre) | `git log --oneline` |
| `--graph --all` | Dessiner le graphe de toutes les branches | `git log --graph --all --oneline` |
| `-p` | Inclure le diff de chaque commit | `git log -p fichier.py` |
| `--follow CHEMIN` | Suivre les renommages d'un fichier | `git log --follow -- src/app.py` |
| `--since` / `--author` | Filtrer par date ou auteur | `git log --since="2 weeks ago"` |
| `--stat` | Afficher les stats de fichiers par commit | `git log --stat` |

### Exemples commentés

```bash
# Historique compact avec graphe (l'alias le plus utile au quotidien)
git log --oneline --graph --all --decorate

# Qui a changé quoi dans un fichier, avec le diff
git log -p --follow src/app.py

# Les commits de la dernière semaine
git log --since="1 week ago" --oneline
```

### Pièges

- `git log fichier` s'arrête au dernier renommage sans `--follow` : l'historique semble "truncaté".
- Sur une branche en avance sur le remote, `git log origin/main..HEAD` montre exactement les commits pas encore poussés.

## `git diff`

- **À quoi ça sert** : afficher les différences entre la copie de travail, l'index et les commits.
- **Comment ça marche** : sans argument, compare copie de travail vs index ; `--staged` compare index vs HEAD ; avec deux refs, compare les deux. Sortie au format "unified diff" ; code de sortie 0 (comparaison faite) même si vide, 1 uniquement en mode `--exit-code`.

Syntaxe : `git diff [OPTIONS] [<commit>] [<commit>] [-- CHEMINS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (sans argument) | Diff copie de travail ↔ index (ce qui n'est PAS encore indexé) | `git diff` |
| `--staged` / `--cached` | Diff index ↔ HEAD (ce qui SERA commité) | `git diff --staged` |
| `A B` | Diff entre deux commits ou branches | `git diff main dev` |
| `CHEMIN` | Limiter le diff à un fichier ou dossier | `git diff -- src/app.py` |
| `--stat` | Résumé chiffré (fichiers touchés, +/-) | `git diff --stat` |
| `--word-diff` | Diff mot à mot au lieu de ligne à ligne | `git diff --word-diff` |

### Exemples commentés

```bash
# Ce que j'ai modifié mais pas encore indexé
git diff

# Ce que je m'apprête à committer
git diff --staged

# Toutes les différences entre ma branche et main
git diff main...HEAD --stat
```

### Pièges

- `git diff main...HEAD` (trois points) compare depuis le point de divergence, `git diff main HEAD` compare les états actuels : deux résultats différents.
- Après `git add`, `git diff` paraît vide : le diff est passé côté `--staged`.

## `git show`

- **À quoi ça sert** : afficher le détail d'un objet Git : un commit (message + diff), un tag, un blob ou un arbre.
- **Comment ça marche** : prend une référence (sha, `HEAD`, `HEAD~1`, tag) et affiche son contenu ; sans argument, montre le commit HEAD. Le diff d'un merge commit est vide par défaut : ajouter `-m` ou `--first-parent` pour le voir.

Syntaxe : `git show [OPTIONS] <objet>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<objet>` | Référence à afficher ; défaut : `HEAD` | `git show v1.2.0` |
| `--stat` | Résumé des fichiers du commit | `git show --stat HEAD~1` |
| `-p` | Forcer le diff (défaut pour un commit) | `git show -p abc1234` |
| `<objet>:<chemin>` | Contenu d'un fichier à un commit donné | `git show HEAD:config.json` |
| `--format=...` | Personnaliser l'en-tête du commit | `git show --format="%an %ad"` |

### Exemples commentés

```bash
# Détail du dernier commit
git show

# Contenu du fichier config.json tel qu'il était au dernier commit
git show HEAD:config.json

# Ce qu'a changé un commit précis
git show 1a2b3c4 --stat
```

### Pièges

- `git show HEAD:fichier` : bien mettre le `:` sans espace, et le chemin relatif à la racine du dépôt, pas au dossier courant.
- Sur un merge commit, le diff par défaut est vide — utiliser `git show -m` pour comparer avec chaque parent.

## `.gitignore`

- **À quoi ça sert** : fichier texte listant les chemins que Git doit ignorer (ne jamais indexer ni proposer).
- **Comment ça marche** : chaque ligne est un motif (glob) ; Git évalue ces motifs à chaque `git status`/`git add`. Un fichier déjà suivi reste suivi même s'il est ajouté à `.gitignore` — il faut d'abord le retirer de l'index (`git rm --cached`).

Syntaxe : `# pas de syntaxe de commande : le fichier .gitignore à la racine du dépôt`

### Paramètres (motifs les plus utiles)

| Motif | Rôle | Exemple |
|---|---|---|
| `nom` | Ignore `nom` partout dans le dépôt | `node_modules` |
| `/chemin/` | Ancre au dossier racine du dépôt | `/build/` |
| `*.ext` | Tous les fichiers d'une extension | `*.log` |
| `dossier/**/temp` | Ignore `temp` à toute profondeur sous `dossier` | `src/**/temp` |
| `!fichier` | Négation : re-include un fichier ignoré | `!keep.log` |
| `commentaire` | Ligne commençant par `#` = commentaire | `# caches` |

### Exemples commentés

```gitignore
# Exemple de .gitignore Python
__pycache__/
*.pyc
.venv/
.env          # secrets : ne jamais committer
dist/
*.egg-info/

# Exception : on veut suivre un fixture malgré *.log
!tests/fixtures/keep.log
```

```bash
# Vérifier quel .gitignore igno un fichier donné
git check-ignore -v debug.log

# Vider les caches d'ignore (après modification du fichier)
git rm -r --cached . && git add .
```

### Pièges

- `.gitignore` ne s'applique qu'aux fichiers non suivis : un fichier déjà commité continue d'être versionné.
- Les règles des sous-répertoires peuvent avoir leur propre `.gitignore` : les règles les plus proches du fichier gagnent.
- Mettre un `.env` en `.gitignore` avant le premier commit — un secret commité reste dans l'historique.

## `git rm --cached`

- **À quoi ça sert** : retirer un fichier de l'index Git tout en le gardant sur disque (typique : arrêter de suivre un fichier désormais ignoré).
- **Comment ça marche** : supprime l'entrée du fichier de l'index ; au prochain commit, Git le considérera comme supprimé du dépôt mais le fichier physique reste intact. Sans `--cached`, `git rm` supprime aussi le fichier du disque.

Syntaxe : `git rm --cached [OPTIONS] CHEMINS...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `CHEMINS...` | Fichiers à retirer de l'index | `git rm --cached secret.env` |
| `-r` | Récursif (obligatoire pour un dossier) | `git rm -r --cached node_modules/` |
| `--cached` | Garder le fichier sur disque (indispensable ici) | — |
| `-n` / `--dry-run` | Simuler sans rien retirer | `git rm -rn --cached .` |

### Exemples commentés

```bash
# Le fichier a été commité par erreur et vient d'être ajouté à .gitignore :
# 1. L'ajouter au .gitignore
echo "secret.env" >> .gitignore

# 2. Le retirer de l'index SANS le supprimer du disque
git rm --cached secret.env

# 3. Committer le changement
git commit -m "Ne plus suivre secret.env"
```

### Pièges

- Oublier `--cached` supprime le fichier du disque : toujours vérifier deux fois.
- Le fichier reste dans l'**historique** des commits précédents : pour un secret, il faut réécrire l'historique (voir 04-rattrapage.md, `git filter-repo` ou BFG) et/ou révoquer le secret.
