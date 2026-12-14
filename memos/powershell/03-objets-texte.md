# 03 — Objets et texte

Le cœur de PowerShell : les commandes échangent des **objets** structurés, pas du texte. On filtre, trie, mesure, formate et exporte ces objets.

## Le pipeline d'objets

**À quoi ça sert** : comprendre que `Get-Process | Where-Object ...` transmet des objets .NET complets, ce qui permet de filtrer sur leurs propriétés sans parsing.

**Comment ça marche** : chaque cmdlet émet des objets un par un sur le pipeline ; la cmdlet suivante les reçoit via `$_. Le résultat final, lui, est mis en forme (tableau par défaut) au moment de l'affichage. C'est fondamentalement différent de bash, où le pipe transporte du texte qu'il faut découper.

Syntaxe : `Commande-Source | Commande-Filtre | Commande-Mise-en-forme`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `$_` (ou `$PSItem`) | Objet courant dans le bloc de script du pipeline | `{ $_.Name -eq 'explorer' }` |
| `|` | Opérateur de pipeline | `Get-Service | Where-Object Status -eq Running` |
| *(mise en forme)* | Appliquée automatiquement à l'affichage seulement | `Get-Process` |

### Exemples commentés

```powershell
# Le pipeline transporte des objets : on accède aux propriétés directement
Get-Process | Where-Object { $_.Name -eq 'explorer' } | Select-Object Name, Id, WorkingSet64

# La sortie reste des objets tant qu'on ne la met pas en forme :
# on peut chaîner autant de traitements qu'on veut
Get-Service |
    Where-Object { $_.Status -eq 'Running' } |
    Sort-Object DisplayName |
    Select-Object -First 3 DisplayName, Status

# Une fois "formaté" (Format-Table), le flux devient du texte de mise en forme :
# enchaîner un Where-Object APRÈS un Format-* ne filtre rien d'utile
# MAUVAIS :  Get-Process | Format-Table | Where-Object { $_.Name -eq 'x' }
# BON :      Get-Process | Where-Object { $_.Name -eq 'x' } | Format-Table
```

### Pièges

- Règle d'or : **filtrer/trier tôt, formater à la fin**. `Format-Table` détruit la structure d'objets.
- `$_` n'existe que **dans** le bloc de script d'une cmdlet de pipeline : en dehors, il vaut `$null`.

## `Select-Object`

**À quoi ça sert** : sélectionne des propriétés précises, ou un nombre limité d'objets (premiers/derniers).

**Comment ça marche** : `-Property` construit de nouveaux objets ne contenant que les propriétés listées (de type `PSCustomObject`) ; `-First`/`-Last`/`-Skip` opèrent sur la liste d'objets du pipeline. Les valeurs calculées s'écrivent avec une hashtable `@{N='Nom';E={ expression }}`.

Syntaxe : `Select-Object [[-Property] <object[]>] [-First <int>] [-Last <int>] [-Skip <int>] [-Unique] [-ExpandProperty <string>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Property` | Propriétés à garder (liste) | `-Property Name, Id` |
| `-First` | Prend les N premiers objets | `-First 5` |
| `-Last` | Prend les N derniers objets | `-Last 3` |
| `-Skip` | Ignore les N premiers objets | `-Skip 10 -First 5` |
| `-ExpandProperty` | Déplie une propriété : retourne ses valeurs, pas des objets | `-ExpandProperty Name` |
| `-Unique` | Déduplique les objets identiques | `-Property Name -Unique` |
| `@{N=;E=}` | Propriété calculée (Name/Expression) | `@{N='Mo';E={ $_.Length / 1MB }}` |

### Exemples commentés

```powershell
# Les 5 processus les plus gourmands en mémoire (Mo, calculés à la volée)
Get-Process |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First 5 Name,
        @{N='Mo';E={ [math]::Round($_.WorkingSet64 / 1MB, 1) }}

# Obtenir juste une liste de noms (chaînes), pas des objets
(Get-Service | Select-Object -First 5 -ExpandProperty Name)

# Sauter les 3 premiers, prendre les 2 suivants
1..10 | Select-Object -Skip 3 -First 2

# Créer un objet d'extraction avec seulement les champs utiles
Get-Item C:\Windows\notepad.exe | Select-Object Name, Length, LastWriteTime
```

### Pièges

- `-First 1` sur une source volumineuse **arrête le pipeline** dès le premier objet (efficace) — mais `Sort-Object` doit d'abord tout consommer.
- `-ExpandProperty` retourne des valeurs brutes : si la propriété n'existe pas, la valeur est `$null`, sans erreur.

## `Where-Object`

**À quoi ça sert** : filtre les objets du pipeline selon une condition (l'alias `where`/`?` existe).

**Comment ça marche** : évalue un bloc de script pour chaque objet ; l'objet passe seulement si le résultat est vrai. Il existe deux syntaxes : simplifiée (`Where-Object Status -eq Running`) et bloc de script (`Where-Object { $_.Status -eq 'Running' }`), cette dernière étant nécessaire pour les conditions composées.

Syntaxe : `Where-Object [-FilterScript] <scriptblock>` ou `Where-Object [-Property] <string> <opérateur> <valeur>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-FilterScript` | Bloc de script : `{ $_.Propriété <condition> }` | `{ $_.Length -gt 1MB }` |
| `-Property` + opérateur | Syntaxe simplifiée sans `$_` | `Where-Object Status -eq 'Running'` |
| `-Match` / `-Like` | Filtrage par motif (dans le bloc : `-match`, `-like`) | `{ $_.Name -like 'Win*' }` |
| `-Not` / `-ne` | Négation | `Where-Object Status -ne Running` |

### Exemples commentés

```powershell
# Fichiers de plus de 1 Mo dans C:\Windows
Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Length -gt 1MB } |
    Select-Object Name, @{N='Mo';E={ [math]::Round($_.Length/1MB,1) }}

