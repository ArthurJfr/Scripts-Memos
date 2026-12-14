# Mémo PowerShell

## Notions clés

PowerShell manipule des **objets**, pas du texte. Les cmdlets suivent le motif `Verbe-Nom` : `Get-ChildItem`, `Set-Location`, `Stop-Process`.

```powershell
Get-Command *-Item               # Toutes les cmdlets *-Item
Get-Help Get-ChildItem -Examples # Aide avec exemples (mettre à jour : Update-Help)
Get-Member                       # Propriétés et méthodes d'un objet
```

## Navigation et fichiers

```powershell
Get-Location                     # pwd
Set-Location ..                  # cd
Get-ChildItem -Recurse -Filter *.log -Force    # ls récursif, fichiers cachés inclus
Copy-Item src dst -Recurse -WhatIf             # -WhatIf : simule sans exécuter
Move-Item old new
New-Item -ItemType Directory -Path a\b\c -Force
Get-ChildItem -Recurse | Where-Object Length -gt 100MB   # Fichiers > 100 Mo
"{0:N2} MB" -f ($size / 1MB)                   # Formatage de taille
```

## Texte et objets

```powershell
Select-String -Path *.log -Pattern "erreur"    # grep
Get-Content fichier.txt -Tail 20               # 20 dernières lignes (tail)
Get-Content fichier.txt -Wait                  # équivalent tail -f
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5
Get-Process notepad | Stop-Process -Force
"Fichier,$(Get-Date -f yyyyMMdd)" | Out-File out.csv -Append -Encoding utf8
ConvertTo-Json / ConvertFrom-Json              # Sérialisation
Export-Csv / Import-Csv                        # Tableaux
```

## Variables, conditions, boucles

```powershell
$name = "monde"
"Bonjour $name"                              # Interpolation
"Résultat : $($x + 1)"                       # Expression dans la chaîne : $()

if ($file -eq "x") { }        # -eq -ne -lt -gt -like (jokers) -match (regex)
if (Test-Path $file) { }      # Fichier/dossier existe
Test-Path $file -PathType Leaf              # Fichier (vs Container = dossier)

foreach ($f in Get-ChildItem *.txt) { $f.Name }
1..5 | ForEach-Object { $_ * 2 }

function Greet { param([string]$Who = "monde") "Bonjour $Who" }
Greet -Who "toi"               # $args[0], $args.Count
```

## Pièges classiques

- **`-WhatIf`** existe sur presque toutes les cmdlets destructrices : toujours tester avec.
- L'alias `curl` de PowerShell 5.1 est `Invoke-WebRequest`, PAS le vrai curl → utiliser `curl.exe`.
- `> ` redirige en UTF-16 sous Windows PowerShell 5.1 → préférer `| Out-File -Encoding utf8`.
- Comparaison de chaînes **insensible à la casse** par défaut (`-eq`) ; sensible : `-ceq`.
- Chaîne vs nombre : `"5" -eq 5` est `$true` (conversion auto). Attention dans les filtres.
- Un script qui appelle un autre : `& .\autre.ps1` (l'opérateur `&`).
- `$ErrorActionPreference = 'Stop'` en tête de script pour stopper sur la première erreur.
- Chemins avec espaces : toujours entre guillemets ; `$env:USERPROFILE` pour le profil.

## Réseau et système

```powershell
Invoke-WebRequest url -OutFile out           # Télécharger
Test-NetConnection host -Port 443            # Connexion TCP (nc)
Get-NetTCPConnection -State Listen           # Ports en écoute
Get-Service | Where-Object Status -eq Running
Get-EventLog -LogName System -Newest 20      # (PS 5.1) ; Get-WinEvent en 7+
Get-ComputerInfo                             # Infos système
Get-PSDrive -PSProvider FileSystem           # Disques et espace libre
```

## Exécution de scripts

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned   # Une fois
.\script.ps1                                          # Lancement
powershell -ExecutionPolicy Bypass -File script.ps1   # Sans changer la politique
pwsh                                                  # PowerShell 7 (cross-platform)
```
