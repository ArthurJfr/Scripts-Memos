# 02 — Fichiers

Créer, copier, déplacer, supprimer, lire et écrire des fichiers. Permissions de base. S'applique aussi (via les fournisseurs PowerShell) au registre et aux variables.

## `New-Item`

**À quoi ça sert** : crée un élément : fichier, dossier, clé de registre, ou même une variable ou une fonction.

**Comment ça marche** : retourne l'objet créé (`FileInfo`, `DirectoryInfo`, ...). Si l'élément existe déjà, une erreur est levée **sauf** pour un fichier avec `-Value` : dans ce cas le contenu est écrasé. Le paramètre `-Force` crée les dossiers parents manquants et écrase les fichiers existants.

Syntaxe : `New-Item [-Path] <string[]> -ItemType <string> [-Name <string>] [-Value <object>] [-Force]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Emplacement où créer l'élément | `New-Item -Path C:\Temp -ItemType Directory` |
| `-ItemType` | Type à créer : `File`, `Directory`, `SymbolicLink`, `Junction`... | `-ItemType File` |
| `-Name` | Nom de l'élément (sinon, dernier segment de `-Path`) | `-Name rapport.txt` |
| `-Value` | Contenu initial (fichier, ou valeur de variable) | `-Value 'texte initial'` |
| `-Force` | Écrase un fichier existant, crée les parents manquants | `-Force` |

### Exemples commentés

```powershell
# Créer un dossier (les parents manquants sont créés avec -Force)
New-Item -Path "$env:TEMP\memo_demo\Logs" -ItemType Directory -Force

# Créer un fichier vide
New-Item -Path "$env:TEMP\memo_demo\vide.txt" -ItemType File -Force

# Créer un fichier avec un contenu initial
New-Item -Path "$env:TEMP\memo_demo\notes.txt" -ItemType File -Value 'ligne 1' -Force

# Créer plusieurs fichiers d'un coup (pipeline)
1..3 | ForEach-Object { New-Item -Path "$env:TEMP\memo_demo\fichier$_.txt" -ItemType File -Force }

# Raccourci du quotidien : redirection vers New-Item pour un dossier
mkdir "$env:TEMP\memo_demo\SousDossier" -Force
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : `New-Item -ItemType SymbolicLink` sous PS 5.1 exige des droits administrateur ; sous PS 7 avec Windows 10+ en mode développeur, cela peut fonctionner sans élévation.
- Sans `-Force`, un fichier existant provoque une erreur *terminante* — pensez à `Test-Path` ou `-Force` selon l'intention.

## `Copy-Item`

**À quoi ça sert** : copie fichiers ou dossiers dans un autre emplacement.

**Comment ça marche** : retourne les objets copiés (sauf si `-Force` écrase sans `-PassThru`... en fait il retourne toujours ; c'est l'échec qui lève une erreur non-terminante par défaut). Pour copier **le contenu** d'un dossier, il faut `-Recurse` ; le dossier destination est créé au besoin.

Syntaxe : `Copy-Item [-Path] <string[]> [[-Destination] <string>] [-Recurse] [-Force] [-Container] [-PassThru]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Élément(s) source(s) (jokers autorisés) | `-Path C:\Logs\*.log` |
| `-Destination` | Emplacement cible | `-Destination D:\Archive` |
| `-Recurse` | Copie le dossier et tout son contenu | `-Recurse` |
| `-Force` | Écrase les fichiers en lecture seule/existants | `-Force` |
| `-Filter` / `-Include` / `-Exclude` | Filtre les sources (avec ou sans `-Recurse`) | `-Filter *.log` |
| `-PassThru` | Retourne les objets copiés | `-PassThru` |
| `-LiteralPath` | Source sans interprétation des jokers | `-LiteralPath 'a[1].txt'` |

### Exemples commentés

```powershell
# Préparer un terrain de jeu propre
Remove-Item "$env:TEMP\memo_demo\Copie" -Recurse -Force -ErrorAction SilentlyContinue
New-Item -Path "$env:TEMP\memo_demo\Copie" -ItemType Directory -Force | Out-Null

