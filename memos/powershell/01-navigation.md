# 01 — Navigation

Navigation dans l'arborescence et exploration des emplacements.

## `Get-Location`

**À quoi ça sert** : affiche le répertoire de travail courant (l'équivalent de `pwd`).

**Comment ça marche** : retourne un objet `PathInfo` dont la propriété `Path` contient le chemin complet. L'alias `pwd` existe dans les deux versions. Dans un contexte d'emplacement PowerShell (PSDrive comme `HKLM:\`), il retourne l'emplacement de ce lecteur, pas forcément un chemin du système de fichiers.

Syntaxe : `Get-Location [-PSProvider <string>] [-PSDrive <string[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| *(aucun courant)* | La plupart du temps appelé sans argument | `Get-Location` |
| `-PSDrive` | Interroge l'emplacement d'un PSDrive précis | `Get-Location -PSDrive HKLM` |
| `-Stack` | Affiche la pile d'emplacements (voir `Push-Location`) | `Get-Location -Stack` |

### Exemples commentés

```powershell
# Afficher le répertoire courant (objet PathInfo)
Get-Location

# Récupérer juste le chemin en chaîne de caractères (pour le concaténer, le tester...)
(Get-Location).Path

# Le stocker dans une variable pour y revenir plus tard
$depart = (Get-Location).Path
```

### Pièges

- Dans une chaîne entre **apostrophes** (simple quotes), `$PWD` ne serait pas interpolé : utilisez `"$PWD"` (doubles quotes) ou `(Get-Location).Path`.

## `Set-Location`

**À quoi ça sert** : change le répertoire de travail courant (l'équivalent de `cd`).

**Comment ça marche** : modifie l'emplacement du processus PowerShell ; si le chemin n'existe pas, une erreur non-terminante est levée et l'emplacement reste inchangé. L'alias `cd` (et `sl`) existe dans les deux versions. Fonctionne aussi sur les PSDrives (`Set-Location HKLM:\SOFTWARE`).

Syntaxe : `Set-Location [-Path] <string> [-PassThru]` ou `Set-Location -LiteralPath <string>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Chemin de destination (autorise les jokers) | `Set-Location C:\Windows` |
| `-LiteralPath` | Chemin interprété tel quel (jokers non développés) | `Set-Location -LiteralPath 'C:\tmp[1]'` |
| `-PassThru` | Retourne le nouvel emplacement (sinon ne retourne rien) | `Set-Location C:\ -PassThru` |
| `-` | (via `-Path`) Retourne à l'emplacement précédent | `Set-Location -` |
| `..` | (via `-Path`) Remonte d'un niveau | `Set-Location ..` |
| `~` | (via `-Path`) Va au répertoire personnel | `Set-Location ~` |

### Exemples commentés

```powershell
# Aller dans un dossier
Set-Location C:\Windows

# Remonter d'un niveau, puis revenir en arrière
Set-Location ..
Set-Location -

# Aller dans le dossier TEMP de l'utilisateur (chemin avec variables, OK en doubles quotes)
Set-Location "$env:TEMP"

# Échoue sans casser le script : erreur non-terminante, on reste où on est
Set-Location C:\CeDossierNexistePas -ErrorAction SilentlyContinue
Get-Location
```

### Pièges

- `Set-Location` ne change que l'emplacement de **votre session** : un script externe lancé ensuite démarre bien dans ce dossier, mais changer de répertoire dans une fonction ne se propage pas en dehors de la portée sans `-Scope Global`.
- Un chemin contenant des crochets `[ ]` nécessite `-LiteralPath`, sinon ils sont interprétés comme des jokers.

## `Get-ChildItem`

**À quoi ça sert** : liste les éléments (fichiers, dossiers, etc.) d'un emplacement, avec filtrage récursif possible (l'équivalent de `dir`/`ls`).

**Comment ça marche** : retourne un objet par élément (`FileInfo` pour les fichiers, `DirectoryInfo` pour les dossiers), directement filtrable avec `Where-Object` ou triable avec `Sort-Object`. Les jokers `*` et `?` sont acceptés dans `-Path` ; `-LiteralPath` les désactive.

Syntaxe : `Get-ChildItem [[-Path] <string[]>] [[-Filter] <string>] [-Recurse] [-Force] [-Depth <int>] [-File] [-Directory] [-Hidden]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Emplacement(s) à lister | `Get-ChildItem C:\Windows` |
| `-Filter` | Filtre rapide côté fournisseur (le plus performant) | `Get-ChildItem C:\Logs -Filter *.log` |
| `-Recurse` | Descend dans les sous-dossiers | `Get-ChildItem . -Recurse` |
| `-Depth` | Limite la récursion à N niveaux (avec `-Recurse`) | `Get-ChildItem . -Recurse -Depth 1` |
| `-File` / `-Directory` | Ne retourner que les fichiers / que les dossiers | `Get-ChildItem . -Directory` |
| `-Force` | Inclut les éléments cachés et système | `Get-ChildItem . -Force` |
| `-Hidden` | Ne retourner que les éléments cachés | `Get-ChildItem . -Hidden` |
| `-Exclude` | Exclut des motifs (moins fiable que `-Filter`) | `Get-ChildItem . -Exclude *.tmp` |

### Exemples commentés

```powershell
# Lister le contenu du dossier courant
Get-ChildItem

# Lister uniquement les fichiers .log de C:\Logs (récursif), triés par taille décroissante
Get-ChildItem C:\Logs -Filter *.log -Recurse | Sort-Object Length -Descending

# Compter les sous-dossiers du dossier courant
(Get-ChildItem . -Directory).Count

# Afficher les 5 plus gros fichiers de l'arborescence TEMP (2 niveaux max)
Get-ChildItem $env:TEMP -Recurse -File -Depth 2 -ErrorAction SilentlyContinue |
    Sort-Object Length -Descending |
    Select-Object -First 5 Name, Length

# Filtrer les fichiers modifiés dans les 7 derniers jours (objets, pas du texte !)
Get-ChildItem . -File | Where-Object { $_.LastWriteTime -gt (Get-Date).AddDays(-7) }
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : `-Depth` existe depuis PS 5.0, mais PS 7 est nettement plus rapide en récursif. Sous PS 7, `-FollowSymlink` évite de traverser les liens symboliques.
- `Get-ChildItem` sur un dossier sans droits lève des erreurs non-terminantes : ajoutez `-ErrorAction SilentlyContinue` (et soyez conscient que certains résultats manquent alors).
- Sans `-Force`, les fichiers cachés sont **silencieusement absents** : un test d'existence basé sur le listing peut donner un faux négatif.

## `Get-Item`

**À quoi ça sert** : récupère l'objet correspondant à un élément précis (fichier, dossier, clé de registre, variable...), sans lister son contenu.

**Comment ça marche** : retourne l'objet `FileInfo`/`DirectoryInfo` (ou autre selon le fournisseur) de l'élément, avec toutes ses propriétés (`Length`, `LastWriteTime`...). Si l'élément n'existe pas, une erreur non-terminante est levée. Accepte les jokers dans `-Path`.

Syntaxe : `Get-Item [-Path] <string[]> [-Force]` ou `Get-Item -LiteralPath <string[]>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Chemin(s) de l'élément (jokers autorisés) | `Get-Item C:\Windows\notepad.exe` |
| `-LiteralPath` | Chemin tel quel, sans interprétation des jokers | `Get-Item -LiteralPath 'C:\tmp[1]'` |
| `-Force` | Accède aussi aux éléments cachés/système | `Get-Item .git -Force` |
| `-ErrorAction` | Contrôle le comportement si l'élément manque | `Get-Item foo -ErrorAction SilentlyContinue` |

### Exemples commentés

```powershell
# Afficher les propriétés d'un fichier (taille, dates...)
Get-Item C:\Windows\notepad.exe

# Récupérer uniquement la taille en octets
(Get-Item C:\Windows\notepad.exe).Length

# Date de dernière modification, formatée
(Get-Item C:\Windows\notepad.exe).LastWriteTime.ToString('yyyy-MM-dd HH:mm')

# Lire une valeur du registre via le fournisseur Registry (PSDrive)
(Get-Item 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').GetValue('ProductName')

# Différence avec Get-ChildItem : sur un dossier, Get-Item retourne LE dossier,
# Get-ChildItem retourne son CONTENU
Get-Item C:\Windows | Select-Object Name
```

### Pièges

- Sur une **clé de registre**, `Get-Item` donne la clé ; les valeurs se lisent via `.GetValue('Nom')` ou `Get-ItemProperty`.
- Pour tester une existence, préférez `Test-Path` (voir 02-fichiers.md) : pas d'erreur à gérer.

## `Resolve-Path`

**À quoi ça sert** : transforme un chemin (relatif, avec jokers, avec `..`) en chemin absolu et canonique.

**Comment ça marche** : retourne un objet `PathInfo` dont la propriété `Path` est le chemin résolu. Si le chemin n'existe pas, une erreur est levée — sauf avec l'astuce `-ErrorAction SilentlyContinue` qui ne sert alors à rien : pour un chemin *qui n'existe pas encore*, utilisez la variante `-Relative` ou combinez avec `Join-Path`. Pour obtenir une simple chaîne, utilisez `.Path`.

Syntaxe : `Resolve-Path [-Path] <string> [-Relative] [-Credential <pscredential>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Chemin à résoudre (jokers autorisés) | `Resolve-Path .\*.log` |
| `-Relative` | Retourne le chemin relatif au répertoire courant | `Resolve-Path ..\scripts -Relative` |
| `-LiteralPath` | Pas d'interprétation des jokers | `Resolve-Path -LiteralPath 'a[1].txt'` |

### Exemples commentés

```powershell
# Obtenir le chemin absolu d'un chemin relatif
Resolve-Path ..\memos

# Obtenir une chaîne "propre" (pas un objet PathInfo)
(Resolve-Path ..\memos).Path

# Chemin relatif d'un fichier par rapport au dossier courant
Resolve-Path ..\README.md -Relative

# Résoudre plusieurs correspondances d'un joker
Resolve-Path $env:TEMP\*
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : dans PS 5.1, résoudre un chemin inexistant lève une erreur ; PS 7.4+ ajoute... toujours une erreur. Pour « convertir » un chemin inexistant en absolu, utilisez la classe .NET :
  `[System.IO.Path]::GetFullPath('mon\fichier.txt')` (attention, se base sur le répertoire courant du processus).
- Le résultat est un **objet `PathInfo`** : pour l'afficher tel quel c'est équivalent à une chaîne, mais pour le comparer ou l'écrire dans un fichier, passez par `.Path`.

## `Push-Location` / `Pop-Location`

**À quoi ça sert** : `Push-Location` empile le répertoire courant puis change de répertoire ; `Pop-Location` dépile et y revient. C'est un `cd` réversible.

**Comment ça marche** : `Push-Location C:\Logs` mémorise l'emplacement courant sur une pile par exécution hôte, puis change de répertoire comme `Set-Location`. `Pop-Location` dépile le dernier emplacement mémorisé. `Get-Location -Stack` liste la pile. Les alias `pushd` et `popd` existent.

Syntaxe : `Push-Location [[-Path] <string>] [-StackName <string>]` / `Pop-Location [-StackName <string>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Destination après mise en pile (sinon, empile sans bouger) | `Push-Location C:\Logs` |
| `-StackName` | Utilise une pile nommée plutôt que la pile par défaut | `Push-Location C:\ -StackName travail` |
| `-PassThru` | Retourne l'emplacement (Push et Pop) | `Pop-Location -PassThru` |

### Exemples commentés

```powershell
# Sauvegarder l'emplacement, aller ailleurs, puis revenir
Push-Location $env:TEMP          # empile l'endroit actuel et va dans TEMP
New-Item -ItemType File -Name test_push.txt -Force | Out-Null
Pop-Location                     # retourne exactement d'où l'on vient

# Vérifier qu'on est bien revenu
Get-Location

# Empiler plusieurs niveaux
Push-Location C:\Windows
Push-Location System32
Pop-Location                     # => C:\Windows
Pop-Location                     # => emplacement initial

# Utiliser une pile nommée pour ne pas mélanger avec la pile par défaut
Push-Location C:\Windows -StackName essai
Pop-Location -StackName essai
```

### Pièges

- Chaque `Push-Location` doit avoir son `Pop-Location` : si le script plante entre les deux, vous restez « perdu » (sans conséquence pour d'autres sessions, mais perturbant dans la console courante).
- Dans un script, préférez souvent le pattern `$depart = (Get-Location).Path ; ... ; Set-Location $depart` : plus explicite, et ne dépend pas de l'état de la pile.

---

*Suite : [02-fichiers.md](02-fichiers.md) — manipulation des fichiers.*
