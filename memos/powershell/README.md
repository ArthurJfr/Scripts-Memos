# Mémos PowerShell

Référence rapide, visant **Windows PowerShell 5.1** et **PowerShell 7+**. Les différences entre les deux versions sont signalées quand elles existent.

## Index

| Fichier | Contenu |
|---|---|
| [01-navigation.md](01-navigation.md) | Se déplacer dans l'arborescence : `Get-Location`, `Set-Location`, `Get-ChildItem`, `Get-Item`, `Resolve-Path`, `Push-Location`/`Pop-Location` |
| [02-fichiers.md](02-fichiers.md) | Créer, copier, déplacer, supprimer des fichiers ; lire/écrire du contenu ; `-WhatIf`/`-Confirm` ; permissions basiques |
| [03-objets-texte.md](03-objets-texte.md) | Le pipeline d'objets : `Select-Object`, `Where-Object`, `Sort-Object`, `Measure-Object`, `Select-String`, formats, JSON, CSV |
| [04-variables-types.md](04-variables-types.md) | Types, interpolation, tableaux, hashtables, `[PSCustomObject]`, `$null` vs chaîne vide, `$env:`, portée |
| [05-conditions-boucles.md](05-conditions-boucles.md) | `if`, opérateurs de comparaison (et la casse !), `switch`, `foreach`, `ForEach-Object`, `while`, `do/while`, `break`/`continue` |
| [06-fonctions-scripts.md](06-fonctions-scripts.md) | Fonctions, `param()`, `[CmdletBinding()]`, `Write-*`, gestion d'erreurs, codes de sortie, `ExecutionPolicy` |
| [07-process-systeme.md](07-process-systeme.md) | Processus, services, tâches planifiées, infos système, lecteurs PS, journaux d'événements |
| [08-reseau.md](08-reseau.md) | HTTP (`Invoke-WebRequest`, `Invoke-RestMethod`), connectivité, ports, DNS, `curl.exe` vs alias `curl` |
| [09-pieges.md](09-pieges.md) | Pièges classiques : symptôme → explication → solution |

## Conventions

- Les exemples sont **testables et sans danger** : les suppressions ciblent des fichiers temporaires créés à cet effet (`$env:TEMP`).
- Les noms de commandes et options restent en anglais, les explications en français.
- Quand une commande diffère entre PS 5.1 et PS 7, une puce ⚠️ **PS 5.1 vs 7** le signale.
- Sous PS 5.1, taper `powershell` ; sous PS 7+, taper `pwsh`. Pour savoir quelle version tourne : `$PSVersionTable.PSVersion`.