# Copier un fichier
Copy-Item "$env:TEMP\memo_demo\notes.txt" "$env:TEMP\memo_demo\Copie\"

# Copier une copie sous un autre nom (renommage à la volée)
Copy-Item "$env:TEMP\memo_demo\notes.txt" "$env:TEMP\memo_demo\Copie\notes-sauvegarde.txt"

# Copier TOUT un dossier et son contenu : -Recurse est indispensable,
# sinon seuls les fichiers du premier niveau sont copiés (pas les sous-dossiers)
Copy-Item "$env:TEMP\memo_demo\Logs" "$env:TEMP\memo_demo\Copie\Logs" -Recurse

# Copier tous les .txt d'un dossier (jokers)
Copy-Item "$env:TEMP\memo_demo\*.txt" "$env:TEMP\memo_demo\Copie\"
```

### Pièges

- `Copy-Item C:\Dossier D:\Dest` **sans** `-Recurse` copie le dossier mais pas son contenu ; **avec** `-Recurse`, copie dossier + contenu.
- ⚠️ **PS 5.1 vs 7** : sous PS 5.1, `-Exclude` combiné à `-Recurse` a un comportement capricieux (filtre appliqué aux chemins, pas aux noms). PS 7 est plus prévisible ; sinon, pipez avec `Where-Object`.
- Aucun affichage par défaut en cas de succès : un silence n'est pas un échec ; utilisez `-Verbose` pour voir ce qui se copie.

## `Move-Item`

**À quoi ça sert** : déplace (et éventuellement renomme) fichiers ou dossiers.

**Comment ça marche** : déplace l'élément (au sein d'un volume : un simple renommage NTFS, quasi instantané ; entre volumes : copie + suppression). Ne retourne rien par défaut. Si la destination existe et est un dossier, l'élément y est placé ; si c'est un fichier, il est écrasé seulement avec `-Force`.

Syntaxe : `Move-Item [-Path] <string[]> [-Destination] <string> [-Force] [-PassThru]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Élément(s) à déplacer | `-Path .\notes.txt` |
| `-Destination` | Cible (dossier ou nouveau chemin complet) | `-Destination D:\Archive\` |
| `-Force` | Écrase un fichier existant en destination | `-Force` |
| `-PassThru` | Retourne l'objet déplacé | `-PassThru` |
| `-LiteralPath` | Sans interprétation des jokers | `-LiteralPath 'a[1].txt'` |

### Exemples commentés

```powershell
# Déplacer un fichier dans un dossier existant
Move-Item "$env:TEMP\memo_demo\notes.txt" "$env:TEMP\memo_demo\Logs\"

# Renommer (déplacer dans le même dossier sous un autre nom)
Move-Item "$env:TEMP\memo_demo\notes.txt" "$env:TEMP\memo_demo\notes-ancien.txt"

# Déplacer tous les .txt d'un coup
Move-Item "$env:TEMP\memo_demo\*.txt" "$env:TEMP\memo_demo\Copie\" -Force

# Déplacer un dossier entier avec son contenu (pas besoin de -Recurse pour Move-Item)
Move-Item "$env:TEMP\memo_demo\Logs" "$env:TEMP\memo_demo\LogsArchive"
```

### Pièges

- Un fichier **verrouillé** (ouvert dans un programme) ne peut pas être déplacé : erreur « being used by another process ».
- Entre deux volumes avec `-Force` : si la copie réussit mais la suppression de la source échoue, vous pouvez vous retrouver avec l'original ET la copie.

## `Remove-Item`

**À quoi ça sert** : supprime fichiers, dossiers, clés de registre, etc. C'est la commande à manier avec précaution.

**Comment ça marche** : pour un dossier non vide, `-Recurse` est requis, sinon PowerShell demande confirmation (ou échoue dans un script non interactif). Retourne rien par défaut. Les jokers sont acceptés — source classique d'accidents.

Syntaxe : `Remove-Item [-Path] <string[]> [-Recurse] [-Force] [-WhatIf] [-Confirm]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Élément(s) à supprimer | `-Path .\notes-ancien.txt` |
| `-Recurse` | Supprime le dossier ET son contenu, sans demander | `-Recurse` |
| `-Force` | Supprime aussi fichiers cachés/lecture seule | `-Force` |
| `-WhatIf` | Simule : affiche ce qui serait supprimé, ne supprime rien | `-WhatIf` |
| `-Confirm` | Demande confirmation pour chaque élément | `-Confirm` |
| `-LiteralPath` | Sans interprétation des jokers | `-LiteralPath 'a[1].txt'` |

