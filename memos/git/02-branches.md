# 02 — Branches, merge, rebase, stash, cherry-pick

Créer et naviguer entre branches, fusionner, rejouer des commits, mettre de côté et reporter du travail.

## `git branch`

- **À quoi ça sert** : lister, créer, renommer ou supprimer des branches.
- **Comment ça marche** : une branche n'est qu'un fichier de 41 octets contenant le sha d'un commit (`refs/heads/nom`). Créer une branche est instantané ; supprimer une branche non fusionnée exige `-D` sinon Git refuse (code de sortie 1) pour éviter de perdre des commits.

Syntaxe : `git branch [OPTIONS] [NOM] [COMMIT]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `NOM` | Créer la branche `NOM` à l'endroit courant (sans changer de branche) | `git branch feature-login` |
| `NOM COMMIT` | Créer `NOM` à partir d'un commit précis | `git branch hotfix abc1234` |
| `-d` | Supprimer une branche fusionnée (sécuritaire) | `git branch -d feature-login` |
| `-D` | Supprimer une branche même non fusionnée (destructeur) | `git branch -D test-wip` |
| `-m` | Renommer la branche courante | `git branch -m main` |
| `-a` | Lister branches locales ET distantes | `git branch -a` |
| `-vv` | Lister avec sha, message et suivi remote | `git branch -vv` |
| `--merged` | Lister les branches déjà fusionnées dans la branche courante | `git branch --merged` |

### Exemples commentés

```bash
# Créer une branche sans y aller
git branch feature-login

# Lister les branches locales et leurs remotes de suivi
git branch -vv

# Supprimer une branche de travail terminée (doit être fusionnée)
git branch -d feature-login

# Renommer la branche courante
git branch -m ma-nouvelle-branche
```

### Pièges

- `git branch` crée mais ne bascule pas : utiliser `git switch -c` pour créer ET y aller.
- `-D` sur une branche avec du travail non fusionné = commits perdus (récupérables un temps via `git reflog`, voir 04-rattrapage.md).

## `git switch` / `git checkout`

- **À quoi ça sert** : changer de branche (`switch`) ou, pour `checkout`, basculer entre branches, commits et fichiers — la commande historique polyvalente.
- **Comment ça marche** : met à jour la copie de travail et déplace HEAD sur la cible ; les modifications non commitées sont transportées si elles ne gênent pas, sinon Git refuse. Code de sortie 1 en cas de conflit de fichiers non enregistrés.

Syntaxe : `git switch [OPTIONS] <branche>` / `git checkout [OPTIONS] <cible>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<branche>` | Basculer sur une branche existante | `git switch main` |
| `-c <nom>` | Créer une branche et basculer dessus | `git switch -c feature-x` |
| `-` | Retourner à la branche précédente | `git switch -` |
| `--detach <commit>` | Se placer sur un commit sans branche (état "détaché") | `git switch --detach abc1234` |
| (checkout) `-- <fichier>` | Restaurer un fichier depuis l'index (préférer `git restore`) | `git checkout -- app.py` |
| (checkout) `<commit> -- <fichier>` | Version d'un fichier depuis un commit | `git checkout abc1234 -- app.py` |

### Exemples commentés

```bash
# Créer et basculer sur une nouvelle branche
git switch -c feature-login

# Basculer sur une branche existante
git switch main

# Revenir en arrière d'un coup
git switch -

