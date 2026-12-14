# Mémo git

## Quotidien

```bash
git status                     # État du dépôt (utiliser souvent !)
git status -sb                 # Version courte avec branche
git add -p                     # Ajouter par morceaux, hunk par hunk
git commit -m "message"
git log --oneline --graph -10  # Historique compact
git diff                       # Modifications non staged
git diff --staged              # Modifications staged
git restore fichier            # Annuler les modifs d'un fichier (non commit)
git restore --staged fichier   # Retirer du staging sans perdre les modifs
```

## Branches

```bash
git switch -c nouvelle-branche # Créer et basculer
git switch main                # Revenir sur main
git branch -d branche          # Supprimer (fusionnée)
git branch -m ancien nouveau   # Renommer
git merge --no-ff branche      # Fusion avec commit de merge
git rebase main                # Rejouer la branche sur main
git rebase --abort             # Sortir d'un rebase raté
```

## Distant

```bash
git remote -v                  # Liste des remotes
git push -u origin branche     # 1er push d'une branche (suit ensuite)
git pull --rebase              # Récupérer en rejouant ses commits locaux
git fetch --all --prune        # Mettre à jour sans merger
```

## Rattrapage

```bash
git commit --amend             # Corriger le DERNIER commit (pas déjà poussé !)
git revert HASH                # Annuler un commit déjà poussé (nouveau commit)
git reset --soft HEAD~1        # Défaire le commit, garder staged
git reset --mixed HEAD~1       # Défaire commit + staging, garder les fichiers
git reset --hard HEAD~1        # ⚠ Détruit tout — irrécupérable sans reflog
git reflog                     # Le sauveur : historique de TOUT, y compris resets
git stash push -m "wip"        # Mettre de côté
git stash pop                  # Reprendre
git stash list / drop
```

## Tags et releases

```bash
git tag -a v1.0 -m "Release 1.0"
git push origin v1.0
git describe --tags            # Dernier tag atteignable
```

## Pièges classiques

- `git reset --hard` : passer par `git stash` d'abord si un doute ; le reflog rattrape presque tout.
- `--amend` / `rebase` sur des commits **déjà poussés et partagés** = réécriture d'historique → force-push à éviter. Utiliser `revert`.
- `git checkout -- fichier` détruit les modifications non sauvegardées, sans confirmation.
- `.gitignore` n'ignore pas les fichiers déjà suivis : `git rm --cached fichier`.
- Sous Windows : configurer `git config --global core.autocrlf true` (ou `input` en WSL) pour les fins de ligne.
- Toujours vérifier `git status` avant un commit : add trop large (`git add .`) inclut les fichiers oubliés.
