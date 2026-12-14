# 05 — Tags et releases

Marquer des points de l'historique (versions) et les publier.

## `git tag`

- **À quoi ça sert** : poser une étiquette permanente sur un commit — typiquement pour marquer une version (v1.0.0).
- **Comment ça marche** : il existe deux types de tags. Le tag **léger** est un simple pointeur vers un commit (un nom = un sha). Le tag **annoté** est un objet Git complet (message, auteur, date, hashable et signable). Un tag créé n'existe que localement : il faut le pousser (voir plus bas).

Syntaxe : `git tag [OPTIONS] [<nom> [<commit>]]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `<nom>` | Créer un tag **léger** sur le commit courant | `git tag v1.0.0` |
| `<nom> <commit>` | Tag léger sur un commit précis | `git tag v0.9.0 abc1234` |
| `-a <nom> -m "<msg>"` | Créer un tag **annoté** avec un message | `git tag -a v1.0.0 -m "Première release"` |
| `-l "<motif>"` | Lister les tags correspondant à un motif | `git tag -l "v1.*"` |
| `-d <nom>` | Supprimer un tag local | `git tag -d v1.0.0` |
| `-s <nom>` | Tag annoté **signé** avec la clé GPG | `git tag -s v1.0.0 -m "Release signée"` |
| `--force` | Déplacer un tag existant | `git tag -f v1.0.0 abc1234` |

### Exemples commentés

```bash
# Tag léger : rapide, sans métadonnées (usage interne, repère temporaire)
git tag v1.0.0-beta

# Tag annoté : recommandé pour les releases (auteur, date, message)
git tag -a v1.0.0 -m "Release 1.0.0 : première version stable"

# Lister tous les tags de version 1.x
git tag -l "v1.*"

# Vérifier qu'un tag est bien annoté (show montre le message)
git show v1.0.0
```

### Tag léger vs annoté : lequel choisir ?

| Critère | Tag léger | Tag annoté |
|---|---|---|
| Contenu | Juste un sha | Objet complet (message, auteur, date) |
| `git show <tag>` | Affiche le commit | Affiche le tag + le commit |
| Signable (GPG) | Non | Oui (`-s`) |
| Poussé par `--follow-tags` | Non | Oui |
| Usage recommandé | Repère personnel, temporaire | **Releases, versions publiées** |

### Pièges

- Un tag n'est **pas** immuable au sens Git : `--force` peut le déplacer localement, mais sur un serveur partagé, déplacer un tag publié force tout le monde à resynchroniser.
- Ne pas confondre tag et branche : un tag ne bouge jamais tout seul, une branche avance à chaque commit.

## Push de tags

- **À quoi ça sert** : publier les tags locaux sur le remote — ils ne partent jamais avec un `git push` classique.
- **Comment ça marche** : `git push origin <tag>` pousse un tag précis ; `--tags` les pousse tous ; `--follow-tags` n'envoie que les tags **annotés** situés sur les commits poussés. Côté CI, c'est souvent le push d'un tag qui déclenche la création d'une release.

Syntaxe : `git push [OPTIONS] [<remote>] [<tag> | --tags | --follow-tags]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `origin <tag>` | Pousser un tag précis (le réflexe release) | `git push origin v1.0.0` |
| `--tags` | Pousser tous les tags locaux, y compris les légers | `git push --tags` |
| `--follow-tags` | Pousser seulement les tags annotés des commits poussés | `git push --follow-tags` |
| `origin :refs/tags/<tag>` | Supprimer un tag sur le remote | `git push origin :refs/tags/v1.0.0` |
| `--delete <tag>` | Suppression distante, syntaxe moderne | `git push --delete origin v1.0.0` |

### Exemples commentés

```bash
# Workflow de release complet
git switch main
git tag -a v1.2.0 -m "Release 1.2.0"
git push                     # pusher les commits
git push origin v1.2.0       # pusher le tag -> déclenche souvent la CI/release

# Rattraper tous les tags oubliés
git push --tags

# Supprimer un tag publié par erreur (local PUIS distant)
git tag -d v1.2.0
git push origin :refs/tags/v1.2.0
```