# Consulter le code tel qu'il était au commit abc1234 (sans rien modifier)
git switch --detach abc1234
# ... puis revenir
git switch main
```

### Pièges

- "detached HEAD" : on est sur un commit, pas une branche — tout commit sera orphelin au `switch`. Créer une branche avant de travailler.
- `git checkout <fichier>` et `git checkout <branche>` se ressemblent : préfixer les fichiers de `--` pour lever l'ambiguïté (`git checkout main -- app.py`).
- Basculer avec des fichiers modifiés non commités peut échouer : committer ou `stash` avant.

## `git merge`

- **À quoi ça sert** : intégrer les modifications d'une branche dans la branche courante, en créant un commit de fusion si nécessaire.
- **Comment ça marche** : Git cherche l'ancêtre commun aux deux branches, applique les différences et met à jour la copie de travail. Si l'historique est linéaire et que l'ancêtre est direct, il fait un *fast-forward* (simple déplacement du pointeur) ; sinon il crée un commit de fusion à deux parents. En cas de conflit, il marque les fichiers, code de sortie 1, et attend une résolution manuelle.

Syntaxe : `git merge [OPTIONS] <branche>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<branche>` | Branche à fusionner DANS la branche courante | `git merge feature-login` |
| `--no-ff` | Forcer un commit de fusion même si un fast-forward est possible | `git merge --no-ff feature-x` |
| `--ff-only` | Refuser de fusionner si ce n'est pas un fast-forward (prudent) | `git merge --ff-only origin/main` |
| `--abort` | Annuler une fusion en cours et revenir à l'état d'avant | `git merge --abort` |
| `--continue` | Terminer la fusion après résolution des conflits | `git merge --continue` |
| `-m "<msg>"` | Message du commit de fusion | `git merge -m "Fusion feature-x" feature-x` |
| `--squash` | Ramener les changements en un seul jeu de modifications indexé, sans commit de fusion | `git merge --squash feature-x` |

### Exemples commentés

```bash
# Fusionner feature-login dans main (créer un commit de fusion, garder la trace de la branche)
git switch main
git merge --no-ff feature-login -m "Fusionne feature-login"

# Cas fast-forward : main n'a pas bougé, la fusion est un simple décalage de pointeur
git merge feature-login

