# 06 — Configuration de Git

Identité, comportement par défaut, .gitconfig, authentification SSH vs HTTPS.

## `git config`

- **À quoi ça sert** : lire et écrire les réglages de Git à trois niveaux : système, global (utilisateur) et local (dépôt).
- **Comment ça marche** : sans niveau précisé, la commande lit/écrit dans le dépôt courant (`.git/config`) ; `--global` vise `~/.gitconfig` (tous les dépôts de l'utilisateur), `--system` l'installation entière. Priorité en cas de doublon : local > global > système. Chaque écriture retourne 0 en succès.

Syntaxe : `git config [OPTIONS] <clé> [<valeur>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `--global` | Écrire dans la config de l'utilisateur (`~/.gitconfig`) | `git config --global user.name "Alice"` |
| `--local` | Cibler explicitement le dépôt courant | `git config --local user.email alice@pro.example` |
| `--system` | Cibler l'installation de Git (nécessite souvent des droits) | `git config --system core.editor vim` |
| `<clé> <valeur>` | Écrire une valeur | `git config --global init.defaultBranch main` |
| `--get <clé>` | Lire une valeur | `git config --get user.email` |
| `--list` | Lister toutes les valeurs actives (fusion des niveaux) | `git config --list --show-origin` |
| `--unset <clé>` | Supprimer une clé | `git config --global --unset alias.st` |
| `--edit` | Ouvrir le fichier de config dans l'éditeur | `git config --global --edit` |

### Exemples commentés

```bash
# Identité obligatoire avant le premier commit (au niveau global)
git config --global user.name "Alice Martin"
git config --global user.email "alice@example.com"

# E-mail différent pour un seul dépôt (travail vs perso)
cd ~/work/projet && git config user.email "alice@entreprise.com"

# Vérifier d'où vient chaque réglage
git config --list --show-origin
```

### Pièges

- Oublier `--global` sur un réglage voulu global : il n'est appliqué qu'au dépôt courant.
- Un e-mail personnel commité dans un dépôt professionnel est visible publiquement : vérifier `git config --get user.email` par dépôt.

## Réglages globaux essentiels

- **À quoi ça sert** : les quatre réglages à poser une fois pour toutes sur une machine.
- **Comment ça marche** : `user.name`/`user.email` sont écrits dans chaque commit ; `init.defaultBranch` fixe le nom de la branche initiale des nouveaux dépôts ; `core.autocrlf` contrôle la conversion des fins de ligne, critique sous Windows.

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `user.name` | Nom écrit dans les commits | `git config --global user.name "Alice"` |
| `user.email` | E-mail écrit dans les commits | `git config --global user.email "alice@example.com"` |
| `init.defaultBranch` | Nom de la branche initiale des nouveaux dépôts | `git config --global init.defaultBranch main` |
| `core.autocrlf` | Conversion fins de ligne : `true` (Windows), `input` (Unix), `false` | `git config --global core.autocrlf true` |
| `pull.rebase` | `git pull` rebase au lieu de merger | `git config --global pull.rebase true` |
| `fetch.prune` | `git fetch` nettoie les branches distantes supprimées | `git config --global fetch.prune true` |
| `core.editor` | Éditeur pour les messages de commit | `git config --global core.editor "code --wait"` |

### `core.autocrlf` sous Windows : quel choix ?

| Valeur | Effet | Quand |
|---|---|---|
| `true` | Checkout : LF → CRLF ; commit : CRLF → LF | Défaut Windows : vous éditez avec des outils Windows, le dépôt reste en LF |
| `input` | Commit : CRLF → LF ; checkout : inchangé | Vous êtes sur WSL/mixed et voulez tout en LF partout |
| `false` | Aucune conversion | Dépôts déjà normalisés (fichier `.gitattributes` avec `* text=auto`) |

```bash
# Configuration recommandée sous Windows natif
git config --global core.autocrlf true

# Vérifier le réglage actif et son origine
git config --get core.autocrlf
git config --list --show-origin | grep autocrlf
```

### Exemples commentés (jeu complet de départ)

```bash
git config --global user.name "Alice Martin"
git config --global user.email "alice@example.com"
git config --global init.defaultBranch main
git config --global core.autocrlf true
git config --global pull.rebase true
```

### Pièges

- Mauvais `core.autocrlf` = un diff entier "modifié" sur chaque fichier après un checkout (tous les CRLF changent). Corriger AVANT de cloner ; sur un dépôt existant, `git add --renormalize .` après correction.
- Le réglage d'un dépôt (local) écrase toujours le global : un dépôt peut avoir sa propre identité.

## Aliases utiles

- **À quoi ça sert** : créer des raccourcis de commandes fréquentes via `git config alias.<nom>`.
- **Comment ça marche** : `alias.<nom> "<commande>"` enregistre un raccourci ; `git <nom>` l'exécute. Pour les commandes shell externes, préfixer de `!` (ex. `!sh -c '...'`). Stockés au même endroit que les autres réglages (`~/.gitconfig` si `--global`).

Syntaxe : `git config --global alias.<nom> "<commande>"`

### Paramètres

| Alias suggéré | Équivaut à | Exemple de création |
|---|---|---|
| `st` | `git status -sb` | `git config --global alias.st "status -sb"` |
| `lg` | log graphe compact | `git config --global alias.lg "log --oneline --graph --all --decorate"` |
| `last` | Dernier commit détaillé | `git config --global alias.last "log -1 --stat"` |
| `unstage` | `git restore --staged` | `git config --global alias.unstage "restore --staged"` |
| `undo` | `git reset --soft HEAD~1` | `git config --global alias.undo "reset --soft HEAD~1"` |
| `co` / `br` | `checkout` / `branch` | `git config --global alias.co checkout` |
| `wip` | commit rapide "WIP" | `git config --global alias.wip '!git add -A && git commit -m "WIP"'` |

### Exemples commentés

```bash
# Les 3 alias les plus rentables
git config --global alias.st "status -sb"
git config --global alias.lg "log --oneline --graph --all --decorate"
git config --global alias.undo "reset --soft HEAD~1"

# Utilisation (identique à la commande longue)
git st
git lg

# Lister les aliases définis
git config --get-regexp '^alias\.'
```

### Pièges

- Un alias masque une commande native du même nom (un alias `add` remplace `git add`) : éviter les noms existants.
- Les aliases ne se partagent pas automatiquement en équipe : ils sont personnels (`--global` ou local).

## `.gitconfig`

- **À quoi ça sert** : fichier de configuration utilisateur (`~/.gitconfig` sous Windows : `C:\Users\<vous>\.gitconfig`) où tout ce qui précède est stocké en clair.
- **Comment ça marche** : format INI, sections entre crochets (`[user]`, `[core]`, `[alias]`, `[include]`). Git le relit à chaque commande ; les éditions manuelles sont équivalentes aux commandes `git config --global`. On peut inclure d'autres fichiers (`[include] path = ...`) pour séparer perso/pro.

### Structure type

```ini
[user]
	name = Alice Martin
	email = alice@example.com
[init]
	defaultBranch = main
[core]
	autocrlf = true
	editor = code --wait
[pull]
	rebase = true
[fetch]
	prune = true
[alias]
	st = status -sb
	lg = log --oneline --graph --all --decorate
[include]
	path = ~/.gitconfig-work   # e-mails aliases selon le dossier
```

### Exemples commentés

```bash
# Où est mon fichier de config ? (chemin affiché)
git config --list --show-origin | head

# Le modifier comme n'importe quel fichier texte
notepad "$USERPROFILE/.gitconfig"    # sous Windows (Git Bash : $HOME/.gitconfig)

# Après édition manuelle, vérifier que Git lit bien les valeurs
git config --get user.name
```

### Pièges

- Indentation par tabulation par convention, mais Git tolère les espaces ; en revanche `clé = valeur` exige le `=`.
- ⚠️ Ne jamais mettre de secret (token, mot de passe) en clair dans `.gitconfig` : utiliser le credential helper (voir plus bas).

## SSH vs HTTPS

- **À quoi ça sert** : choisir le protocole d'accès aux remotes — HTTPS (URL + credential helper) ou SSH (paire de clés).
- **Comment ça marche** : HTTPS demande vos identifiants à chaque opération (mis en cache par un credential helper) ; SSH authentifie par clé privée locale (`~/.ssh/id_ed25519`) opposée à la clé publique enregistrée sur le serveur. Le protocole se choisit par l'URL du remote et se change avec `git remote set-url`.

| Critère | HTTPS | SSH |
|---|---|---|
| URL type | `https://github.com/user/repo.git` | `git@github.com:user/repo.git` |
| Authentification | Identifiants + credential helper | Clé privée locale |
| Derrière un proxy d'entreprise | Souvent plus simple | Peut exiger ouverture du port 22 |
| Clés multiples (perso/pro) | Une session par helper | Fichier `~/.ssh/config` par hôte |
| Recommandation | Simple à démarrer | Confortable au quotidien |

### Exemples commentés

```bash
# Générer une clé SSH (éd25519, standard moderne) sous Windows (Git Bash)
ssh-keygen -t ed25519 -C "alice@example.com"
# Copier la clé publique et l'ajouter sur GitHub/GitLab (Settings > SSH keys)
cat ~/.ssh/id_ed25519.pub

# Tester la connexion
ssh -T git@github.com

# Basculer un remote existant de HTTPS vers SSH
git remote set-url origin git@github.com:moi/mon-projet.git
git remote -v
```

### Pièges

- Passer à SSH ne change pas les droits : si la clé n'est pas enregistrée sur le serveur, le push échoue avec "Permission denied (publickey)".
- Deux comptes (perso/pro) sur le même hébergeur en SSH exigent des entrées `Host` distinctes dans `~/.ssh/config`, sinon Git utilise toujours la première clé trouvée.

## Credentials (HTTPS)

- **À quoi ça sert** : éviter de retaper ses identifiants à chaque push/pull en HTTPS, sans stocker de secret en clair dans les fichiers de config.
- **Comment ça marche** : un *credential helper* intercepte la demande d'authentification. Sous Windows, Git for Windows installe **Git Credential Manager** (GCM), qui stocke dans le coffre Windows et s'intègre aux OAuth GitHub/GitLab. Alternatives : `store` (⚠️ mot de passe en clair dans `~/.git-credentials`) ou `cache` (mémoire, quelques minutes).

Syntaxe : `git config --global credential.helper <helper>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `manager` (Windows) | Git Credential Manager : coffre Windows + OAuth | `git config --global credential.helper manager` |
| `store` | ⚠️ Fichier `~/.git-credentials` en clair | `git config --global credential.helper store` |
| `cache --timeout=<s>` | En mémoire pendant N secondes | `git config --global credential.helper "cache --timeout=3600"` |
| `osxkeychain` / `libsecret` | Coffres macOS / Linux | (selon OS) |

### Exemples commentés

```bash
# Vérifier le helper actif (sous Git for Windows : "manager" par défaut)
git config --get credential.helper

# Premier push en HTTPS : GCM ouvre une fenêtre d'authentification une seule fois
git push -u origin main

# Un token PAT suffit dans l'URL pour un usage ponctuel (CI) — ne PAS committer ce remote
git remote add ci-origin https://<TOKEN>@github.com/moi/repo.git
```

### Pièges

- ⚠️ `credential.helper store` écrit le mot de passe **en clair** : à réserver aux conteneurs/CI jetables.
- Un mot de passe changé côté serveur : le helper garde l'ancien — sous Windows, le gérer via "Gestionnaire d'identifiants" (Panneau de configuration) ou `git credential-manager` ; en cas de blocage, `git credential reject` avec le host pour l'invalider.
- Les PAT (Personal Access Tokens) ont remplacé les mots de passe sur GitHub/GitLab en HTTPS : générer un token à portée minimale et le renouveler.
