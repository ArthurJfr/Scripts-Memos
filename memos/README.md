# Mémos

Fiches mémo découpées par thème. Chaque dossier = un sujet (bash, PowerShell, git), chaque fichier = une partie distincte.

## Index

| Dossier | Contenu |
|---|---|
| [bash/](bash/README.md) | Navigation, fichiers, texte (grep/sed/awk), variables, conditions/boucles, fonctions/scripts, process/système, réseau, pièges |
| [powershell/](powershell/README.md) | Navigation, fichiers, objets/texte, variables/types, conditions/boucles, fonctions/modules, process/système, réseau, pièges |
| [git/](git/README.md) | Bases, branches, remotes, rattrapage, tags/releases, configuration |

## Format d'une fiche commande

Chaque commande est documentée ainsi :

```markdown
## `grep`

**À quoi ça sert** : rechercher un motif dans des fichiers ou le flux d'entrée.
**Comment ça marche** : lit l'entrée ligne par ligne, applique une expression
régulière, affiche les lignes qui correspondent. Code de sortie : 0 si trouvé, 1 sinon.

Syntaxe : `grep [OPTIONS] MOTIF [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-r` | Recherche récursive dans les dossiers | `grep -r "TODO" .` |
| `-n` | Numéro de ligne | `grep -n "def" app.py` |

### Exemples commentés

```bash
grep -rn --include="*.py" "def " .   # toutes les définitions Python, récursif
```

### Pièges

- Sans guillemets, le shell développe `*` avant que grep le voie.
```

## Règles de rédaction

1. **Une partie par fichier**, numérotée (`01-navigation.md`), avec un `README.md` d'index par dossier.
2. **Chaque commande** : à quoi ça sert → comment ça marche → tableau des paramètres → exemples commentés → pièges éventuels.
3. **Pas d'encyclopédie** : les commandes et paramètres réellement utiles au quotidien, pas toutes les options de `man`.
4. Les exemples sont testables en copier-coller, dans un contexte sans danger.