# Syntaxe simplifiée (un seul critère)
Get-Process | Where-Object Name -eq 'explorer'

# Condition composée : -and / -or dans le bloc
Get-Service | Where-Object { $_.Status -eq 'Stopped' -and $_.StartType -eq 'Automatic' } |
    Select-Object -First 5 Name, Status, StartType

# Filtrer sur une propriété qui peut être nulle : tester explicitement
Get-Process | Where-Object { $_.Description -and $_.Description -ne '' } |
    Select-Object -First 3 Name, Description
```

### Pièges

- La syntaxe simplifiée `Where-Object Prop -eq valeur` compare **sensibles à la casse ?** Non : `-eq` ignore la casse. Mais elle ne gère qu'**un seul critère**.
- Accéder à une propriété inexistante (`$_.Foo -eq 'bar'`) est silencieusement vrai quand `$_.Foo` vaut `$null` : les objets ne correspondant pas disparaissent sans erreur.

## `Sort-Object`

**À quoi ça sert** : trie les objets du pipeline selon une ou plusieurs propriétés (alias `sort`).

**Comment ça marche** : collecte **tous** les objets avant de trier (impossible de streamer), puis réémet dans l'ordre. `-Descending` inverse ; plusieurs propriétés se donnent dans l'ordre de priorité ; les valeurs `$null` vont en fin de liste.

Syntaxe : `Sort-Object [[-Property] <object[]>] [-Descending] [-Unique] [-Top <int>] [-Bottom <int>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Property` | Propriété(s) de tri | `-Property Length` |
| `-Descending` | Ordre décroissant (global) | `-Descending` |
| `@{E=;Descending=}` | Tri par propriété calculée, sens par clé | `@{E='Length';Descending=$true}` |
| `-Unique` | Élimine les doublons après tri | `-Unique` |
| `-Top` / `-Bottom` | N premiers/derniers après tri | `-Top 5` |

### Exemples commentés

```powershell
# 3 plus gros fichiers de C:\Windows (notez : trier PUIS prendre)
Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue |
    Sort-Object Length -Descending | Select-Object -First 3 Name, Length

# Tri multi-critères : par extension puis par taille décroissante
Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue |
    Sort-Object Extension, @{E='Length';Descending=$true} |
    Select-Object -First 5 Name, Extension, Length

# Les 5 derniers services triés alphabétiquement (plus court que sort + select)
Get-Service | Sort-Object DisplayName -Bottom 5 | Select-Object DisplayName

# Tri insensible à la casse par défaut ; -CaseSensitive existe pour l'inverser
('b','A','c','B') | Sort-Object -Unique
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : `-Top`/`-Bottom` n'existent **que** depuis PS 7 (alternatives PS 5.1 : `Sort-Object ... | Select-Object -First N`).
- Le tri en texte mélange chiffres et lettres de façon lexicographique : `10` vient avant `9`. Triez sur une propriété numérique (`Length`, pas une chaîne).

## `Measure-Object`

**À quoi ça sert** : calcule des statistiques (nombre, somme, moyenne, min, max) sur les propriétés des objets ou sur du texte.

**Comment ça marche** : consomme le pipeline et retourne **un seul** objet `GenericMeasureInfo` dont les propriétés (`Count`, `Sum`, `Average`...) sont lues individuellement. Sans `-Property`, il ne compte que les objets.

Syntaxe : `Measure-Object [[-Property] <string[]>] [-Sum] [-Average] [-Minimum] [-Maximum] [-Line] [-Word] [-Character]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Sum` | Somme de la propriété | `Measure-Object Length -Sum` |
| `-Average` | Moyenne | `-Average` |
| `-Minimum` / `-Maximum` | Extrêmes | `-Minimum -Maximum` |
| `-Line` / `-Word` / `-Character` | Statistiques sur du texte (lignes/mots/caractères) | `Get-Content x.txt | Measure-Object -Line` |
| `-Property` | Propriété numérique à mesurer | `-Property Length` |

### Exemples commentés

```powershell
# Nombre d'objets (le plus fréquent)
(Get-Service).Count                       # équivalent rapide
Get-Service | Measure-Object              # => Count = 261 (par ex.)

# Taille totale et moyenne d'un dossier
Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue |
    Measure-Object Length -Sum -Average -Maximum |
    Select-Object Count, Sum, Average, Maximum

# Compter les lignes d'un fichier
Get-Content "$env:TEMP\demo.txt" -ErrorAction SilentlyContinue | Measure-Object -Line

# Récupérer une valeur seule dans une variable
$stats = Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum
"Total : $([math]::Round($stats.Sum / 1MB, 1)) Mo"
```

### Pièges

- `Measure-Object` retourne un **objet** : `$resultat` seul affiche tout, mais `$resultat.Sum` donne la valeur utile.
- Sur une propriété non numérique, `-Sum` échoue ; sur des objets hétérogènes, les `$null` sont ignorés (le `Count` reste juste).

## `Select-String`

**À quoi ça sert** : chercher une expression ou un motif dans des fichiers ou du texte (le `grep` de PowerShell).

**Comment ça marche** : par défaut, insensible à la casse (`-CaseSensitive` pour l'inverse) et accepte une regex ; `-SimpleMatch` désactive la regex. Retourne des objets `MatchInfo` avec `Filename`, `LineNumber`, `Line`, et la correspondance dans `Matches`. Recherche plusieurs fichiers avec des jokers ou via `Get-ChildItem`.

Syntaxe : `Select-String [-Pattern] <string[]> [-Path <string[]>] [-SimpleMatch] [-CaseSensitive] [-Context <int[]>] [-Recurse]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Pattern` | Motif (regex par défaut, plusieurs possibles) | `-Pattern 'ERROR|FATAL'` |
| `-Path` | Fichier(s) à examiner | `-Path C:\Logs\*.log` |
| `-SimpleMatch` | Recherche littérale (pas de regex) | `-SimpleMatch 'a.b'` |
| `-CaseSensitive` | Respect de la casse | `-CaseSensitive` |
| `-Context` | N lignes avant/après la correspondance | `-Context 2,2` |
| `-Recurse` | Avec un dossier (via pipeline GCI) | — |
| `-List` | Un seul match par fichier | `-List` |

### Exemples commentés

```powershell
# Chercher "erreur" (casse indifférente) dans un fichier
Set-Content "$env:TEMP\demo.txt" -Value "INFO: demarrage", "ERREUR: disque plein", "INFO: fin"
Select-String -Path "$env:TEMP\demo.txt" -Pattern 'erreur'

# Regex : trouver les lignes qui commencent par ERREUR
Select-String -Path "$env:TEMP\demo.txt" -Pattern '^ERREUR'

# Obtenir le nom de fichier et le numéro de ligne proprement
Select-String -Path "$env:TEMP\demo.txt" -Pattern 'erreur' |
    Select-Object Filename, LineNumber, Line

# Chercher dans une ARBORESCENCE (pipeline Get-ChildItem)
Get-ChildItem C:\Windows\Temp -Filter *.log -ErrorAction SilentlyContinue |
    Select-String -Pattern 'failed'

# Contexte : 1 ligne avant et 1 après chaque match
Select-String -Path "$env:TEMP\demo.txt" -Pattern 'erreur' -Context 1,1
```

### Pièges

- Le motif est une **regex** : chercher `1.5` matche `1x5` ; pour un texte littéral, ajoutez `-SimpleMatch`.
- Avec un pipeline de **chaînes** (pas de fichiers), le résultat n'a pas de `Filename`/`LineNumber` : seulement `Line` et `Matches`.

## `Format-Table` / `Format-List`

**À quoi ça sert** : mettre en forme l'affichage pour un humain : tableau (`Format-Table`/`ft`) ou liste propriété=valeur (`Format-List`/`fl`).

**Comment ça marche** : ces commandes produisent des objets de mise en forme, affichés immédiatement. Elles doivent être **la dernière** du pipeline. `Format-List` affiche toutes les propriétés (même cachées par la vue tableau par défaut) ; `Format-Table` en sélectionne quelques-unes et tronque.

Syntaxe : `Format-Table [[-Property] <object[]>] [-AutoSize] [-Wrap]` / `Format-List [[-Property] <object[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Property` | Propriétés à afficher, dans l'ordre | `-Property Name, Id` |
| `-AutoSize` | Largeur des colonnes ajustée au contenu | `-AutoSize` |
| `-Wrap` | Ne tronque pas : passe à la ligne | `-Wrap` |
| `-GroupBy` | Regroupe les lignes par valeur de propriété | `-GroupBy Status` |
| `-Force` | Affiche les propriétés cachées/erreur | `-Force` |

### Exemples commentés

```powershell
# Tableau compact de services en marche
Get-Service | Where-Object Status -eq 'Running' |
    Select-Object -First 5 |
    Format-Table Name, DisplayName -AutoSize

# Liste détaillée : toutes les propriétés d'un processus
Get-Process -Name explorer | Format-List Name, Id, Path, StartTime

# Les deux se combinent rarement : choisir selon le nombre de propriétés
Get-Item C:\Windows\notepad.exe | Format-List *   # tout voir
```

### Pièges

- ⚠️ **Piège majeur** : `Format-Table` **casse le pipeline**. `Get-Process | Format-Table | Export-Csv` produit un CSV illisible. Formattez toujours en dernier.
- Un tableau tronque les colonnes trop larges sans prévenir : ajoutez `-AutoSize -Wrap` ou sélectionnez moins de propriétés.

## `ConvertTo-Json` / `ConvertFrom-Json`

**À quoi ça sert** : sérialiser des objets PowerShell en JSON (pour API, fichiers de config) et transformer du JSON en objets PowerShell.

**Comment ça marche** : `ConvertTo-Json` reçoit des objets et produit une chaîne JSON ; `ConvertFrom-Json` prend une chaîne (ou le pipeline ligne par ligne) et produit des objets — tableaux, `[PSCustomObject]` (PS7+) ou `[PSCustomObject]`/`PSCustomObject` similaire (PS 5.1). Ces objets sont ensuite manipulables avec les cmdlets habituelles.

Syntaxe : `ConvertTo-Json [-InputObject] <object> [-Depth <int>] [-Compress]` / `ConvertFrom-Json [-InputObject] <string>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Depth` (To) | Profondeur de sérialisation (défaut 2 !) | `-Depth 10` |
| `-Compress` (To) | JSON sur une seule ligne (compact) | `-Compress` |
| `-AsArray` (To, PS7+) | Force un tableau même pour 1 objet | `-AsArray` |
| `-InputObject` (From) | Chaîne JSON à convertir (PS7 accepte un tableau de lignes) | — |
| `-NoEnumerate` (From, PS7) | Ne déplie pas les tableaux d'une ligne | — |

### Exemples commentés

```powershell
# Transformer un objet en JSON
$info = [PSCustomObject]@{ Nom = 'serveur01'; IPs = @('10.0.0.1','10.0.0.2'); Actif = $true }
$info | ConvertTo-Json

# JSON compact (une seule ligne, pour un fichier de config)
$info | ConvertTo-Json -Compress

# LIRE du JSON : ConvertFrom-Json puis accéder aux propriétés
$json = '{"nom":"prod-01","tags":["web","db"]}'
$objet = $json | ConvertFrom-Json
$objet.nom        # => prod-01
$objet.tags[1]    # => db

# Aller-retour : objets -> JSON -> objets
$services = Get-Service | Select-Object -First 3 Name, Status
$roundtrip = $services | ConvertTo-Json | ConvertFrom-Json
$roundtrip[0].Name
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : sous PS 5.1, `ConvertFrom-Json` ne gère **pas** les tableaux JSON de plus d'un niveau sans efforts (`-InputObject` unique) et `ConvertTo-Json` échoue sur des structures très imbriquées ; PS 7 est bien plus robuste (et gère `-AsArray`).
- `-Depth` par défaut est **2** : au-delà, les niveaux profonds deviennent des chaînes de type `"System.Object[]"` sans avertissement bloquant. Montez `-Depth` explicitement.
- Un objet **unique** sérialisé puis désérialisé ne revient pas forcément dans un tableau : attention aux scripts qui supposent un tableau.

## `Export-Csv` / `Import-Csv`

**À quoi ça sert** : enregistrer des objets dans un CSV (Excel-compatible) et recharger un CSV en objets.

**Comment ça marche** : `Export-Csv` sérialise les propriétés des objets en colonnes (une ligne par objet) ; `Import-Csv` relit le CSV et recrée des objets dont **toutes les valeurs sont des chaînes**. `-NoTypeInformation` (inutile en PS 7, obligatoire en PS 5.1 pour éviter la ligne `#TYPE`) et `-Delimiter` gèrent les particularités.

Syntaxe : `Export-Csv [-Path] <string> [-Delimiter <char>] [-NoTypeInformation] [-Encoding <string>]` / `Import-Csv [-Path] <string> [-Delimiter <char>] [-Header <string[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Fichier CSV cible (Export) ou source (Import) | `-Path rapport.csv` |
| `-Delimiter` | Séparateur (`,` par défaut ; `;` fréquent en FR) | `-Delimiter ';'` |
| `-NoTypeInformation` | Supprime la ligne `#TYPE` (PS 5.1) | `-NoTypeInformation` |
| `-Encoding` | Encodage d'écriture | `-Encoding UTF8` |
| `-Header` (Import) | Remplace les en-têtes du fichier | `-Header Nom,Age` |
| `-Append` (Export, PS7+) | Ajoute au CSV existant | `-Append` |

### Exemples commentés

```powershell
# Exporter des processus en CSV (converti pour Excel)
Get-Process | Select-Object -First 5 Name, Id, WorkingSet64 |
    Export-Csv -Path "$env:TEMP\processus.csv" -NoTypeInformation -Encoding UTF8

# Recharger le CSV : objets manipulables, valeurs en chaînes
$donnees = Import-Csv -Path "$env:TEMP\processus.csv"
$donnees | Select-Object -First 2 Name, Id
# Les nombres sont des chaînes : conversion explicite si besoin
$donnees | ForEach-Object { [int]$_.Id }

# CSV français avec point-virgule
$donnees | Export-Csv -Path "$env:TEMP\processus.csv" -Delimiter ';' -NoTypeInformation
Import-Csv -Path "$env:TEMP\processus.csv" -Delimiter ';' | Select-Object -First 1 Name

# Filtrer directement sur un CSV
Import-Csv "$env:TEMP\processus.csv" | Where-Object { $_.Name -like 'svchost*' }
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : `-Append` n'existe dans `Export-Csv` que depuis PS 7 ; sous PS 5.1, utilisez `Add-Content` sur un CSV avec le même formatage. Et `-NoTypeInformation` est le comportement par défaut en PS 7 (paramètre accepté mais ignoré).
- Les valeurs `$null` deviennent des chaînes vides dans le CSV : en relecture, un champ vide donne `''`, pas `$null`.
- Toujours typer après `Import-Csv` si vous faites des comparaisons numériques : `'100' -gt '99'` est FAUX en comparaison de chaînes.

## `Out-String`

**À quoi ça sert** : convertir les objets du pipeline en une seule chaîne de texte, avec la mise en forme console.

**Comment ça marche** : applique le formateur par défaut puis retourne une chaîne (avec sauts de ligne intégrés). Utile pour mettre un tableau dans une boîte de dialogue, un e-mail ou un log multiligne. Comme `Format-*`, elle fige le format : à placer en fin de pipeline.

Syntaxe : `Out-String [-Width <int>] [-Stream]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Width` | Largeur de rendu (défaut : largeur console) | `-Width 200` |
| `-Stream` (PS7+) | Une chaîne par objet au lieu d'une seule chaîne | `-Stream` |

### Exemples commentés

```powershell
# Mettre un tableau dans une chaîne (message de log, mail...)
$rapport = Get-Service | Select-Object -First 3 Name, Status | Out-String
Write-Output "Voici l'état des services :`n$rapport"

# Éviter la troncature dans un fichier ou une variable
Get-Process | Select-Object -First 5 Name, Path | Out-String -Width 200

# Comparer : sans Out-String, on a des objets ; avec, une chaîne unique
(Get-Process | Select-Object -First 2 -Property Name).GetType().Name   # Object[]
(Get-Process | Select-Object -First 2 Name | Out-String).GetType().Name  # String
```

### Pièges

- `Out-String` ajoute un saut de ligne final : utilisez `.TrimEnd()` ou `.Trim()` avant d'insérer dans un message.
- La largeur par défaut suit la console : dans un script planifié (sans console), elle peut être étroite — fixez `-Width`.

---

*Suite : [04-variables-types.md](04-variables-types.md) — types et variables.*
