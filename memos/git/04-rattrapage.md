# 04 — Rattrapage : corriger ses erreurs

Annuler, restaurer, retrouver : les commandes pour se sortir de presque tout.

## `git restore`

- **À quoi ça sert** : annuler des modifications dans la copie de travail ou désindexer des fichiers (l'alternative moderne et sûre aux usages de `checkout`/`reset`).
- **Comment ça marche** : par défaut, restaure la copie de travail depuis l'index (annule les modifications non indexées) ; avec `--staged`, désindexe les fichiers (l'index est réaligné sur HEAD) sans toucher au fichier. ⚠️ Les modifications annulées dans la copie de travail sont **définitivement perdues**.

Syntaxe : `git restore [OPTIONS] CHEMINS...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `CHEMINS...` | Fichiers à restaurer | `git restore app.py` |
| `--staged` | Désindexer (l'index revient à HEAD, le fichier garde ses modifications) | `git restore --staged app.py` |
| `--source=<ref>` | Restaurer depuis un commit précis plutôt que l'index | `git restore --source=abc1234 app.py` |
| `--worktree` | Cibler explicitement la copie de travail (défaut) | `git restore --worktree .` |
| `-s <ref>` | Raccourci de `--source` | `git restore -s HEAD~1 app.py` |
| `.` | Restaurer tout le dossier courant | `git restore .` |

### Exemples commentés

```bash
# J'ai modifié app.py par erreur : revenir à la dernière version indexée
git restore app.py

# J'ai fait git add sur le mauvais fichier : le désindexer SANS perdre les modifications
git restore --staged app.py

# Tout jeter dans le dossier courant (⚠️ pertes définitives des modifs)
git restore .
```

### Pièges

- ⚠️ `git restore <fichier>` **détruit** les modifications non commitées du fichier, sans passer par la corbeille. Si le fichier était commité au moins une fois, le reflog et les commits permettent de récupérer ; sinon, perdu.
- `--staged` ne touche pas au fichier : c'est le contraire de l'intuition de beaucoup de débutants.

## `git reset`

- **À quoi ça sert** : déplacer la branche courante (et éventuellement l'index et la copie de travail) vers un commit donné — pour "défaire" des commits non poussés.
- **Comment ça marche** : `git reset <commit>` fait pointer la branche sur `<commit>` ; les trois modes diffèrent par ce qu'ils font de l'index et de la copie de travail. Le commit déplacé n'est pas supprimé : il reste récupérable via le reflog.

Syntaxe : `git reset [OPTIONS] [<commit>]`

### Les trois modes

| Mode | Branche | Index | Copie de travail | Usage typique |
|---|---|---|---|---|
| `--soft` | recule | conservé (différences re-stageées) | intacte | Refaire les derniers commits : tout reste prêt à recommmitter |
| `--mixed` (défaut) | recule | réaligné sur le commit | intacte | Défaire un commit et désindexer, mais garder le travail |
| `--hard` | recule | réaligné | **écrasée** par le commit | Tout effacer, revenir à l'état exact d'un commit |

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `--soft <commit>` | Recule la branche, garde index + fichiers (tout re-stageé) | `git reset --soft HEAD~1` |
| `--mixed <commit>` | Recule la branche, désindexe, garde les fichiers (défaut) | `git reset HEAD~2` |
| `--hard <commit>` | Recule la branche et écrase index + fichiers | `git reset --hard abc1234` |
| `<commit>` | Défaut : `HEAD` (désindexe uniquement) | `git reset` |
| `--hard origin/main` | Aligner exactement sa branche sur le remote | `git reset --hard origin/main` |

### Exemples commentés

```bash
# J'ai commité trop vite : défaire le commit, garder les fichiers indexés pour recommencer
git reset --soft HEAD~1

# Défaire les 2 derniers commits mais garder tout mon travail (fichiers intacts, désindexés)
git reset --mixed HEAD~2

