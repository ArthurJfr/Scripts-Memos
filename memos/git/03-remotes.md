# 03 — Dépôts distants (remotes)

Connecter un dépôt local à un dépôt distant : pousser, récupérer, gérer les divergences.

## `git remote`

- **À quoi ça sert** : lister, ajouter, renommer ou supprimer les références de dépôts distants (souvent un seul, nommé `origin`).
- **Comment ça marche** : `remote` ne touche qu'à la configuration locale (`.git/config`, section `[remote "nom"]`) : aucune connexion réseau n'est faite. Ajouter un remote crée la référence, mais ne télécharge rien tant qu'on n'a pas fait `fetch` ou `pull`.

Syntaxe : `git remote [OPTIONS] [COMMANDE] [NOM] [URL]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (sans argument) | Lister les remotes configurés | `git remote` |
| `-v` | Lister avec les URLs fetch et push | `git remote -v` |
| `add NOM URL` | Enregistrer un nouveau remote | `git remote add origin https://github.com/me/repo.git` |
| `rename A B` | Renommer un remote | `git remote rename origin upstream` |
| `remove NOM` | Supprimer un remote et ses références locales | `git remote remove old-origin` |
| `set-url NOM URL` | Changer l'URL (typique : passer de HTTPS à SSH) | `git remote set-url origin git@github.com:me/repo.git` |

### Exemples commentés

```bash
# Ajouter le remote d'un projet existant (cas typique après git init)
git remote add origin https://github.com/moi/mon-projet.git

# Vérifier les URLs de fetch et push
git remote -v

# Passer de HTTPS à SSH (utile avec une clé SSH configurée)
git remote set-url origin git@github.com:moi/mon-projet.git
```

### Pièges

- Le nom `origin` n'a rien de magique : c'est une convention. Un deuxième remote (le dépôt d'origine d'un fork) se nomme souvent `upstream`.
- `git remote add` avec un nom déjà pris échoue : utiliser `set-url` pour corriger.

## `git push`

- **À quoi ça sert** : envoyer ses commits locaux vers le dépôt distant et mettre à jour ses branches.
- **Comment ça marche** : transfère les objets manquants puis fait avancer la branche distante vers le sha local ; le push est refusé (code de sortie 1) si la branche distante contient des commits absents localement, sauf force-push. Sans suivi configuré, `git push` seul échoue : voir `-u` ci-dessous.

Syntaxe : `git push [OPTIONS] [<remote> [<branche>]]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<remote> <branche>` | Pousser une branche précise vers un remote précis | `git push origin feature-login` |
| `-u` / `--set-upstream` | Pousser ET lier la branche locale à sa branche distante | `git push -u origin feature-login` |
| `--all` | Pousser toutes les branches locales | `git push --all origin` |
| `--tags` | Pousser aussi les tags (voir 05-tags-releases.md) | `git push --tags` |
| `--force-with-lease` | Force-push sécurisé (voir plus bas) | `git push --force-with-lease` |
| `--delete` | Supprimer une branche sur le remote | `git push origin --delete feature-x` |
| `--dry-run` | Simuler le push sans l'effectuer | `git push --dry-run` |

### Exemples commentés

```bash
# Premier push d'une branche : -u crée la branche distante et lie le suivi
git push -u origin feature-login

# Pushs suivants : plus besoin de préciser
git push

# Supprimer la branche distante après fusion de la PR
git push origin --delete feature-login
```

### Pièges

- Sans `-u`, `git push` échoue sur une nouvelle branche ("no upstream configured") : ce n'est pas un bug, il faut la lier une fois.
- Le push d'un commit contenant un gros fichier binaire est refusé par la plupart des serveurs (limite ~100 Mo sur GitHub) : un fichier trop gros déjà dans l'historique oblige à réécrire l'historique.

## `git pull`

- **À quoi ça sert** : récupérer les changements du remote ET les intégrer dans la branche courante.
- **Comment ça marche** : `git pull` = `git fetch` + `git merge` (par défaut) ou `git fetch` + `git rebase` (avec `--rebase`). S'il y a divergence (commits locaux et distants), un merge crée un commit de fusion ; un rebase rejoue vos commits dessus.

Syntaxe : `git pull [OPTIONS] [<remote> [<branche>]]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (sans argument) | Pull du remote de suivi de la branche courante | `git pull` |
| `--rebase` | Rejouer les commits locaux au lieu de merger (historique linéaire) | `git pull --rebase` |
| `--ff-only` | Refuser si un merge serait nécessaire (prudent, recommandé en CI) | `git pull --ff-only` |
| `--autostash` | Stasher automatiquement les modifications locales pendant le pull | `git pull --rebase --autostash` |
| `<remote> <branche>` | Pull explicite d'une branche précise | `git pull origin main` |

### Exemples commentés

```bash
# Cas simple : la branche est en retard, fast-forward propre
git pull

