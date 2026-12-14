# 09 — Pièges classiques

Les erreurs qui coûtent le plus de temps de débogage, sous la forme **symptôme → explication → solution**. Les exemples sont tous testables sans danger.

## L'alias `curl` est `Invoke-WebRequest`

**Symptôme** : une commande `curl -o fichier URL` copiée depuis le web échoue ou produit un résultat bizarre (« `Invoke-WebRequest : Impossible de lier le paramètre...` ») ; ou l'inverse : le script fonctionne en console mais pas avec `curl.exe`.

**Explication** : sous **PS 5.1**, `curl` (et `wget`) sont des **alias** de `Invoke-WebRequest`. La syntaxe de curl (`-o`, `-X`, `-H`...) est incompatible. PS 7 a supprimé ces alias : `curl` y appelle bien `curl.exe`.

**Solution** :
- Écrivez toujours **`curl.exe`** explicitement sous PS 5.1.
- Dans un script PowerShell, préférez `Invoke-WebRequest` / `Invoke-RestMethod`.
- Vérifiez ce que résout un nom : `Get-Alias curl`.

```powershell
# Symptôme : PS 5.1 interprète "curl" comme Invoke-WebRequest
Get-Alias curl -ErrorAction SilentlyContinue    # => curl -> Invoke-WebRequest

# Solution : .exe explicite, marche dans les deux versions
curl.exe -I https://example.com
```

## Redirection `>` produit de l'UTF-16

**Symptôme** : un fichier créé avec `commande > fichier.txt` est illisible pour un autre outil (Linux, git diff bizarre, BOM visible `ÿþ`, taille double).

**Explication** : en PowerShell, `>` est un alias d'`Out-File`. Sous **PS 5.1**, l'encodage par défaut est **UTF-16 LE** (2 octets par caractère). PS 7 écrit de l'UTF-8 sans BOM. Un fichier UTF-16 n'est pas du « texte simple » pour la plupart des outils.

**Solution** : spécifiez toujours l'encodage, ou utilisez `Set-Content`/`Out-File` avec `-Encoding utf8` (PS 5.1 : UTF-8 **avec BOM** ; PS 7 : `-Encoding utf8NoBOM`, le défaut). Pour du texte multiplateforme, préférez `[System.IO.File]::WriteAllText()` (UTF-8 sans BOM partout).

```powershell
# Symptôme : PS 5.1 écrit de l'UTF-16
'test' | Out-File "$env:TEMP\enc.txt"
[System.IO.File]::ReadAllBytes("$env:TEMP\enc.txt")[0..1]   # => 255 254 (BOM UTF-16 LE)

# Solutions
'test' | Out-File "$env:TEMP\enc.txt" -Encoding utf8
'test' | Set-Content "$env:TEMP\enc.txt" -Encoding UTF8
[System.IO.File]::WriteAllText("$env:TEMP\enc.txt", 'test')   # UTF-8 sans BOM, garanti

Remove-Item "$env:TEMP\enc.txt" -ErrorAction SilentlyContinue
```

## La casse des comparaisons

**Symptôme** : `'Serveur01' -eq 'serveur01'` retourne `True` alors qu'on attendait une distinction, ou inversement un filtre par mot-clé ne matche pas alors que le texte contient bien le mot.

**Explication** : par défaut, les opérateurs PowerShell (`-eq`, `-like`, `-match`, `-in`, `switch`...) sont **insensibles à la casse**. Les versions **sensibles** se notent avec le préfixe `c` : `-ceq`, `-clike`, `-cmatch`, `-ccontains`...

**Solution** : utilisez les opérateurs en `c*` quand la casse compte (codes, identifiants, mots de passe hachés). Pour les comparaisons de chaînes « à la C », utilisez `[string]::Equals($a, $b, [StringComparison]::Ordinal)`.

```powershell
# Insensible par défaut
'ABC' -eq 'abc'      # => True
'ABC' -ceq 'abc'     # => False
'ABC' -clike 'ab*'   # => False
'ABC' -like 'ab*'    # => True
```

## `"5" -eq 5` est faux

**Symptôme** : une comparaison entre une valeur lue dans un CSV/JSON/une entrée utilisateur et un nombre échoue alors qu'elles « ont l'air égales ». Pire : `'10' -gt '9'` retourne `False`.

**Explication** : l'opérande de **gauche** fixe le type de comparaison. `'5' -eq 5` compare une chaîne : PowerShell convertit `5` en `'5'`... et `'5' -eq '5'` est vrai — mais `"5" -eq 5` avec des guillemets à gauche est bien vrai ; le piège réel apparaît quand **la gauche est une chaîne numérique mal typée** pour `-lt`/`-gt` : la comparaison devient **lexicographique** (`'10' < '9'`).

