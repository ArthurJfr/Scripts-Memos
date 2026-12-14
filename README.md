# Scripts & Mémos

Bibliothèque personnelle de scripts multi-plateforme (Windows + Linux/bash-WSL) et de fiches mémo, documentée.

## Arborescence

```text
Scripts/
├── bash/         Scripts bash (Linux, macOS, Git Bash / WSL sous Windows)
├── powershell/   Scripts PowerShell (.ps1)
├── python/       Scripts Python (cross-platform)
├── memos/        Fiches mémo par thème (bash, PowerShell, git…)
└── docs/         Documentation détaillée quand un script mérite plus qu'un en-tête
```

## Index

| Dossier | Contenu |
|---|---|
| [bash/](bash/README.md) | Scripts bash + exemples (`disk-usage.sh`, `cleanup-temp.sh`) |
| [powershell/](powershell/README.md) | Scripts PowerShell + exemples (`disk-usage.ps1`, `cleanup-temp.ps1`) |
| [python/](python/README.md) | Scripts Python (vide pour l'instant) |
| [memos/](memos/README.md) | Mémos découpés par thème : [bash/](memos/bash/README.md) (9 fiches), [powershell/](memos/powershell/README.md) (9 fiches), [git/](memos/git/README.md) (6 fiches) |

## Conventions

1. **Un script = une responsabilité.** Nom explicite en kebab-case : `disk-usage.sh`, `cleanup-temp.ps1`.
2. **En-tête standard** dans chaque script :

   ```bash
   #!/usr/bin/env bash
   # disk-usage.sh — Résumé court d'une ligne.
   #
   # Usage    : ./disk-usage.sh [options] [chemin]
   # OS       : Linux, macOS, Git Bash
   # Dépend   : awk, sort
   # Exemples : ./disk-usage.sh -h 3 /var
   ```

3. **Chaque dossier** a son `README.md` avec un index : *script | description | OS*.
4. **Mémos** : fiches thématiques avec les commandes les plus utilisées et les pièges classiques — pas une encyclopédie. Une section par thème, exemples courts et commentés.
5. **Droits d'exécution** : `chmod +x` sur les `.sh` (POSIX) ; sous Windows, PowerShell nécessite souvent `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` ou `powershell -ExecutionPolicy Bypass -File x.ps1`.
6. Tout ce qui touche à des données (suppression, écrasement) doit proposer un mode `--dry-run` ou demander confirmation.

## Utilisation

- Chercher un script : parcourir le `README.md` du dossier concerné, ou `grep -r "mot-clé" --include="*.sh" --include="*.ps1" --include="*.py" .`
- Ajouter un script : le créer dans le bon dossier avec l'en-tête standard, puis l'ajouter à l'index du `README.md` du dossier.
- Ajouter un mémo : un fichier `.md` par thème dans `memos/`, référencé dans ce README.