### Exemples commentés (sans danger)

```powershell
# Nettoyer le terrain de jeu créé dans ce mémo : tout se passe dans $env:TEMP
Remove-Item "$env:TEMP\memo_demo" -Recurse -Force

# SIMULER une suppression volumineuse avant de la faire réellement (réflexe à prendre !)
Remove-Item "$env:TEMP\memo_demo" -Recurse -Force -WhatIf   # ne supprime RIEN

# Supprimer tous les .tmp d'un dossier (joker ciblé, pas de récursion large)
Remove-Item "$env:TEMP\memo_demo\*.tmp" -Force -ErrorAction SilentlyContinue

# Suppression du contenu d'un dossier sans supprimer le dossier lui-même
Remove-Item "$env:TEMP\memo_demo\Copie\*" -Recurse -Force
```

### Pièges

- ⚠️ **DANGER** : `Remove-Item C:\* -Recurse -Force` est destructeur et sans guichet de secours. Testez toujours avec `-WhatIf`, et préférez des chemins **absolus complets** à `.\` ou variables mal initialisées (`Remove-Item "$dossier\*.log"` avec `$dossier` vide supprime `*.log` **du dossier courant**).
- `-Recurse` supprime sans confirmation : combinez `-Confirm` pour garder la main, ou filtrez d'abord avec `Get-ChildItem` + `Where-Object` pour relire la liste.
- Un fichier verrouillé ne part pas : passez par `-Force` d'abord, sinon identifiez le process qui le tient.

## `Test-Path`

**À quoi ça sert** : vérifie l'existence d'un élément (fichier, dossier, clé de registre...) sans lever d'erreur.

**Comment ça marche** : retourne `$true` si l'élément existe, `$false` sinon — jamais d'exception (sauf syntaxe invalide). `-PathType` distingue fichier et dossier. Accepte les jokers (un joker qui matche au moins un élément retourne `$true`).

Syntaxe : `Test-Path [-Path] <string> [-PathType <Leaf|Container>] [-IsValid]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` | Chemin à tester | `Test-Path C:\Windows\notepad.exe` |
| `-PathType Leaf` | Vrai seulement si c'est un **fichier** | `Test-Path C:\Windows -PathType Leaf` |
| `-PathType Container` | Vrai seulement si c'est un **dossier** | `Test-Path C:\Windows -PathType Container` |
| `-IsValid` | Vérifie la *syntaxe* du chemin, pas son existence | `Test-Path 'a<b.txt' -IsValid` |
| `-LiteralPath` | Sans interprétation des jokers | `Test-Path -LiteralPath 'a[1].txt'` |

### Exemples commentés

```powershell
# Tester l'existence d'un fichier
Test-Path C:\Windows\notepad.exe          # => True

# Tester un dossier précisément (fichier => False)
Test-Path C:\Windows -PathType Container  # => True

# Cas d'usage typique : créer seulement si absent
if (-not (Test-Path "$env:TEMP\memo_demo")) {
    New-Item -Path "$env:TEMP\memo_demo" -ItemType Directory | Out-Null
}

# Nettoyer derrière soi
Remove-Item "$env:TEMP\memo_demo" -Recurse -Force
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : sous PS 5.1, `Test-Path` avec des jokers sur un chemin inexistant peut retourner `$false` de façon surprenante avec des crochets — utilisez `-LiteralPath` pour les noms contenant `[ ]`.
- `Test-Path` ne teste ni les **droits** d'accès ni si le fichier est **verrouillé**.