### Pièges

- ⚠️ Oubli classique : `git push` seul n'envoie **aucun** tag — la release n'existe pas côté serveur tant que le tag n'est pas poussé.
- Supprimer un tag distant ne supprime pas la release GitHub/GitLab ni les artifacts associés : à faire aussi dans l'interface.

## `git describe`

- **À quoi ça sert** : produire un identifiant lisible du commit courant, basé sur le tag le plus proche — idéal pour embosser un numéro de build.
- **Comment ça marche** : Git cherche le tag le plus récent atteignable depuis HEAD ; s'il est annoté et sur HEAD exactement, il renvoie le tag seul ; sinon il ajoute `-<nb-de-commits>-g<sha-court>`. Sans tag accessible, la commande échoue (code de sortie 128) sauf avec `--always`.

Syntaxe : `git describe [OPTIONS] [<commit>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (sans argument) | Décrire HEAD | `git describe` |
| `--tags` | Considérer aussi les tags **légers** | `git describe --tags` |
| `--abbrev=<n>` | Longueur du sha court (défaut 7) | `git describe --abbrev=12` |
| `--always` | Retomber sur le sha court si aucun tag | `git describe --always` |
| `--dirty` | Ajouter `-dirty` si la copie de travail est sale | `git describe --dirty` |
| `--match "v*"` | Restreindre aux tags correspondant au motif | `git describe --match "v*"` |

### Exemples commentés

```bash
# Sortie : "v1.2.0" si HEAD == tag, sinon "v1.2.0-14-ga1b2c3d"
# (14 commits après le tag v1.2.0, sur le commit a1b2c3d)
git describe

# Pour un script de build : toujours une valeur, même sans tag
git describe --always --dirty

# Intégrer la version dans un build (exemple shell)
VERSION=$(git describe --tags --always --dirty)
echo "Build version: $VERSION"
```

### Pièges

- Sans `--tags`, les tags légers sont ignorés : un projet qui n'utilise que des tags légers doit ajouter l'option.
- Un clone superficiel (`--depth 1`) n'a pas l'historique des tags : `git describe` échoue ; fetcher les tags (`git fetch --tags`) avant.

## Semver en bref (Semantic Versioning)

- **À quoi ça sert** : choisir le numéro de la prochaine version de façon prévisible : `MAJEUR.MINEUR.CORRECTIF` (ex. `2.3.1`).
- **Comment ça marche** : les règles principales — **MAJEUR** (+1.0.0) quand l'API casse ; **MINEUR** (+0.1.0) pour une nouvelle fonctionnalité rétrocompatible ; **CORRECTIF** (+0.0.1) pour un bug fix rétrocompatible. Préfixe optionnel : `-rc.1`, `-beta` pour les pré-versions.

| Changement | Nouvelle version |
|---|---|
| Correction de bug | `1.2.3` → `1.2.4` |
| Nouvelle fonctionnalité compatible | `1.2.3` → `1.3.0` |
| Changement qui casse l'API | `1.2.3` → `2.0.0` |
| Pré-version avant une release | `2.0.0-rc.1`, `2.0.0-beta.2` |

### Exemples commentés

```bash
# Release corrective : bump du 3e chiffre
git tag -a v1.4.2 -m "Corrige la fuite mémoire du worker"
git push origin v1.4.2

# Pré-version d'une future 2.0.0 (API cassée en préparation)
git tag -a v2.0.0-rc.1 -m "Release candidate 1 pour 2.0.0"
git push origin v2.0.0-rc.1
```

### Pièges

- Une version "0.x" signale par convention une API instable : tout peut casser entre deux minor.
- Le tri alphabétique ne gère pas les zéros de remplissage ni les pré-versions (`v1.10.0` < `v1.9.0` en tri texte) : trier avec un outil semver, pas avec `sort`.
