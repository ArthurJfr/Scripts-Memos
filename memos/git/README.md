# Mémos Git

Mémos de référence sur Git, un thème par fichier. Chaque fichier est autonome : vous pouvez lire `04-rattrapage.md` sans avoir lu les autres.

## Index

| Fichier | Contenu |
|---|---|
| `01-bases.md` | Démarrer un dépôt : init, clone, status, add, commit, log, diff, show, .gitignore, rm --cached |
| `02-branches.md` | Branches : branch, switch/checkout, merge, rebase, stash, cherry-pick |
| `03-remotes.md` | Dépôts distants : remote, push, pull, fetch, -u, --prune, force-push, tags sur le remote |
| `04-rattrapage.md` | Corriger ses erreurs : restore, reset, revert, reflog, amend, bisect |
| `05-tags-releases.md` | Tags et releases : tag léger vs annoté, push de tags, describe, semver |
| `06-config.md` | Configuration : config --global, .gitconfig, autocrlf, SSH vs HTTPS, credentials |

## Conventions

- Les exemples sont testables tels quels sur des chemins de test (`/tmp/demo` ou `%TEMP%\demo` sous Windows).
- Aucun exemple destructeur sur un dépôt réel : les commandes à risque sont signalées par un avertissement.
- Les noms de commandes et d'options restent en anglais ; les explications sont en français.