## `Get-Content`

**À quoi ça sert** : lit le contenu d'un fichier, en entier ou ligne par ligne (l'alias `cat`/`gc` existe).

**Comment ça marche** : retourne un tableau de chaînes (une par ligne) par défaut ; `-Raw` retourne le fichier entier en une seule chaîne. `-TotalCount` et `-Tail` limitent la lecture. En pipeline, les lignes sont émises une par une ( streaming).

Syntaxe : `Get-Content [-Path] <string[]> [-Raw] [-TotalCount <int>] [-Tail <int>] [-Encoding <string>] [-ReadCount <int>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Raw` | Retourne tout le fichier en **une seule chaîne** (rapide) | `Get-Content log.txt -Raw` |
| `-TotalCount` | Lit les N premières lignes | `-TotalCount 5` |
| `-Tail` | Lit les N dernières lignes (idéal pour les logs) | `-Tail 20` |
| `-Wait` | Surveille le fichier (comme `tail -f`) | `-Wait` |
| `-Encoding` | Encodage de lecture explicite | `-Encoding UTF8` |
| `-LiteralPath` | Sans interprétation des jokers | `-LiteralPath 'a[1].txt'` |

### Exemples commentés

```powershell
# Préparer un fichier d'exemple
'ligne A', 'ligne B', 'ligne C' | Set-Content "$env:TEMP\memo_demo\exemple.txt"

# Lire les 3 premières lignes
Get-Content "$env:TEMP\memo_demo\exemple.txt" -TotalCount 3

# Lire la dernière ligne (pattern très courant pour les logs)
Get-Content "$env:TEMP\memo_demo\exemple.txt" -Tail 1

# Lire tout en une chaîne (pour -replace, RegEx multi-lignes...)
$brut = Get-Content "$env:TEMP\memo_demo\exemple.txt" -Raw
$brut.Length      # inclut les sauts de ligne

# Suivre un fichier de log en direct (arrêter avec Ctrl+C)
# Get-Content C:\Logs\app.log -Tail 10 -Wait

# Lire toutes les lignes, filtrer celles qui contiennent "B"
Get-Content "$env:TEMP\memo_demo\exemple.txt" | Where-Object { $_ -like '*B*' }
```

### Pièges

- Sans `-Raw`, `Get-Content` retourne **un tableau** : `$contenu.Count` donne le nombre de lignes ; avec `-Raw`, `.Count` n'a pas de sens et `$contenu[0]` est le premier **caractère**.
- ⚠️ **PS 5.1 vs 7** : encodage par défaut différent — PS 5.1 lit en ANSI (page de code système) par défaut, PS 7 en UTF-8. Un fichier UTF-8 avec caractères accentués lu sous PS 5.1 peut donner des caractères bizarres : spécifiez `-Encoding UTF8`.
- `-Wait` garde la session occupée : l'utiliser uniquement de façon interactive.

## `Set-Content`

**À quoi ça sert** : écrit du contenu (chaînes ou objets convertis en texte) dans un fichier, **en remplaçant** tout contenu existant.

**Comment ça marche** : accepte une ou plusieurs chaînes (une ligne par chaîne) ; les objets sont convertis via `ToString()`. Crée le fichier s'il n'existe pas. Retourne rien. Pour **ajouter** sans écraser : `Add-Content`.

Syntaxe : `Set-Content [-Path] <string[]> [-Value] <object[]> [-Encoding <string>] [-PassThru]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Value` | Contenu à écrire (une chaîne = une ligne) | `-Value 'ligne 1','ligne 2'` |
| `-Encoding` | Encodage du fichier créé | `-Encoding UTF8` |
| `-NoNewline` | N'ajoute pas de saut de ligne final | `-NoNewline` |
| `-PassThru` | Retourne le fichier écrit | `-PassThru` |
| `-Force` | Écrase un fichier en lecture seule | `-Force` |

### Exemples commentés

