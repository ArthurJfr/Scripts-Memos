# 05 — Conditions et boucles

Prendre des décisions (`if`, `switch`) et répéter des traitements (`foreach`, `ForEach-Object`, `while`, `do/while`). Les opérateurs de comparaison et leur gestion de la casse sont le point central.

## `if` / `elseif` / `else`

**À quoi ça sert** : exécuter un bloc de code seulement si une condition est vraie.

**Comment ça marche** : la condition est évaluée en contexte booléen : `$null`, `''`, `0` et `$false` sont considérés faux, tout le reste vrai. Les blocs sont délimités par `{ }` (obligatoires, même pour une ligne). Parenthèses autour de la condition obligatoires.

Syntaxe : `if (<condition>) { ... } elseif (<condition>) { ... } else { ... }`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `if (...)` | Condition principale | `if ($age -ge 18) { ... }` |
| `elseif (...)` | Condition alternative | `elseif ($age -ge 12) { ... }` |
| `else` | Cas par défaut (sans condition) | `else { ... }` |
| `cond1 -and cond2` | Et logique | `if ($a -and $b)` |
| `cond1 -or cond2` | Ou logique | `if ($a -or $b)` |
| `-not cond` | Négation (ou `!`) | `if (-not (Test-Path $f))` |

### Exemples commentés

```powershell
$fichier = "$env:TEMP\demo_cond.txt"

# if simple : créer seulement si absent
if (-not (Test-Path $fichier)) {
    Set-Content -Path $fichier -Value 'contenu initial'
    'Fichier créé'
} else {
    'Fichier déjà présent'
}

# if / elseif / else complet
$note = 14
if ($note -ge 16)       { 'Très bien' }
elseif ($note -ge 12)   { 'Bien' }
elseif ($note -ge 10)   { 'Passable' }
else                    { 'Insuffisant' }

# Condition composée : taille ET ancienneté
$items = Get-ChildItem $env:TEMP -File -ErrorAction SilentlyContinue
if ($items.Count -gt 0 -and ($items[0].Length -gt 0)) { 'Fichiers non vides présents' }
```

### Pièges

- `if ($x)` est vrai pour `0`, `$null`, `''` → faux ; pour `'0'` (chaîne), `' '` → vrai. Préférez un test explicite (`-eq 0`, `IsNullOrEmpty`).
- Pas de `then` ni de parenthèses sans accolades : `if ($x) 'ok'` est une erreur, il faut `if ($x) { 'ok' }`.

## Opérateurs de comparaison (`-eq`, `-ne`, `-lt`, `-gt`, `-like`, `-match`)

**À quoi ça sert** : comparer des valeurs, tester des motifs — dans `if`, `Where-Object`, `switch`.

**Comment ça marche** : les opérateurs sont **insensibles à la casse par défaut** (`-eq`, `-like`, `-match`, `-in`...). Le préfixe `c` rend l'opérateur sensible à la casse (`-ceq`, `-clike`, `-cmatch`). L'opérande de **gauche** détermine le type de comparaison (`"5" -eq 5` est faux). Sur un **tableau à gauche**, l'opérateur retourne les éléments qui matchent (filtrage), pas un booléen.

Syntaxe : `$a -op $b` — avec `op` ∈ `eq, ne, gt, ge, lt, le, like, notlike, match, notmatch, in, notin, is, isnot, contains`

### Paramètres

| Opérateur | Rôle | Exemple |
|---|---|---|
| `-eq` / `-ne` | Égal / différent | `$status -eq 'Running'` |
| `-gt` / `-ge` / `-lt` / `-le` | Strictement sup. / sup. ou égal / strictement inf. / inf. ou égal | `$taille -gt 1MB` |
| `-like` | Motifs avec jokers `*` et `?` | `$nom -like 'Win*'` |
| `-match` | Expression régulière (remplit `$Matches`) | `$texte -match '^\d+$'` |
| `-clike` / `-ceq` / `-cmatch` | Versions **sensibles à la casse** | `$code -ceq 'ABC'` |
| `-in` / `-notin` | Valeur présente dans une liste | `'a' -in @('a','b')` |
| `-contains` / `-notcontains` | Collection **à gauche** contient la valeur | `$liste -contains 'a'` |
| `-is` / `-isnot` | Test de type | `$x -is [int]` |