# Tout annuler : revenir exactement à ce qu'il y a sur le serveur
# ⚠️ détruit TOUTES les modifications locales non commitées
git fetch
git reset --hard origin/main
```

### Pièges

- ⚠️ `--hard` est la seule commande de cette fiche qui détruit réellement des modifications : jamais sans avoir vérifié `git status` et, au besoin, stashé.
- Ne jamais `reset` (ni `--hard` ni `--soft` sur des commits partagés) une branche poussée : utiliser `revert` dans ce cas.
- `git reset --hard` n'efface pas les fichiers non suivis : pour tout nettoyer, `git clean -fd` (à utiliser avec précaution, `-n` pour simuler).

## `git revert`

- **À quoi ça sert** : annuler un commit **déjà publié** en créant un nouveau commit qui applique le diff inverse.
- **Comment ça marche** : Git calcule le diff du commit visé, l'applique en sens inverse et crée un nouveau commit ; l'historique ancien n'est jamais modifié. C'est la méthode sûre sur une branche partagée : aucun sha existant ne change.

Syntaxe : `git revert [OPTIONS] <commit>...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<commit>` | Commit à annuler (sha, `HEAD`, `HEAD~1`...) | `git revert abc1234` |
| `-n` / `--no-commit` | Appliquer l'annulation dans l'index sans committer | `git revert -n abc1234` |
| `--continue` | Terminer après résolution de conflit | `git revert --continue` |
| `--abort` | Annuler l'opération | `git revert --abort` |
| `A^..B` | Annuler une plage de commits | `git revert abc1234^..def5678` |
| `--no-edit` | Ne pas ouvrir l'éditeur de message | `git revert --no-edit abc1234` |

### Exemples commentés

```bash
# Le commit abc1234 a cassé la prod et est déjà poussé : l'annuler proprement
git revert abc1234
git push

# Annuler le dernier commit sans ouvrir l'éditeur
git revert --no-edit HEAD