```powershell
# Écrire 3 lignes dans un fichier (remplace tout contenu existant)
Set-Content -Path "$env:TEMP\memo_demo\sortie.txt" -Value 'ligne 1', 'ligne 2', 'ligne 3'

# Vérifier
Get-Content "$env:TEMP\memo_demo\sortie.txt"

# Écrire le résultat d'une commande dans un fichier
Get-ChildItem C:\Windows -File | Select-Object -First 3 Name |
    Set-Content "$env:TEMP\memo_demo\sortie.txt"

# Ajouter une ligne à la fin (Add-Content, variante d'append)
Add-Content -Path "$env:TEMP\memo_demo\sortie.txt" -Value 'ligne ajoutée'
Get-Content "$env:TEMP\memo_demo\sortie.txt" -Tail 2
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : encodage par défaut **UTF-16LE** (Unicode) sous PS 5.1, **UTF-8 sans BOM** sous PS 7. Un script ou un outil lisant le fichier peut être perturbé : fixez toujours `-Encoding` explicitement (voir 09-pieges.md).
- Les objets sont convertis par `ToString()` : pour un objet complexe, exportez en CSV/JSON (voir 03-objets-texte.md) plutôt qu'en texte brut.

## `Out-File`

**À quoi ça sert** : envoie la sortie d'une commande vers un fichier, en conservant la mise en forme console.

**Comment ça marche** : reçoit les objets du pipeline, applique la mise en forme par défaut (celle de la console) puis écrit le texte dans le fichier. Contrairement à `Set-Content`, il préserve l'apparence (tableaux alignés) mais le fichier contient du texte **présenté pour un humain**, pas pour un programme. Largeur limitée à la largeur console sauf `-Width`.

Syntaxe : `Out-File [-FilePath] <string> [-Encoding <string>] [-Append] [-Width <int>] [-NoNewline]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-FilePath` | Fichier de destination | `-FilePath log.txt` |
| `-Append` | Ajoute à la fin au lieu d'écraser | `-Append` |
| `-Encoding` | Encodage du fichier | `-Encoding utf8` |
| `-Width` | Largeur des lignes (au-delà de la console) | `-Width 200` |
| `-NoClobber` | Refuse d'écraser un fichier existant | `-NoClobber` |

### Exemples commentés

```powershell
# Écrire la sortie telle qu'elle apparaîtrait à l'écran (colonnes alignées)
Get-Process | Select-Object -First 5 Name, Id | Out-File "$env:TEMP\memo_demo\processus.txt"

# Lire avec la mise en forme préservée
Get-Content "$env:TEMP\memo_demo\processus.txt"

# Journaliser en ajoutant à la fin (timestamp + info)
"$(Get-Date -Format s) - script terminé" | Out-File "$env:TEMP\memo_demo\journal.log" -Append

# Éviter la troncature des colonnes larges (largeur console par défaut ~120)
Get-ChildItem C:\Windows | Out-File "$env:TEMP\memo_demo\large.txt" -Width 300
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : encodage par défaut UTF-16LE sous PS 5.1, UTF-8 sans BOM sous PS 7 — même sujet que `Set-Content`.
- `Out-File` fige la **mise en forme console** : pour un fichier destiné à être **retraité**, utilisez `Export-Csv` ou `ConvertTo-Json`, pas `Out-File`.
- `>` en PowerShell est un alias d'`Out-File` (donc UTF-16 sous PS 5.1), PAS une redirection bash.

## `-WhatIf` / `-Confirm`

**À quoi ça sert** : `-WhatIf` simule une commande destructrice sans rien exécuter ; `-Confirm` demande une confirmation avant chaque action.

**Comment ça marche** : ce sont des *paramètres communs* disponibles sur toute commande qui modifie l'état (les commandes déclarant `SupportsShouldProcess`). `-WhatIf` force `SupportsShouldProcess` en mode simulation : la commande affiche `What if: ...` au lieu d'agir. `-Confirm` interroge l'utilisateur (Y/A/N/L). Le niveau de confirmation par défaut se règle avec `$ConfirmPreference` (High par défaut) et l'attribut `[CmdletBinding(ConfirmImpact='High')]` côté fonction.