### Exemples commentés

```powershell
# -eq ignore la casse par défaut
'debug' -eq 'DEBUG'          # => True
'debug' -ceq 'DEBUG'         # => False (sensible)

# -like : jokers
'journal-2025-01.log' -like '*.log'      # => True
'journal-2025-01.log' -like 'journal*'   # => True

# -match : regex ; $Matches est rempli après un match réussi
'tache-42-effectuee' -match 'tache-(\d+)-'    # => True
$Matches[1]                                    # => 42

# Différence -like (jokers) vs -match (regex)
'1.5' -like '1.5'    # => True  (le point est littéral)
'1x5' -match '1.5'   # => True  (le point est n'importe quel caractère)
'1x5' -like '1.5'    # => False

# Comparaisons numériques
5 -gt 3          # => True
'10' -gt '9'     # => False ! comparaison de CHAÎNES (10 < 9 lexicographique)
[int]'10' -gt [int]'9'   # => True : conversion explicite

# Sur un tableau à gauche : filtre, pas booléen
@('a', 'b', 'c') -eq 'b'        # => b (élément filtré)
(@('a', 'b') -contains 'a')     # => True (booléen)
```

### Pièges

- `-match` avec une chaîne à gauche remplit la variable automatique **`$Matches`** : attention si vous la réutilisez ailleurs.
- `"5" -eq 5` est faux (la chaîne l'emporte) : voyez 09-pieges.md.
- Sur un tableau à gauche, `-eq`/`-match` **filtrent** : `if ($tableau -eq $null)` ne teste pas la nullité, il filtre.

## `switch`

**À quoi ça sert** : tester une valeur contre plusieurs cas — plus lisible qu'une cascade de `if/elseif`.

**Comment ça marche** : évalue chaque clause dans l'ordre ; **toutes** les clauses correspondantes sont exécutées (pas seulement la première) sauf `break`. Les clauses acceptent des valeurs littérales, des jokers (`-Wildcard`) ou des regex (`-Regex`). Sensible à la casse par défaut ? Non : insensible, comme partout.

Syntaxe : `switch (<valeur>) { <motif1> { ... } <motif2> { ... } default { ... } }`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `default` | Cas par défaut si aucun match | `default { 'inconnu' }` |
| `-Wildcard` | Motifs avec jokers dans les clauses | `switch -Wildcard ($f) { '*.log' {...} }` |
| `-Regex` | Clauses en expression régulière | `switch -Regex ($x) { '^\d+$' {...} }` |
| `-CaseSensitive` | Clauses sensibles à la casse | `switch -CaseSensitive ($x) {...}` |
| `break` | Sort du switch après le premier match | `{ 'ok'; break }` |

### Exemples commentés

```powershell
# Switch basique : TOUTES les clauses qui matchent s'exécutent !
$valeur = 2
switch ($valeur) {
    1       { 'un' }
    2       { 'deux' }
    { $_ -gt 1 } { "$_ est supérieur à 1" }   # clause avec bloc de condition
    default { 'autre' }
}
# => affiche "deux" ET "2 est supérieur à 1"

# break pour n'exécuter que le premier match
switch ($valeur) {
    2 { 'deux'; break }
    { $_ -gt 1 } { 'ne sera pas affiché' }
}

# Jokers et regex
switch -Wildcard ('journal-2025.log') {
    '*.log'   { 'fichier de log' }
    '*.txt'   { 'texte' }
    default   { 'autre' }
}

# Itérer sur un tableau : le switch traite chaque élément, $_ est l'élément courant
switch ('pomme', 'carotte', 'banane') {
    'pomme*' { "$_ : fruit" }
    'carotte' { "$_ : légume" }
}
```

### Pièges

- Sans `break`, **plusieurs clauses peuvent s'exécuter** pour une même valeur (contrairement à C/Java). Ajoutez `break` si vous voulez le comportement classique.
- Le `default` s'exécute aussi si une clause précédente a matché sans `break`... non : `default` ne s'exécute que si **aucune** clause n'a matché. Le vrai piège reste la multiplication des blocs sans `break`.

## `foreach` (instruction)

**À quoi ça sert** : itérer sur tous les éléments d'une collection avec une variable nommée.

**Comment ça marche** : `foreach ($item in $collection) { ... }` évalue `$collection` **une fois** puis itère. Sur une collection immense, le pipeline (`ForEach-Object`) est plus économe en mémoire. `foreach` est aussi un **alias** de `ForEach-Object` — contexte syntaxique : en début d'instruction c'est le mot-clé, sinon l'alias.

Syntaxe : `foreach ($item in <collection>) { <bloc> }`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `$item` | Variable de l'élément courant | `foreach ($f in $fichiers)` |
| `<collection>` | Tableau ou résultat de commande | `in (Get-ChildItem .)` |
| `break` / `continue` | Sortir / passer au suivant | Voir plus bas |

### Exemples commentés

```powershell
# Itérer sur un tableau
foreach ($fruit in @('pomme', 'banane', 'cerise')) {
    "J'aime les $fruit"
}

# Itérer sur les résultats d'une commande
foreach ($service in (Get-Service | Where-Object Status -eq 'Stopped' | Select-Object -First 3)) {
    "Arrêté : $($service.Name)"
}

# break et continue
foreach ($i in 1..10) {
    if ($i -eq 3) { continue }   # saute 3
    if ($i -eq 7) { break }      # arrête tout à 7
    "$i "
}
# => 1 2 4 5 6

# Avec un index : for est plus adapté
for ($i = 0; $i -lt 3; $i++) { "Index $i" }
```

### Pièges

- `foreach ($x in $null)` n'itère **pas** (silencieux) ; `$x` reste `$null` — un bug discret si vous attendiez une erreur.
- Si la collection vient d'une commande qui peut retourner **un seul** objet, `.Count`/indexation peuvent échouer sous PS 5.1 : enveloppez avec `@(...)`.

## `ForEach-Object`

**À quoi ça sert** : traiter les objets du **pipeline** un par un, en streaming (alias `%`).

**Comment ça marche** : reçoit chaque objet du pipeline et exécute le bloc avec `$_` comme objet courant. Trois blocs optionnels : `-Begin` (une fois, au début), `-Process` (par objet), `-End` (une fois, à la fin). Ne s'arrête pas dès qu'il a tout : idéal quand la source est un flux (logs, réseau).

Syntaxe : `... | ForEach-Object [-Begin <block>] [-Process <block>] [-End <block>]` ou `... | ForEach-Object { <bloc> }`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Process` | Bloc exécuté pour chaque objet (défaut) | `{ $_.Name }` |
| `-Begin` | Bloc exécuté une fois avant tout | `-Begin { $total = 0 }` |
| `-End` | Bloc exécuté une fois après tout | `-End { "Total: $total" }` |
| `-MemberName` / `-Operation` | Accès direct à un membre/méthode (PS 4+) | `-MemberName ToUpper` |
| `-Parallel` (PS7+) | Exécution parallèle (runsheets) | `-Parallel { ... }` |

### Exemples commentés

```powershell
# Forme courte avec $_
1..5 | ForEach-Object { $_ * 2 }

# Forme complète Begin/Process/End : accumulateur
Get-ChildItem C:\Windows -File -ErrorAction SilentlyContinue |
    ForEach-Object -Begin { $total = 0 } -Process { $total += $_.Length } -End { "Total: $total octets" }

# Accès direct à un membre sans bloc
Get-Service | Select-Object -First 3 | ForEach-Object -MemberName Name

# ⚠️ PS 7 uniquement : parallélisme
1..4 | ForEach-Object -Parallel { "Job $_" } -ThrottleLimit 2
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : `-Parallel` n'existe qu'en PS 7. Sous PS 5.1, utilisez des jobs (`Start-Job`).
- Dans `-Parallel`, `$_` fonctionne mais les variables externes nécessitent `$using:variable`.
- `return`/`break` ne sortent pas du pipeline comme dans `foreach` : les utiliser dans `ForEach-Object` a des sémantiques différentes (souvent inattendues).

## `while` / `do...while` / `do...until`

**À quoi ça sert** : répéter un bloc tant qu'une condition est vraie — quand on ne connaît pas le nombre d'itérations à l'avance.

**Comment ça marche** : `while (cond) { }` teste **avant** chaque itération (0 itérations possibles) ; `do { } while (cond)` teste **après** (au moins 1 itération) ; `do { } until (cond)` boucle jusqu'à ce que la condition devienne vraie.

Syntaxe : `while (<cond>) { <bloc> }` / `do { <bloc> } while (<cond>)` / `do { <bloc> } until (<cond>)`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `<cond>` | Condition testée avant (while) ou après (do) | `while ($essais -lt 3)` |
| `break` | Sort immédiatement de la boucle | `if ($ok) { break }` |
| `continue` | Passer à l'itération suivante | `if ($i -eq 0) { continue }` |

### Exemples commentés

```powershell
# while : peut ne jamais s'exécuter
$compteur = 3
while ($compteur -gt 0) {
    "Compteur : $compteur"
    $compteur--
}

# do/while : s'exécute AU MOINS une fois
$i = 10
do { "Exécuté une fois ($i)"; $i++ } while ($i -lt 10)

# do/until : boucle jusqu'à la condition (inverse de while)
$essais = 0
do {
    $essais++
    "Essai $essais"
} until ($essais -ge 3)

# while(true) + break : boucle d'attente classique
$secondes = 0
while ($true) {
    $secondes++
    if ($secondes -ge 3) { break }
    Start-Sleep -Seconds 1
}
```

### Pièges

- Boucle infinie : vérifiez que la condition évolue (`$compteur--`, `Start-Sleep`, etc.).
- `do/while` exécute toujours **une fois** même si la condition est fausse dès le départ : ne l'utilisez pas si zéro itération doit être possible.

## `break` / `continue`

**À quoi ça sert** : contrôler finement le déroulement des boucles et des switchs.

**Comment ça marche** : `continue` saute au tour de boucle suivant ; `break` sort de la boucle (ou du switch) englobante. Un argument numérique optionnel (`break 2`) traverse plusieurs niveaux de boucles imbriquées — à éviter, peu lisible.

Syntaxe : `break` / `continue` / `break <niveau>`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `continue` | Passe à l'itération suivante | `if ($_.Length -eq 0) { continue }` |
| `break` | Sort de la boucle/switch courant | `if ($trouve) { break }` |
| `break 2` | Sort de 2 niveaux imbriqués | `break 2` |

### Exemples commentés

```powershell
# continue : ignorer les fichiers vides
Get-ChildItem $env:TEMP -File -ErrorAction SilentlyContinue | Select-Object -First 5 |
    ForEach-Object {
        if ($_.Length -eq 0) { continue }
        "$($_.Name) : $($_.Length) octets"
    }

# break : stopper dès qu'on trouve
$trouve = $null
foreach ($s in (Get-Service)) {
    if ($s.Name -eq 'wuauserv') { $trouve = $s; break }
}
$trouve.DisplayName

# break dans un switch : empêche les clauses suivantes (voir switch plus haut)
```

### Pièges

- Dans `ForEach-Object` (pipeline), `break` sort du **script/pipeline entier**, pas seulement de la boucle : utilisez `foreach` si vous voulez un `break` local.
- `break` dans un `try/catch` traverse le `finally` normalement, mais peut surprendre : gardez les sorties explicites hors des gestionnaires d'erreur.

---

*Suite : [06-fonctions-scripts.md](06-fonctions-scripts.md) — fonctions, scripts et gestion d'erreurs.*