# Annuler plusieurs commits, en un seul commit d'annulation
git revert --no-commit abc1234 def5678
git commit -m "Annule les commits abc1234 et def5678"
```

### Pièges

- `revert` d'un commit de merge exige `-m 1` (choisir le parent à "revenir") : `git revert -m 1 <sha-du-merge>`.
- Annuler un commit ne fait pas disparaître ses modifications de l'historique : le commit reste visible, avec un commit d'annulation au-dessus.
- `revert` puis re-push du même code : penser à ne pas re-commettre le bug.

## `git reflog`

- **À quoi ça sert** : consulter le journal de tous les déplacements de HEAD, y compris les commits "perdus" (reset, rebase, branche supprimée) — le filet de sécurité ultime.
- **Comment ça marche** : Git enregistre localement chaque changement de HEAD (`HEAD@{0}` = plus récent) ; ces entrées sont conservées ~90 jours par défaut. Un commit qui "disparaît" reste récupérable par son sha tant que le reflog le référence. Le reflog est **local** : il ne se pousse pas et ne sauve pas ce qui n'a jamais été commité.

Syntaxe : `git reflog [OPTIONS] [<référence>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (sans argument) | Journal des déplacements de HEAD | `git reflog` |
| `<référence>` | Journal d'une branche précise | `git reflog main` |
| `HEAD@{n}` | L'état de HEAD à la n-ième entrée | `git show HEAD@{2}` |
| `--date=iso` | Afficher les dates réelles | `git reflog --date=iso` |
| `expire --all --dry-run` | Voir ce que le GC supprimerait | `git reflog expire --all --dry-run` |

### Exemples commentés

```bash
# J'ai fait un reset --hard par erreur : retrouver où j'étais
git reflog
# ex. sortie :
# 4d5e6f7 HEAD@{0}: reset: moving to HEAD~2
# a1b2c3d HEAD@{1}: commit: Mon travail important

# Revenir à l'état d'avant le reset (le commit "perdu" a1b2c3d)
git reset --hard HEAD@{1}

# Ou créer une branche de sauvetage sur ce commit
git branch rescue a1b2c3d
```

### Pièges

- Le reflog ne sauve que ce qui a été **commité** : des fichiers jamais ajoutés ne sont nulle part.
- Le ramasse-miettes (`git gc`) purge les entrées expirées : ne tardez pas trop pour récupérer.
- Le reflog d'un dépôt cloné ne contient que votre propre activité locale, pas celle du serveur.

## `git commit --amend`

- **À quoi ça sert** : remplacer le dernier commit par une nouvelle version (message corrigé, fichiers oubliés ajoutés).
- **Comment ça marche** : Git crée un **nouveau** commit qui remplace le dernier (nouveau sha, l'ancien reste dans le reflog). Si le commit a déjà été poussé, le push exigera `--force-with-lease` : à réserver aux commits pas encore partagés.

Syntaxe : `git commit --amend [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (sans autre option) | Ouvrir l'éditeur pour corriger le message | `git commit --amend` |
| `-m "<msg>"` | Remplacer le message directement | `git commit --amend -m "Nouveau message"` |
| `--no-edit` | Garder le message, ne prendre que les fichiers indexés | `git commit --amend --no-edit` |
| (fichiers addés avant) | Ajouter des fichiers oubliés au commit | `git add oubli.txt && git commit --amend --no-edit` |
| `--reset-author` | Réattribuer l'auteur avec la config actuelle | `git commit --amend --reset-author --no-edit` |

### Exemples commentés

```bash
# Corriger une faute dans le message du dernier commit
git commit --amend -m "Ajout de la fonction parse (corrigé)"

# J'ai oublié un fichier dans le dernier commit
git add oubli.txt
git commit --amend --no-edit

# Mauvais e-mail dans le commit : réattribuer avec la config actuelle
git commit --amend --reset-author --no-edit
```

### Pièges

- ⚠️ Ne jamais amender un commit déjà poussé et partagé : les collègues divergent, il faut un force-push.
- `--amend` sans fichiers indexés ne change que le message ; avec fichiers indexés, il les **ajoute** au commit — relire `git status` avant.

## `git bisect`

- **À quoi ça sert** : retrouver par recherche dichotomique le commit exact qui a introduit un bug.
- **Comment ça marche** : vous désignez un commit "bon" et un commit "mauvais" ; Git vous place au milieu, vous testez, vous répondez `good`/`bad`, et il divise l'intervalle jusqu'à isoler le commit fautif (log n, pas n tests). `git bisect reset` pour revenir à la branche d'origine.

Syntaxe : `git bisect [start|bad|good|reset|run|skip] [ARGS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `start [bad [good]]` | Lancer la recherche entre deux bornes | `git bisect start HEAD v1.0.0` |
| `bad [commit]` | Déclarer l'état actuel (ou un commit) comme fautif | `git bisect bad` |
| `good [commit]` | Déclarer l'état actuel (ou un commit) comme correct | `git bisect good` |
| `skip` | Commit non testable : Git le contourne | `git bisect skip` |
| `run <cmd>` | Automatiser avec un script qui retourne 0 = bon | `git bisect run npm test` |
| `reset` | Terminer et revenir à la branche d'origine | `git bisect reset` |

### Exemples commentés

```bash
# Le bug est là aujourd'hui (HEAD) mais pas en v1.0.0
git bisect start HEAD v1.0.0

# À chaque étape : tester, puis dire à Git
git bisect bad    # le bug est présent
git bisect good   # le bug n'est pas présent
# ... jusqu'à : "abc1234 is the first bad commit"

# Version automatisée : un test qui échoue = commit fautif
git bisect start HEAD v1.0.0
git bisect run pytest tests/test_regression.py

# Toujours terminer par :
git bisect reset
```

### Pièges

- Oublier `git bisect reset` vous laisse dans un état "détaché" sur un commit ancien : tout commit serait perdu au prochain switch.
- `bisect run` exige un script dont le code de sortie suit la convention : 0 = bon, 1-124 = mauvais, 125 = skip.
- Marquer un commit `good`/`bad` par erreur ? `git bisect log` puis corriger le journal avec `git bisect replay`.