Syntaxe : `Commande-Destructrice [-WhatIf] [-Confirm]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-WhatIf` | Simulation : n'exécute pas, montre l'action | `Remove-Item x -WhatIf` |
| `-Confirm` | Demande confirmation avant d'exécuter | `Remove-Item x -Confirm` |
| `-Confirm:$false` | Supprime une confirmation qui serait déclenchée | `Remove-Item x -Confirm:$false` |

### Exemples commentés

```powershell
# Préparer un fichier à supprimer
Set-Content "$env:TEMP\memo_demo\cible.txt" -Value 'essai'

# SIMULER d'abord : rien n'est supprimé, on voit l'action prévue
Remove-Item "$env:TEMP\memo_demo\cible.txt" -WhatIf

# Exécuter avec confirmation interactive (répondre Y pour oui)
Remove-Item "$env:TEMP\memo_demo\cible.txt" -Confirm

# Dans une fonction custom, -WhatIf marche grâce à SupportsShouldProcess
function Test-Demo {
    [CmdletBinding(SupportsShouldProcess)]
    param([string]$Nom)
    if ($PSCmdlet.ShouldProcess($Nom, 'Traitement')) {
        "Traitement effectif de $Nom"
    }
}
Test-Demo -Nom 'fichier.txt' -WhatIf    # => What if: Performing the operation "Traitement" on target "fichier.txt"
Test-Demo -Nom 'fichier.txt'            # => Traitement effectif de fichier.txt
```

### Pièges

- `-WhatIf` sur une commande **exécutée dans un pipeline** ne s'applique qu'à la commande où il est écrit, pas aux suivantes.
- Une fonction sans `[CmdletBinding(SupportsShouldProcess)]` ignore silencieusement `-WhatIf` : le paramètre est accepté mais rien ne se passe. Pire : dans certains cas, il génère une erreur de paramètre introuvable.

## Permissions basiques

**À quoi ça sert** : consulter et modifier les ACL NTFS (qui peut faire quoi sur un fichier/dossier).

**Comment ça marche** : `Get-Acl` retourne l'objet de sécurité d'un élément ; sa propriété `Access` liste les règles (identité + droits + héritage). `Set-Acl` applique un objet ACL modifié. Le modèle est en deux temps : récupérer, modifier, réécrire. Nécessite des droits suffisants (souvent admin pour modifier).

Syntaxe : `Get-Acl [-Path] <string>` / `Set-Acl [-Path] <string> -AclObject <object>`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Path` (Get-Acl) | Élément à inspecter | `Get-Acl C:\Windows` |
| `-AclObject` (Set-Acl) | Objet ACL à appliquer | `Set-Acl -Path x -AclObject $acl` |
| `.Access` (propriété) | Liste des règles d'accès | `(Get-Acl .).Access` |
| `.Owner` (propriété) | Propriétaire de l'élément | `(Get-Acl .).Owner` |

### Exemples commentés

```powershell
# Afficher la ACL d'un dossier sous forme lisible
(Get-Acl C:\Windows).Access |
    Select-Object IdentityReference, FileSystemRights, AccessControlType |
    Format-Table -AutoSize

# Qui est le propriétaire ?
(Get-Acl C:\Windows).Owner

# Lire une ACL, puis la réécrire telle quelle (pattern de base pour la modifier)
$acl = Get-Acl "$env:TEMP\memo_demo"
$acl | Set-Acl "$env:TEMP\memo_demo"   # réécriture à l'identique, sans effet visible
```

### Pièges

- Modifier une ACL sans les droits nécessaires échoue avec « Access denied » : lancez une console élevée.
- `Set-Acl` réécrit **toute** l'ACL : partez toujours de `Get-Acl` du même élément, jamais d'un objet ACL d'un autre fichier.
- Pour un scénario réel (héritage, `FileSystemAccessRule`, propagation), voir les classes .NET `System.Security.AccessControl` — hors périmètre de ce mémo.

---

*Suite : [03-objets-texte.md](03-objets-texte.md) — le pipeline d'objets.*