# Éviter les commits "Merge branch 'main' of ..." : rebase au lieu de merge
git pull --rebase

# Pull même avec des modifications locales non commitées (autostash les met de côté)
git pull --rebase --autostash
```

### Pièges

- `git pull` aveugle crée des commits de fusion parasites et peut déclencher des conflits difficiles à lire : préférer `git fetch` puis décider, ou configurer `pull.rebase true` (voir 06-config.md).
- `git pull` sur une copie de travail sale peut échouer ou mélanger des états : `--autostash` ou committer avant.

## `git fetch`

- **À quoi ça sert** : télécharger les nouveaux commits, branches et tags du remote **sans rien changer** à vos branches locales ni à votre copie de travail.
- **Comment ça marche** : met à jour les références distantes (`origin/main`, `origin/...`) ; vos branches locales restent intactes. C'est l'opération sûre par excellence : on peut inspecter (`git log`, `git diff`) avant de décider de merger/rebaser.

Syntaxe : `git fetch [OPTIONS] [<remote>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<remote>` | Fetcher un remote précis ; défaut : tous les remotes de suivi | `git fetch origin` |
| `--prune` | Supprimer les références distantes des branches supprimées côté serveur | `git fetch --prune` |
| `--all` | Fetcher tous les remotes configurés | `git fetch --all --prune` |
| `--tags` | Récupérer aussi tous les tags | `git fetch --tags` |
| `<remote> <branche>` | Fetcher une seule branche | `git fetch origin main` |

### Exemples commentés

```bash
# Récupérer l'état du serveur sans rien toucher
git fetch

# Voir ce que le serveur a de plus que moi
git log HEAD..origin/main --oneline

# Voir ce que j'ai de plus que le serveur
git log origin/main..HEAD --oneline

# Comparer ma branche à la distante
git diff main origin/main --stat
```

### Pièges

- Après un `fetch`, "votre branche est en retard" apparaît dans `git status` mais rien n'a changé dans vos fichiers : c'est normal, il faut merge/rebase pour intégrer.
- Une branche supprimée sur le serveur reste visible en local (ex. `origin/feature-x`) tant qu'on n'a pas fait `--prune`.

## `-u` (upstream : suivre une branche)

- **À quoi ça sert** : lier une branche locale à sa branche distante pour que `git push`/`git pull` fonctionnent sans argument.
- **Comment ça marche** : `-u` écrit l'association dans `.git/config` (`branch.<nom>.remote` et `branch.<nom>.merge`) ; `git branch -vv` l'affiche entre crochets (`[origin/dev]`). Il ne suffit de le faire qu'une fois par branche.

Syntaxe : `git push -u <remote> <branche>` ou `git branch -u <remote>/<branche>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-u` sur push | Créer la branche distante et lier le suivi en un seul push | `git push -u origin dev` |
| `git branch -u A/B` | Lier la branche courante à une branche distante existante | `git branch -u origin/dev` |
| `git branch --unset-upstream` | Rompre le lien de suivi | `git branch --unset-upstream` |
| `-vv` | Vérifier les liens de suivi existants | `git branch -vv` |

### Exemples commentés

```bash
# Créer une branche locale, la pousser et la lier en une commande
git switch -c feature-login
git push -u origin feature-login

# À partir de maintenant, ces commandes fonctionnent sans argument
git push
git pull

# Vérifier le suivi : [origin/feature-login] doit apparaître
git branch -vv
```

### Pièges

- Cloner ne crée le suivi que pour la branche par défaut et les branches checkoutées : les autres branches distantes se lient avec `git branch -u origin/<branche>` ou se récupèrent avec `git switch <branche>` (Git le fait automatiquement si le nom correspond).

## `--prune`

- **À quoi ça sert** : nettoyer les références locales de branches distantes qui n'existent plus sur le serveur.
- **Comment ça marche** : après un `fetch --prune` (ou `remote prune origin`), les refs `origin/<branche>` dont la branche a été supprimée côté serveur disparaissent ; vos branches locales ne sont jamais touchées. Configurez `fetch.prune true` pour le faire systématiquement.

Syntaxe : `git fetch --prune [<remote>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `--prune` | Nettoyer lors du fetch | `git fetch --prune` |
| `<remote> --prune` | Cible un remote précis | `git remote prune origin` |
| `--dry-run` | Montrer ce qui serait supprimé sans le faire | `git remote prune --dry-run origin` |

### Exemples commentés

```bash
# Voir ce qui serait nettoyé (branches supprimées côté serveur)
git remote prune --dry-run origin

# Nettoyer
git fetch --prune

# Pour toujours (dans .gitconfig) : voir 06-config.md
git config --global fetch.prune true
```

### Pièges

- `--prune` ne supprime **que** les références `origin/...` : les branches locales correspondantes restent, à supprimer à la main (`git branch -d`).

## Force-push : `--force` et `--force-with-lease`

- **À quoi ça sert** : écraser la branche distante avec vos commits locaux, quand l'historique a été réécrit (rebase, amend).
- **Comment ça marche** : `--force` écrase sans condition — si un collègue a poussé entre-temps, son travail est perdu. `--force-with-lease` vérifie d'abord que le remote est exactement dans l'état que vous avez vu au dernier fetch : sinon le push est refusé. Préférez **toujours** `--force-with-lease`.

Syntaxe : `git push [--force | --force-with-lease] [<remote> [<branche>]]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `--force` / `-f` | Écraser sans vérification (destructeur) | `git push --force` |
| `--force-with-lease` | Écraser seulement si le remote correspond au dernier fetch | `git push --force-with-lease` |
| `--force-with-lease=<br>:<sha>` | Verrouiller sur un sha précis | `git push --force-with-lease=main:abc1234` |
| (cible) | Toujours cibler sa propre branche, jamais `main` partagée | `git push --force-with-lease origin ma-branche` |

### Exemples commentés

```bash
# Cas typique : j'ai rebasé ma branche de PR, je dois forcer
git rebase main
git push --force-with-lease origin feature-login

# JAMAIS : --force sur une branche partagée (main, develop) écrase le travail des autres
# git push --force origin main   <-- interdit dans une équipe
```

### Pièges

- ⚠️ `--force` peut effacer les commits de collègues poussés entre-temps, sans récupération côté serveur.
- `--force-with-lease` n'est fiable que si vous ne fetchez pas automatiquement en arrière-plan (certaines interfaces le font, ce qui "rafraîchit" le lease et contourne la protection).
- Règle d'équipe : `--force-with-lease` autorisé sur vos branches de travail, interdit sur les branches partagées.

## `git pull --rebase`

- **À quoi ça sert** : rattraper le remote en rejouant vos commits locaux au-dessus des commits distants, sans commit de fusion.
- **Comment ça marche** : équivalent à `git fetch` + `git rebase <remote>/<branche>` : vos commits non poussés sont réécrits avec de nouveaux shas au sommet de l'historique distant. Résultat : historique linéaire, pas de "Merge branch 'main' of github.com:...".

Syntaxe : `git pull --rebase [<remote> [<branche>]]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `--rebase` | Rebase au lieu de merge | `git pull --rebase` |
| `--autostash` | Mettre de côté puis réappliquer vos modifications locales | `git pull --rebase --autostash` |
| `--rebase=interactive` | Rebase interactif lors du pull | `git pull --rebase=interactive` |

### Exemples commentés

```bash
# Le quotidien : rattraper main proprement
git pull --rebase

# Avec des fichiers modifiés non commités
git pull --rebase --autostash

# Configurer une fois pour toutes (voir 06-config.md)
git config --global pull.rebase true
```

### Pièges

- Comme tout rebase, les shas de vos commits non poussés changent : sans conséquence tant que personne d'autre ne les a, mais ne l'utilisez pas sur une branche déjà poussée et partagée.
- Conflit pendant le pull : `git rebase --continue` après résolution, pas `git commit`.

## Tags sur le remote

- **À quoi ça sert** : publier vos tags locaux (versions) sur le serveur — ils ne partent **pas** avec un `git push` normal.
- **Comment ça marche** : `git push --tags` envoie tous les tags ; `git push origin <tag>` un seul ; `git push --follow-tags` envoie les tags annotés présents sur les commits poussés. Côté récupération, `git fetch --tags` (ou `git clone`, qui les récupère tous).

Syntaxe : `git push [OPTIONS] [<remote>] [<tag>|--tags]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `origin <tag>` | Pousser un tag précis | `git push origin v1.2.0` |
| `--tags` | Pousser tous les tags locaux | `git push --tags` |
| `--follow-tags` | Pousser les tags annotés des commits poussés | `git push --follow-tags` |
| `origin :refs/tags/<tag>` | Supprimer un tag sur le remote | `git push origin :refs/tags/v1.2.0` |
| `fetch --tags` | Récupérer les tags manquants | `git fetch --tags` |

### Exemples commentés

```bash
# Publier une release : tag annoté + push du commit + push du tag
git tag -a v1.2.0 -m "Release 1.2.0"
git push
git push origin v1.2.0

# Supprimer un tag distant publié par erreur
git push origin :refs/tags/v1.2.0
```

### Pièges

- `git push` (même `git push --all`) n'envoie **jamais** les tags : oublier `--tags`/`--follow-tags` fait des releases invisibles pour l'équipe.
- Supprimer un tag distant ne supprime pas la release/les artifacts associés sur la plateforme (GitHub, GitLab) : à faire aussi côté interface.

Voir aussi `05-tags-releases.md` pour le détail des tags.