**Solution** : convertissez explicitement avant de comparer : `[int]$valeur -gt 9`. Après `Import-Csv`/`ConvertFrom-Json`, **toutes** les valeurs sont des chaînes : typez-les.

```powershell
# Comparaison de chaînes : lexicographique, pas numérique
'10' -gt '9'              # => False !
[int]'10' -gt [int]'9'    # => True

# Après Import-Csv, tout est chaîne : conversion indispensable
'ligne1', 'ligne2,id,150' | Set-Content "$env:TEMP\p.csv" -Force
Import-Csv "$env:TEMP\p.csv" -Header x,y,valeur |
    Where-Object { [int]$_.valeur -gt 100 }
Remove-Item "$env:TEMP\p.csv" -ErrorAction SilentlyContinue
```

## `-WhatIf` oublié avant une suppression massive

**Symptôme** : `Remove-Item -Recurse -Force` a supprimé plus (ou autre chose) que prévu ; impossible de revenir en arrière.

**Explication** : `-Recurse -Force` agit **sans aucune confirmation** et les jokers s'appliquent plus largement qu'attendu. Une variable `$dossier` vide ou mal initialisée transforme `Remove-Item "$dossier\*.log"` en suppression dans le répertoire **courant**.

**Solution** : réflexes obligatoires avant toute suppression récursive :
1. `Get-ChildItem <chemin> | Select-Object FullName` pour **relire** la cible ;
2. ajouter `-WhatIf` pour simuler ;
3. utiliser des chemins **absolus complets** ;
4. construire la liste puis la supprimer : `Get-ChildItem ... | Where-Object ... | Remove-Item -WhatIf`.

```powershell
# Préparer un terrain de test
New-Item -ItemType Directory -Path "$env:TEMP\piege_demo" -Force | Out-Null
1..3 | ForEach-Object { Set-Content "$env:TEMP\piege_demo\f$_.log" -Value 'x' }

# Étape 1 : voir ce qui serait touché
Get-ChildItem "$env:TEMP\piege_demo" -Filter *.log | Select-Object FullName

# Étape 2 : simuler
Get-ChildItem "$env:TEMP\piege_demo" -Filter *.log | Remove-Item -WhatIf

# Étape 3 : exécuter
Get-ChildItem "$env:TEMP\piege_demo" -Filter *.log | Remove-Item
Remove-Item "$env:TEMP\piege_demo" -Recurse -Force
```

## `$null` à gauche des comparaisons

**Symptôme** : `if ($liste -eq $null)` se comporte bizarrement : retourne une **liste vide**, ou vrai/faux incohérent selon le contenu de `$liste`.

**Explication** : quand un **tableau** est à gauche d'un opérateur de comparaison, PowerShell **filtre** le tableau au lieu de retourner un booléen. `@('a') -eq $null` retourne les éléments égaux à `$null` (rien), pas `False`.

**Solution** : convention PSScriptAnalyzer : placez toujours `$null` **à gauche** : `if ($null -eq $liste)`. `$null` n'étant pas une collection, l'opérateur fait une vraie comparaison.

```powershell
# Symptôme : le tableau à gauche transforme -eq en filtre
$liste = @('a', 'b')
($liste -eq $null) -is [bool]      # => False : ce n'est pas un booléen !

# Solution : $null à gauche
$null -eq $liste                   # => False (booléen propre)
$null -eq $inexistante             # => True
```

## PS 5.1 vs PS 7 : les différences qui mordent

**Symptôme** : un script marche sur une machine et pas sur une autre ; encodages, commandes manquantes, comportements de tri différents.

**Explication** : les deux éditions cohabitent souvent. Différences les plus courantes :

| Sujet | PS 5.1 (`powershell.exe`) | PS 7+ (`pwsh.exe`) |
|---|---|---|
| Encodage fichiers (`>`, `Out-File`) | UTF-16 LE | UTF-8 sans BOM |
| Alias `curl`/`wget` | `Invoke-WebRequest` | supprimés |
| `Sort-Object -Top` / `-Bottom` | absents | présents |
| `ForEach-Object -Parallel` | absent | présent |
| `Get-EventLog` | présent (déprécié) | absent (compat only) |
| `Export-Csv -Append` | absent | présent |
| `-SkipHttpErrorCheck` (IWR/IRM) | absent | présent |
| Opérateur ternaire `? :`, `&&`, `\|\|` | absents | présents |

**Solution** : détectez l'édition en tête de script : `$PSVersionTable.PSVersion` ; écrivez dans le sous-ensemble commun quand le script doit tourner partout ; sinon, exigez PS 7 en tête (`#Requires -Version 7`).

