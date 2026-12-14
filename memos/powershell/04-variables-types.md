# 04 — Variables et types

Déclarer, typer et organiser les données : types natifs, interpolation, tableaux, hashtables, objets personnalisés, variables d'environnement, portée.

## Types de base (`[string]`, `[int]`, `[datetime]`...)

**À quoi ça sert** : PowerShell est dynamiquement typé, mais les **casts de type** (`[int]`, `[datetime]`...) garantissent des conversions explicites et détectent tôt les erreurs.

**Comment ça marche** : PowerShell convertit automatiquement à droite de l'opérateur (`"5" + 5` → `55` en concaténation de chaîne, mais `5 + "5"` → `10` car le premier opérande fixe le type). Un cast explicite `[type]valeur` convertit ou lève une erreur. Les types les plus utilisés : `[string]`, `[int]`, `[long]`, `[double]`, `[bool]`, `[datetime]`, `[timespan]`, `[guid]`.

Syntaxe : `[type]$variable = valeur` ou `$resultat = [type]$expression`

### Paramètres

| Type | Rôle | Exemple |
|---|---|---|
| `[string]` | Chaîne de caractères | `[string]42` → `'42'` |
| `[int]` / `[long]` | Entier 32 / 64 bits | `[int]'123'` |
| `[double]` / `[decimal]` | Réel (précision standard / exacte pour l'argent) | `[double]'3.14'` |
| `[bool]` | Booléen (`$true`/`$false`) | `[bool]'true'` |
| `[datetime]` | Date et heure | `[datetime]'2025-01-15'` |
| `[timespan]` | Durée | `[timespan]::FromHours(2)` |
| `[math]` | Classe utilitaire (statics : `::Round`, `::Floor`) | `[math]::Round(3.7)` |

### Exemples commentés

```powershell
# Cast explicite : convertir une chaîne en entier
[int]'42' + 8          # => 50 (sinon '42' + 8 => '428'!)

# Convertir une chaîne en date
$d = [datetime]'2025-06-01 14:30'
$d.DayOfWeek

# Manipuler des dates : méthodes et opérateurs
$demain = (Get-Date).AddDays(1)
$age = (Get-Date) - $d          # TimeSpan
$age.Days

# Arrondi et formatage
[math]::Round(1234.5678, 2)                 # => 1234.57
'{0:N2} {1:P1}' -f 1234.5678, 0.25          # => 1 234,57 25,0 % (fr)

# Types .NET utiles
[guid]::NewGuid()
[timeSpan]::FromMinutes(90).TotalHours      # => 1.5
```

### Pièges

- `"5" -eq 5` est **faux** : l'opérateur de gauche fixe le type. Voir 09-pieges.md.
- Le séparateur décimal dépend de la culture (`,` en fr-FR) : `[double]'3.14'` échoue sous culture française — utilisez la culture invariante si besoin : `[double]::Parse('3.14', [cultureinfo]::InvariantCulture)`.

## Interpolation `"$( )"`

**À quoi ça sert** : insérer des valeurs de variables ou des **expressions** dans une chaîne entre doubles quotes.

**Comment ça marche** : dans `"..."`, `$variable` est remplacée par sa valeur ; `$(expression)` évalue l'expression puis interpole son résultat. Entre **apostrophes** (`'...'`), rien n'est interpolé : la chaîne est littérale. C'est la distinction fondamentale entre les deux types de quotes.

Syntaxe : `"Texte $variable et $(expression)"` vs `'Texte $variable'`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `$variable` | Interpolation simple | `"Salut $nom"` |
| `$(expression)` | Interpolation d'expression/complexe | `"Total : $(2+3)"` |
| `${nom}` | Délimite le nom de variable (utile avec caractères accolés) | `"${env:TEMP}\fichier.txt"` |
| `'...'` | Aucune interpolation (littéral) | `'Le dossier est $env:TEMP'` |
| `` ` `` (backtick) | Échappement d'un `$` en doubles quotes | "`coût : `` `$100" |

### Exemples commentés

```powershell
$nom = 'Alice'

# Interpolation simple
"Bonjour $nom"                # => Bonjour Alice

# Entre apostrophes : AUCUNE interpolation
'Bonjour $nom'                # => Bonjour $nom

# Expression calculée : "$( )"
"Total : $(3 * 7) euros"      # => Total : 21 euros

# Propriétés d'objet : il FAUT $( ) autour de la propriété
$fichier = Get-Item C:\Windows\notepad.exe
"Taille : $($fichier.Length) octets"   # => Taille : 200704 octets (par ex.)
"Taille : $fichier.Length"             # => MAUVAIS : affiche l'objet puis '.Length'

# Chemins : ${ } évite l'ambiguïté avec le caractère suivant
"Fichier : ${env:TEMP}test.txt"

# Concaténation via -f (alternative robuste)
"Nombre : {0:D5}" -f 42       # => Nombre : 00042
```

### Pièges

- `$obj.propriété` dans une chaîne affiche l'objet **entier** puis `.propriété` littéralement : mettez toujours `$( )` autour : `"$($obj.propriété)"`.
- Le backtick `` ` `` est l'échappement PowerShell ; pour un `$` littéral en doubles quotes : `` "`$PATH" ``.

## Tableaux

**À quoi ça sert** : stocker et manipuler des listes ordonnées d'éléments (types mélangés autorisés).

**Comment ça marche** : `@(...)` crée un tableau ; la virgule seule crée aussi un tableau (`1,2,3`). L'accès se fait par index **0-based** (`$tab[0]`). `+=` crée un **nouveau** tableau (coûteux en boucle) : préférez `[System.Collections.Generic.List[string]]` ou le pipeline pour de gros volumes.

Syntaxe : `$tab = @(valeur1, valeur2)` — accès : `$tab[index]` — tranche : `$tab[0..2]`

### Paramètres

| Opération | Rôle | Exemple |
|---|---|---|
| `@(...)` | Construction explicite (même pour 1 élément) | `@(1, 2, 3)` |
| `$tab.Count` / `.Length` | Nombre d'éléments | `$tab.Count` |
| `$tab[i]` | Accès par index (0-based) | `$tab[0]` |
| `$tab[-1]` | Dernier élément | `$tab[-1]` |
| `$tab[a..b]` | Tranche (plage d'indices) | `$tab[0..2]` |
| `-join`, `-split` | Joindre / découper | `$tab -join ';'` |
| `| ForEach-Object` | Itérer en pipeline | `$tab | ForEach-Object { $_ * 2 }` |

### Exemples commentés

```powershell
# Créer un tableau
$fruits = @('pomme', 'banane', 'cerise')
$fruits.Count          # => 3

# Accéder aux éléments
$fruits[0]             # => pomme (premier)
$fruits[-1]            # => cerise (dernier)
$fruits[0..1]          # => pomme, banane

# Ajouter (crée un nouveau tableau)
$fruits += 'kiwi'

# Filtrer et transformer
$fruits | Where-Object { $_ -like '*an*' }          # => banane
$fruits | ForEach-Object { $_.ToUpper() }

# Joindre en une chaîne
$fruits -join ' | '    # => pomme | banane | cerise | kiwi

# Tableau d'objets : le cas le plus courant en PowerShell
$fichiers = Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue | Select-Object -First 3
$fichiers[0].Name
```

### Pièges

- `$tab = 'un-seul'` **n'est pas** un tableau : `$tab.Count` échoue sous PS 5.1 (retourne 1 sous PS 3+ grâce à la propriété magique). Forcez `@('un-seul')` pour être sûr.
- `+=` sur un gros tableau (10 000+) est très lent : préférez `$liste = [System.Collections.Generic.List[object]]::new()` puis `$liste.Add($item)`.

## Hashtables

**À quoi ça sert** : associer des **clés** à des **valeurs** (dictionnaire), pour des données nommées, des options, des structures de config.

**Comment ça marche** : `@{}` crée une hashtable (unordered) ; l'accès se fait par `$hash.cle` ou `$hash['cle']`. Pour un ordre garanti, `[ordered]@{}`. Les clés sont insensibles à la casse par défaut. C'est aussi la syntaxe utilisée pour les paramètres splatting (`@params`) et les propriétés calculées.

Syntaxe : `$hash = @{ cle1 = valeur1; cle2 = valeur2 }` — accès : `$hash.cle` ou `$hash['cle']`

### Paramètres

| Opération | Rôle | Exemple |
|---|---|---|
| `@{ k = v }` | Création | `@{ nom='Alice'; age=30 }` |
| `[ordered]@{ }` | Hashtables ordonnées | `[ordered]@{ a=1; b=2 }` |
| `$hash.cle = v` | Ajout/modification | `$hash.age = 31` |
| `$hash.Remove('cle')` | Suppression d'une clé | `$hash.Remove('age')` |
| `$hash.ContainsKey('cle')` | Test d'existence d'une clé | `$hash.ContainsKey('nom')` |
| `.Keys` / `.Values` | Listes des clés / valeurs | `$hash.Keys` |
| `@hash` (splatting) | Passer une hashtable comme paramètres nommés | `@opts` |

### Exemples commentés

```powershell
# Créer et lire une hashtable
$serveur = @{ nom = 'prod-01'; ip = '10.0.0.5'; role = 'web' }
$serveur.nom          # => prod-01
$serveur['ip']        # => 10.0.0.5

# Modifier, ajouter, tester
$serveur.port = 8080
$serveur.ContainsKey('role')    # => True

# Itérer sur les paires clé/valeur
foreach ($paire in $serveur.GetEnumerator()) {
    "$($paire.Key) = $($paire.Value)"
}

# Ordonnée : l'ordre d'affichage suit l'ordre de déclaration
$ordo = [ordered]@{ premier = 1; deuxieme = 2; troisieme = 3 }
$ordo

# Splatting : passer une hashtable comme paramètres nommés (très lisible)
$params = @{ Path = "$env:TEMP\memo_demo"; Force = $true }
New-Item @params -ItemType Directory
```

### Pièges

- Une hashtable classique **ne préserve pas l'ordre** : deux exécutions peuvent lister les clés différemment. `[ordered]@{}` si l'ordre compte (notamment pour du JSON).
- Accéder à une clé inexistante donne `$null` **sans erreur** : un nom de clé mal orthographié passe inaperçu.

## `$null` vs chaîne vide

**À quoi ça sert** : distinguer « pas de valeur » (`$null`) de « valeur vide » (`''`) — deux choses différentes aux comportements différents.

**Comment ça marche** : `$null` est l'absence de valeur ; `''` est une chaîne de longueur zéro. Les comparaisons : `$x -eq $null` (attention à la casse et à la position, voir 09-pieges.md) ; `[string]::IsNullOrEmpty($x)` capture les deux ; `-eq ''` teste la chaîne vide seulement. Une variable non initialisée est `$null`.

Syntaxe : `$x -eq $null` / `[string]::IsNullOrEmpty($x)` / `-not $x`

### Paramètres

| Test | Rôle | Exemple |
|---|---|---|
| `$null -eq $x` | Teste la valeur nulle (forme sûre) | `$null -eq $resultat` |
| `$x -eq ''` | Teste la chaîne vide uniquement | `($x -eq '')` |
| `[string]::IsNullOrEmpty($x)` | Capte `$null` **et** `''` | `[string]::IsNullOrEmpty($nom)` |
| `-not $x` | Vrai si `$null`, `''`, `0` ou `$false` | `-not $option` |
| `.Count` | Sur `$null` : erreur PS 5.1, 0 en PS 3+ | — |

### Exemples commentés

```powershell
$a = $null
$b = ''

# Distinguer les deux
$a -eq $null     # => True
$b -eq $null     # => False
$b -eq ''        # => True

# Le test universel pour une "chaîne utilisable"
[string]::IsNullOrEmpty($a)     # => True
[string]::IsNullOrEmpty($b)     # => True
[string]::IsNullOrWhiteSpace('   ')   # => True (espaces seuls)

# Vérité / fausseté : $null, '', 0 et $false sont "falsy"
if (-not $a) { '$a est falsy' }
if (-not $b) { '$b est falsy aussi' }

# Le piège du -eq : dans une COMPARAISON de collection, -eq filtre !
@('x', $null, 'y') -eq $null     # => retourne $null (élément filtré), pas True/False
```

### Pièges

- Écrivez toujours `$null -eq $x` (avec `$null` **à gauche**) : `$x -eq $null` peut être interprété comme un filtre de tableau. Voir 09-pieges.md.
- Une fonction qui retourne `$null` ou `''` selon le cas fait bugger les tests `.Count` : normalisez vos retours.

## Variables d'environnement `$env:`

**À quoi ça sert** : lire et modifier les variables d'environnement Windows (`PATH`, `TEMP`, `USERNAME`...) de la session courante.

**Comment ça marche** : `$env:NOM` lit la variable ; `$env:NOM = valeur` la modifie **pour le process courant seulement** (et ses enfants). Les modifications ne survivent pas à la fermeture de la session. Pour voir tout : `Get-ChildItem env:`.

Syntaxe : `$env:NOM` (lecture) — `$env:NOM = 'valeur'` (écriture) — `Remove-Item env:NOM` (suppression)

### Paramètres

| Opération | Rôle | Exemple |
|---|---|---|
| `$env:TEMP` | Lire une variable | `$env:TEMP` |
| `$env:NOM = v` | Définir pour la session | `$env:LOG_LEVEL = 'debug'` |
| `Get-ChildItem env:` | Lister toutes les variables | `Get-ChildItem env: | Where-Object Name -like '*PATH*'` |
| `[Environment]::SetEnvironmentVariable()` | Modifier de façon **persistante** (utilisateur ou machine) | Voir exemple |
| `[Environment]::GetEnvironmentVariable(n, cible)` | Lire la valeur persistante | `...('PATH','Machine')` |

### Exemples commentés

```powershell
# Variables courantes
$env:TEMP          # dossier temporaire de l'utilisateur
$env:USERNAME      # nom d'utilisateur
$env:COMPUTERNAME  # nom de la machine

# Définir une variable pour la session en cours (et les processus enfants)
$env:APP_MODE = 'test'

# Ajouter un dossier au PATH de la session
$env:PATH = "$env:PATH;C:\Tools\MonOutil"

# Définir de façon PERSISTANTE (nécessite parfois des droits selon la cible)
[Environment]::SetEnvironmentVariable('APP_MODE', 'test', 'User')     # pour l'utilisateur
[Environment]::GetEnvironmentVariable('APP_MODE', 'User')             # relire la valeur persistante
# Nettoyage :
[Environment]::SetEnvironmentVariable('APP_MODE', $null, 'User')
```

### Pièges

- `$env:FOO = 'x'` n'est **pas persistant** : un nouveau shell ne le verra pas. Utilisez `[Environment]::SetEnvironmentVariable(..., 'User'|'Machine')` pour la persistance.
- Un process lancé **avant** la modification ne voit pas la nouvelle valeur (l'environnement est copié au lancement).
- ⚠️ **PS 5.1 vs 7** : modifier `$env:PATH` persistant ne met pas à jour la session courante sous PS 5.1 ; il faut recharger manuellement.

## Portée des variables (scope)

**À quoi ça sert** : comprendre où une variable est visible — local, script, global — pour éviter les bugs de « variable invisible ».

**Comment ça marche** : PowerShell a des portées hiérarchiques : `global` (session), `script` (fichier en cours), `local` (bloc/fonction). Une fonction **lit** les variables parents mais **écrit** dans sa portée locale. Les modificateurs `$global:x`, `$script:x`, `$local:x` forcent une portée. Les scripts lancés créent leur propre portée.

Syntaxe : `$x = v` (local) — `$global:x = v` — `$script:x = v`

### Paramètres

| Modificateur | Rôle | Exemple |
|---|---|---|
| *(aucun)* | Portée locale du bloc courant | `$x = 1` |
| `$global:x` | Visible partout dans la session | `$global:compteur = 0` |
| `$script:x` | Visible dans tout le fichier script | `$script:total++` |
| `$private:x` | Invisible aux portées enfants | `$private:secret = 'x'` |
| `Get-Variable -Scope` | Inspecter les variables d'une portée | `Get-Variable -Scope Script` |

### Exemples commentés

```powershell
# Une fonction LIT les variables parentes...
$nom = 'Alice'
function Test-Lecture { "Vu dans la fonction : $nom" }
Test-Lecture              # => Vu dans la fonction : Alice

# ...mais ne les MODIFIE pas : son assignation est locale
function Test-Ecriture { $nom = 'Bob' }
Test-Ecriture
$nom                      # => Alice (inchangé !)

# Forcer une écriture dans la portée globale (à utiliser avec parcimonie)
function Test-Global { $script:nom = 'Charlie' }   # dans un fichier : $script:
Test-Global
$nom                      # => Charlie

# Portée script : partagée entre toutes les fonctions du MÊME fichier
$script:compteur = 0
function Increment { $script:compteur++ }
Increment; Increment
$script:compteur          # => 2
```

### Pièges

- Modifier une variable parente depuis une fonction **ne marche pas** sans modificateur : `$x = 5` dans la fonction crée un `$x` local. C'est le bug classique « pourquoi ma variable n'a pas changé ? ».
- `$global:` dans un **module** ou un script exécuté peut avoir des effets de bord sur la session de l'utilisateur : préférez `$script:`.
- Retourner une valeur (`$x`) est plus propre et testable que muter une variable globale.

## `[PSCustomObject]`

**À quoi ça sert** : créer un objet avec des propriétés nommées — la façon propre de structurer des données dans un script.

**Comment ça marche** : `[PSCustomObject]@{ prop = valeur; ... }` construit un objet dont l'ordre des propriétés est préservé ; contrairement à une hashtable, il est affiché proprement, triable et exportable en CSV/JSON sans transformation. PS 5.1 et 7 le traitent de façon cohérente.

Syntaxe : `[PSCustomObject]@{ Prop1 = valeur1; Prop2 = valeur2 }`

### Paramètres

| Opération | Rôle | Exemple |
|---|---|---|
| `[PSCustomObject]@{}` | Créer l'objet | `[PSCustomObject]@{ Nom='x'; Age=30 }` |
| `$obj.Propriété` | Lire une propriété | `$obj.Nom` |
| `Add-Member` | Ajouter une propriété après coup | Voir exemple |
| `.PSObject.Properties` | Itérer sur les propriétés | Voir exemple |

### Exemples commentés

```powershell
# Créer un objet structuré
$utilisateur = [PSCustomObject]@{
    Nom   = 'Alice'
    Age   = 30
    Actif = $true
}
$utilisateur
$utilisateur.Age        # => 30

# Pipeline : tri, filtrage, export fonctionnent comme avec les cmdlets
$equipe = @(
    [PSCustomObject]@{ Nom='Alice'; Age=30 }
    [PSCustomObject]@{ Nom='Bob';   Age=25 }
)
$equipe | Sort-Object Age | Select-Object -First 1 Nom

# Export CSV direct (chaque objet = une ligne, propriétés = colonnes)
$equipe | Export-Csv -Path "$env:TEMP\equipe.csv" -NoTypeInformation
Import-Csv "$env:TEMP\equipe.csv"

# Ajouter une propriété à un objet existant
$utilisateur | Add-Member -NotePropertyName Ville -NotePropertyValue 'Paris'
$utilisateur.Ville

# Nettoyage
Remove-Item "$env:TEMP\equipe.csv" -Force -ErrorAction SilentlyContinue
```

### Pièges

- Deux objets `[PSCustomObject]` avec des **propriétés différentes** exportés en même CSV : les colonnes suivent le premier objet, les autres valeurs sont perdues. Uniformisez les propriétés.
- Contrairement à une classe, `[PSCustomObject]` n'a pas de méthodes ni de validation de type : pour de la logique métier complexe, envisagez une `class` PowerShell (PS 5+).

---

*Suite : [05-conditions-boucles.md](05-conditions-boucles.md) — conditions et boucles.*