# Mettre de côté un conflit pour revenir plus tard
git merge feature-login   # CONFLICT...
git merge --abort
```

### Conflits : résolution en 4 étapes

```bash
# 1. Lister les fichiers en conflit
git status
# 2. Ouvrir chaque fichier et choisir entre <<<<<<< ======= >>>>>>>
# 3. Indexer la résolution
git add fichier-en-conflit
# 4. Conclure la fusion
git commit            # ou : git merge --continue
```

### Pièges

- *Fast-forward* silencieux : sans `--no-ff`, une petite branche disparaît de l'historique (pas de commit de fusion). Beaucoup d'équipes forcent `--no-ff` pour garder la trace.
- En conflit, ne jamais committer sans avoir retiré les marqueurs `<<<<<<<` : le code ne compilerait pas.
- `git merge --abort` est impossible s'il y avait des fichiers modifiés non enregistrés avant la fusion.

## `git rebase`

- **À quoi ça sert** : rejouer les commits de la branche courante sur une nouvelle base, pour obtenir un historique linéaire.
- **Comment ça marche** : Git détache les commits de la branche, puis les réapplique un par un sur la cible — en créant de **nouveaux shas**. Un conflit à chaque commit rejoué arrête le processus : on résout, `git rebase --continue`, jusqu'au bout. Ne jamais rebaser une branche partagée (poussée) dont d'autres dépendent.

Syntaxe : `git rebase [OPTIONS] [<base>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<base>` | Nouvelle base : la branche (ou commit) sur laquelle rejouer | `git rebase main` |
| `-i` / `--interactive` | Éditer la liste des commits (reorder, squash, fixup, reword) | `git rebase -i HEAD~3` |
| `--continue` | Poursuivre après résolution d'un conflit | `git rebase --continue` |
| `--abort` | Tout annuler, revenir à l'état d'avant le rebase | `git rebase --abort` |
| `--onto <cible>` | Rejouer les commits sur une autre base que l'upstream | `git rebase --onto main feature-x` |
| `--autosquash` | Réordonner automatiquement les commits `fixup!` | `git rebase -i --autosquash main` |

### Exemples commentés

```bash
# Mettre à jour ma branche feature avec les derniers changements de main
git switch feature-login
git rebase main
# -> historique linéaire : feature-login joué "après" main

# Nettoyer ses propres commits avant de pousser : fusionner les 3 derniers en 1
git rebase -i HEAD~3
#   Dans l'éditeur : garder "pick" sur le 1er, mettre "squash" sur les suivants

# Annuler un rebase en cours de route (aucune perte)
git rebase --abort
```

### Pourquoi et quand rebase ?

| Situation | Recommandé |
|---|---|
| Mettre à jour sa branche privée avec `main` | `git rebase main` (historique linéaire propre) |
| Intégrer le travail d'un collègue dans une branche partagée | `git merge` (ne réécrit pas l'historique) |
| Nettoyer ses commits avant d'ouvrir une PR | `git rebase -i` sur sa propre branche |
| Rattraper `origin/main` après un `git pull` en merge parasite | `git pull --rebase` (voir 03-remotes.md) |

**Règle d'or** : ne jamais rebaser une branche que d'autres personnes ont pu récupérer (poussée, PR en cours), car les shas changent et leurs copies divergent.

### Pièges

- Conflit pendant le rebase : on résout **puis** `git add` et `git rebase --continue` — pas de `git commit` (il ferait diverger).
- Un rebase réécrit les shas : pousser ensuite exige `--force-with-lease` (voir 03-remotes.md).
- `git rebase --abort` annule tout, même après plusieurs conflits résolus : c'est le filet de sécurité.

## `git stash`

- **À quoi ça sert** : mettre de côté rapidement les modifications non commitées pour travailler sur autre chose, puis les récupérer.
- **Comment ça marche** : `stash push` enregistre l'état de la copie de travail et de l'index dans une pile de commits spéciaux et **nettoie** la copie de travail ; `stash pop` réapplique le dernier stash et le retire de la pile. Les stash survivent aux changements de branche.

Syntaxe : `git stash [push|pop|list|drop|apply] [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `push [-m "<msg>"]` | Stasher les modifications avec un message | `git stash push -m "WIP login"` |
| `pop` | Réappliquer le dernier stash et le retirer de la pile | `git stash pop` |
| `list` | Lister les stash (`stash@{0}` = plus récent) | `git stash list` |
| `drop [stash@{n}]` | Supprimer un stash sans l'appliquer | `git stash drop stash@{1}` |
| `apply [stash@{n}]` | Appliquer sans retirer de la pile | `git stash apply stash@{0}` |
| `-u` / `--include-untracked` | Stasher aussi les fichiers non suivis | `git stash push -u` |
| `-p` / `--patch` | Choisir interactivement quels morceaux stasher | `git stash push -p` |

### Exemples commentés

```bash
# Un bug urgent arrive pendant que je développe :
git stash push -m "WIP refactoring parser"

# Changer de branche, corriger, committer
git switch -c hotfix-urgent
# ... corrections ...
git commit -am "Fix urgent"

# Revenir et récupérer mon travail en cours
git switch feature-login
git stash pop

# Voir ce qui traîne dans la pile
git stash list
```

### Pièges

- Par défaut, les fichiers **non suivis** ne sont pas stashés : ajouter `-u` sinon ils restent en place (souvent le comportement voulu, mais surprenant).
- `pop` sur un contexte qui a changé peut créer des conflits : le stash n'est alors **pas** supprimé, il faut le régler puis `git stash drop`.
- `git stash pop` avec un mauvais index (`stash@{2}` au lieu de `stash@{0}`) est une source classique de confusion : toujours faire `git stash list` avant.

## `git cherry-pick`

- **À quoi ça sert** : copier un commit précis (par son sha) et l'appliquer comme nouveau commit sur la branche courante.
- **Comment ça marche** : Git calcule le diff du commit visé et l'applique sur HEAD, en créant un commit avec le même message mais un **nouveau sha** (le parent change). En cas de conflit, Git s'arrête : résoudre, `git add`, puis `git cherry-pick --continue`.

Syntaxe : `git cherry-pick [OPTIONS] <commit>...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<commit>` | Sha (ou référence) du commit à copier | `git cherry-pick abc1234` |
| `-x` | Ajouter "(cherry picked from commit ...)" au message (traçabilité) | `git cherry-pick -x abc1234` |
| `--continue` | Poursuivre après résolution de conflit | `git cherry-pick --continue` |
| `--abort` | Annuler l'opération en cours | `git cherry-pick --abort` |
| `-n` / `--no-commit` | Appliquer les changements dans l'index sans committer | `git cherry-pick -n abc1234` |
| `A^..B` | Une plage de commits (du fils de A à B) | `git cherry-pick abc1234^..def5678` |

### Exemples commentés

```bash
# Reporter un correctif de la branche hotfix sur main sans fusionner toute la branche
git switch main
git cherry-pick -x abc1234

# Copier une série de commits d'une branche à l'autre
git cherry-pick 1a2b3c4^..9f8e7d6
```

### Pièges

- Cherry-picker le même commit sur deux branches, puis fusionner ces branches, crée des doublons apparents (contenu identique, shas différents) : Git gère en général, mais l'historique devient confus.
- Un commit dépendant d'autres commits peut ne pas s'appliquer proprement : privilégier le merge ou le rebase pour des séries complètes.
- En conflit, la suite se fait avec `--continue`, pas `git commit`.