```powershell
# En tête de script : exiger une version minimale
#Requires -Version 5.1    # ou 7 pour utiliser -Parallel, ternaire, etc.

# Vérifier à la main
$PSVersionTable.PSVersion

# Compat : utiliser le sous-ensemble commun plutôt que les nouveautés PS7
# PS7 :  if ($ok) { 'oui' } else { 'non' }   <= ternaire, pas en 5.1
# Commun :
if ($ok) { 'oui' } else { 'non' }
```

## Chemins avec espaces et caractères spéciaux

**Symptôme** : `Set-Location C:\Program Files\Mon Dossier` échoue (« jeton inattendu ») ; `Get-Item 'a[1].txt'` ne trouve pas un fichier qui existe.

**Explication** : 1) un chemin avec espaces **non quoté** est découpé en plusieurs arguments. 2) Les crochets `[ ]` sont des **jokers** de motif pour les cmdlets (`-Path`) : `[1]` veut « un caractère quelconque parmi 1 ».

**Solution** : quottez tous les chemins (`"C:\Program Files\..."`), et pour les noms contenant `[`, `]`, utilisez le paramètre **`-LiteralPath`** (existe sur `Get-Item`, `Get-ChildItem`, `Remove-Item`, `Copy-Item`...). Les variables dans une chaîne quotée sont interpolées : `"$env:ProgramFiles\..."` marche.

```powershell
# Symptôme 1 : espace non quoté
# Set-Location C:\Program Files     # erreur de syntaxe
Set-Location "C:\Program Files"
Set-Location "$env:ProgramFiles"

# Symptôme 2 : crochets interprétés comme jokers
Set-Content -Path "$env:TEMP\a[1].txt" -Value 'test' -Force
Get-Item "$env:TEMP\a[1].txt" -ErrorAction SilentlyContinue        # => rien trouvé !
Get-Item -LiteralPath "$env:TEMP\a[1].txt"                          # => trouvé
Remove-Item -LiteralPath "$env:TEMP\a[1].txt" -Force
```

## Terminating vs non-terminating errors (le `try/catch` qui ne catch rien)

**Symptôme** : un `try/catch` ne « voit » pas l'erreur d'une cmdlet (`Get-Content`, `Invoke-WebRequest`...) qui échoue : l'erreur s'affiche en rouge, mais le script continue.

**Explication** : PowerShell distingue deux types d'erreurs. Les **terminating** (exceptions .NET, `throw`, erreurs de syntaxe) sautent au `catch`. Les **non-terminating** (échec de cmdlet par défaut : fichier absent, 404...) sont juste écrites dans le flux d'erreur et le pipeline continue — elles **n'entrent pas** dans le `catch`.

**Solution** : trois options, de la plus ciblée à la plus globale :
1. Ajouter `-ErrorAction Stop` sur la cmdlet concernée ;
2. `$ErrorActionPreference = 'Stop'` en tête de script (toutes les erreurs deviennent terminantes) ;
3. Utiliser `trap { continue }` (héritage, peu recommandé).

```powershell
# Symptôme : le catch n'est jamais atteint
try {
    Get-Content "C:\n-existe-pas.txt"    # erreur NON-terminante
} catch {
    'Jamais affiché en PS5/7 sans -ErrorAction Stop'
}

# Solution 1 : ciblée
try {
    Get-Content "C:\n-existe-pas.txt" -ErrorAction Stop
} catch {
    "Attrapé : $($_.Exception.Message)"
}

# Solution 2 : globale au script
$ErrorActionPreference = 'Stop'
try {
    Get-Content "C:\n-existe-pas.txt"
} catch {
    "Attrapé aussi (préférence globale)"
}
$ErrorActionPreference = 'Continue'
```

## Bonus : pièges rapides

- **`Select-Object` avant un export** : `Format-Table | Export-Csv` produit un CSV de mise en forme. Règle : ne jamais mettre `Format-*` avant `Export-*`.
- **`Measure-Object` retourne un objet** : `$stats.Sum`, pas `$stats` directement.
- **Une fonction qui « affiche »** : chaque expression non affectée part sur le pipeline ; ajoutez `| Out-Null` ou affectez (`$null = ...`) les valeurs intermédiaires.
- **`-eq` sur un tableau à gauche** : filtre au lieu de comparer (voir plus haut). Même logique pour `-like`, `-match`, `-contains` inversé.
- **`$MyInvocation.MyCommand.Path` est `$null`** en console : pour connaître le répertoire du script, utilisez `$PSScriptRoot` (vide en console interactive).
- **`Start-Process` ne capture pas la sortie** : utilisez `& program.exe args` pour la sortie standard, ou `-RedirectStandardOutput`.
- **`Get-Date` dans une chaîne quotée simple** : `'$date'` n'est pas interpolé — doubles quotes ou `$( )`.

---

*Retour : [README.md](README.md) — index des mémos.*
