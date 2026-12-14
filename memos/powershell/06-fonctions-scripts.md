# 06 — Fonctions, scripts et gestion d'erreurs

Écrire des fonctions propres avec `param()` et `[CmdletBinding()]`, choisir entre `Write-Host` / `Write-Output` / `Write-Verbose`, gérer les erreurs avec `try/catch`, définir des codes de sortie, et comprendre `ExecutionPolicy`.

## `function` et `param()`

**À quoi ça sert** : définir une fonction réutilisable avec des paramètres déclarés et validés.

**Comment ça marche** : `function Nom { param(...) ... }` déclare une fonction. Le bloc `param()` doit être la **première instruction** du corps (juste après les attributs). Les paramètres sont positionnels dans l'ordre déclaré. Le retour se fait par **sortie de flux** (`Write-Output`, ou toute expression seule) — pas de mot-clé `return` obligatoire (qui, lui, **sort** de la fonction).

Syntaxe : `function Nom-Fonction { param([type]$Param1, [switch]$Option) <corps> }`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `param(...)` | Bloc de déclaration des paramètres | `param($Nom, $Age)` |
| `[type]$p` | Paramètre typé (validation de type) | `param([int]$Age)` |
| `[string]$p = 'x'` | Valeur par défaut | `param($Rep = "$env:TEMP")` |
| `[switch]$o` | Paramètre booléen de type option | `param([switch]$Force)` |
| `Mandatory` | Rend le paramètre obligatoire | Voir `[Parameter(Mandatory)]` |
| `ValidateSet(...)` | Limite aux valeurs listées | `[ValidateSet('A','B')]$Choix` |

### Exemples commentés

```powershell
# Fonction simple avec paramètre positionnel
function Get-Taille {
    param([string]$Chemin)
    if (Test-Path $Chemin) {
        (Get-Item $Chemin).Length
    } else {
        $null   # pas de sortie si absent
    }
}
Get-Taille -Chemin C:\Windows\notepad.exe
Get-Taille C:\Windows\notepad.exe      # positionnel aussi

# Paramètres typés + défaut + switch
function New-Rapport {
    param(
        [string]$Nom = 'rapport',
        [int]$Lignes = 3,
        [switch]$Afficher
    )
    $contenu = 1..$Lignes | ForEach-Object { "Ligne $_" }
    Set-Content -Path "$env:TEMP\$Nom.txt" -Value $contenu
    if ($Afficher) { Get-Content "$env:TEMP\$Nom.txt" }
}
New-Rapport -Nom test -Lignes 2 -Afficher

# Validation : Mandatory, ValidateSet, ValidateRange
function Set-Niveau {
    param(
        [Parameter(Mandatory)]
        [ValidateSet('bas', 'moyen', 'haut')]
        [string]$Niveau,
        [ValidateRange(1, 10)]
        [int]$Priorite = 5
    )
    "Niveau=$Niveau Priorite=$Priorite"
}
Set-Niveau -Niveau haut -Priorite 9
# Set-Niveau -Niveau extreme   # => ERREUR bloquée par ValidateSet
```

### Pièges

- `param()` doit être la première instruction : une ligne avant lui (même un commentaire simple est OK, mais pas de code) provoque une erreur.
- `return $x` **retourne** et **sort** ; une simple `$x` en dernière ligne retourne aussi `$x` sans sortir. Ne mélangez pas sans raison.
- ⚠️ **PS 5.1 vs 7** : `[Parameter(Mandatory)]` suffit en PS 7 ; sous PS 5.1, écrire `[Parameter(Mandatory)]` marche aussi (valeur par défaut `$true` depuis PS 3), mais l'ancienne forme `[Parameter(Mandatory=$true)]` reste la plus sûre à lire.

## `[CmdletBinding()]`

**À quoi ça sert** : transformer une fonction en **fonction avancée** : elle hérite des paramètres communs (`-Verbose`, `-ErrorAction`, `-WhatIf`...) comme une vraie cmdlet.

**Comment ça marche** : l'attribut, placé juste avant `param()`, active le binding avancé. Conséquences : les paramètres non déclarés génèrent une erreur (au lieu d'être absorbés), `$PSCmdlet` devient disponible, et les paramètres communs apparaissent. `SupportsShouldProcess` ajoute `-WhatIf`/`-Confirm` fonctionnels.

Syntaxe : `function Nom { [CmdletBinding()] param(...) }`

### Paramètres

| Paramètre d'attribut | Rôle | Exemple |
|---|---|---|
| `SupportsShouldProcess` | Active `-WhatIf`/`-Confirm` | `[CmdletBinding(SupportsShouldProcess)]` |
| `ConfirmImpact` | Niveau de confirmation (Low/Medium/High) | `ConfirmImpact='High'` |
| `DefaultParameterSetName` | Jeu de paramètres par défaut | `DefaultParameterSetName='Chemin'` |
| `PositionalBinding` | Paramètres positionnels ou non | `PositionalBinding=$false` |

### Exemples commentés

```powershell
function Invoke-Nettoyage {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [string]$Dossier = "$env:TEMP\memo_demo"
    )
    if (-not (Test-Path $Dossier)) {
        Write-Warning "Dossier introuvable : $Dossier"
        return
    }
    if ($PSCmdlet.ShouldProcess($Dossier, 'Suppression récursive')) {
        Remove-Item $Dossier -Recurse -Force
        Write-Verbose "Supprimé : $Dossier" -Verbose
    }
}

# -WhatIf fonctionne automatiquement grâce à SupportsShouldProcess
Invoke-Nettoyage -WhatIf

# Les paramètres communs sont hérités : -Verbose, -ErrorAction, -Debug...
Invoke-Nettoyage -Verbose -ErrorAction Continue
```

### Pièges

- Une fonction avancée **n'accepte plus** les arguments non déclarés : `Ma-Fonc extra` échoue, alors qu'une fonction simple les accumulerait dans `$args`.
- `$PSCmdlet.ShouldProcess()` est la seule façon d'implémenter `-WhatIf` correctement ; le paramètre seul n'agit pas.

## `Write-Host` vs `Write-Output` vs `Write-Verbose` (et autres `Write-*`)

**À quoi ça sert** : écrire dans le bon flux — et donc ne pas polluer le pipeline ni les captures de sortie.

**Comment ça marche** : `Write-Output` envoie l'objet sur le flux de sortie **standard** (le pipeline) : c'est le « retour » de la fonction. `Write-Host` écrit sur le flux d'information (console) : **non capturé** par `$x = Ma-Fonc` (depuis PS 5, il est redirigeable avec `6>`), à réserver aux messages destinés à l'humain. `Write-Verbose` écrit sur le flux verbose, visible seulement avec `-Verbose` ou `$VerbosePreference='Continue'`. `Write-Warning` (flux warning, visible par défaut), `Write-Error` (flux erreur), `Write-Debug` (flux debug, visible avec `-Debug`).

Syntaxe : `Write-Output <objet>` / `Write-Host <texte>` / `Write-Verbose <texte>`

### Paramètres

| Cmdlet | Flux | Visible par défaut ? | Usage |
|---|---|---|---|
| `Write-Output` | Pipeline (1) | Oui | Retour de données |
| `Write-Host` | Information (6) | Oui | Message console pour l'humain |
| `Write-Verbose` | Verbose (4) | Non (avec `-Verbose`) | Diagnostic optionnel |
| `Write-Warning` | Warning (3) | Oui | Avertissement non bloquant |
| `Write-Error` | Erreur (2) | Oui | Erreur non-terminante |
| `Write-Debug` | Debug (5) | Non (avec `-Debug`) | Diagnostic détaillé |

### Exemples commentés

```powershell
function Test-Flux {
    Write-Verbose 'Début du traitement'
    Write-Host  'Message console (lhumain)'
    Write-Output 'donnée-pipeline'
    Write-Warning 'un avertissement'
    Write-Verbose 'Fin du traitement'
}

# Sans -Verbose : on ne voit que Host, Output et Warning
Test-Flux

# Avec -Verbose : le flux verbose apparaît
Test-Flux -Verbose

# SEULE la sortie pipeline est capturée dans la variable
$resultat = Test-Flux -Verbose
"Contenu capturé : $resultat"     # => donnée-pipeline uniquement
```

### Pièges

- `Write-Host` dans une fonction = la donnée n'arrive jamais au pipeline : bannissez-le des fonctions qui retournent des données (sauf messages UI explicites).
- Chaque expression non affectée dans une fonction part sur le pipeline : une boucle qui « affiche » un `$x` retourne une **collection** — contrôlez vos sorties avec `| Out-Null` si non désirées.

## `$ErrorActionPreference` et `-ErrorAction`

**À quoi ça sert** : décider comment réagir à une erreur **non-terminante** : continuer, cacher, ou transformer en exception interceptable.

**Comment ça marche** : les erreurs PowerShell sont de deux types : **terminating** (arrêtent le bloc, attrapables par `try/catch`) et **non-terminating** (écrites dans `$Error`, le script continue). `-ErrorAction` (paramètre commun par cmdlet) et `$ErrorActionPreference` (global) prennent : `Continue` (défaut : affiche et continue), `SilentlyContinue` (cache), `Stop` (transforme en terminating), `Ignore` (comme SilentlyContinue mais sans stocker dans `$Error`), `Inquire` (demande). `$ErrorActionPreference = 'Stop'` en tête de script rend **toutes** les erreurs attrapables.

Syntaxe : `Commande -ErrorAction <Continue|Stop|SilentlyContinue|Ignore|Inquire>` / `$ErrorActionPreference = 'Stop'`

### Paramètres

| Valeur | Rôle | Effet |
|---|---|---|
| `Continue` | Affiche l'erreur et continue (défaut) | Erreur dans `$Error` |
| `Stop` | Transforme en exception terminante | Attrapable par `try/catch` |
| `SilentlyContinue` | Ignore, mais stocke dans `$Error` | Sortie propre, trace disponible |
| `Ignore` | Ignore totalement | Pas de trace, pas d'affichage |
| `Inquire` | Demande à l'utilisateur | Interactif |

### Exemples commentés

```powershell
# Par défaut : erreur non-terminante affichée, script continue
Get-Item 'C:\nexiste_pas.txt'
'On continue quand même'      # s'affiche

# SilentlyContinue : erreur cachée, script continue
Get-Item 'C:\nexiste_pas.txt' -ErrorAction SilentlyContinue

# Stop : l'erreur devient une exception attrapable
try {
    Get-Item 'C:\nexiste_pas.txt' -ErrorAction Stop
    'Jamais atteint'
} catch {
    "Attrapé : $($_.Exception.Message)"
}

# Global : tout le script échoue fort sur la moindre erreur
$ErrorActionPreference = 'Stop'
try { Get-Item 'C:\nexiste_pas.txt' } catch { 'Intercepté (préférence globale)' }
$ErrorActionPreference = 'Continue'   # restaurer

# Ignorer purement une erreur attendue
Remove-Item "$env:TEMP\inexistant.txt" -ErrorAction Ignore
```

### Pièges

- `-ErrorAction SilentlyContinue` peut cacher un vrai problème (droits, réseau) : l'utiliser **sciemment**, jamais par défaut.
- `$ErrorActionPreference = 'Stop'` dans un script est une bonne pratique, mais rend fragile chaque appel externe : combinez avec `try/catch` ciblés.
- `Ignore` vs `SilentlyContinue` : seul `Ignore` n'alimente pas `$Error` (utile pour de gros volumes).

## `try` / `catch` / `finally`

**À quoi ça sert** : intercepter les erreurs terminantes pour les logger, les traduire ou les ignorer proprement.

**Comment ça marche** : `try { }` exécute le code ; une exception terminante saute au `catch { }` (la variable `$_` contient l'`ErrorRecord`) ; `finally { }` s'exécute toujours (nettoyage). Un `catch` sans filtre attrape tout ; on peut filtrer par type : `catch [System.IO.FileNotFoundException] { }`. **Seules les erreurs terminantes** y arrivent : pour une cmdlet non-terminante, ajoutez `-ErrorAction Stop`.

Syntaxe : `try { } catch [<type>[]] { } catch { } finally { }`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `try { }` | Code surveillé | — |
| `catch [Type]` | Attrape un type d'exception précis | `catch [System.IO.FileNotFoundException]` |
| `catch { }` | Attrape tout le reste | `catch { $_ | Out-String }` |
| `finally { }` | Toujours exécuté (nettoyage) | `finally { $reader.Close() }` |
| `$_` | ErrorRecord courant dans `catch` | `$_.Exception.Message` |
| `throw 'msg'` | Lève une exception | `throw "Fichier manquant : $f"` |

### Exemples commentés

```powershell
# Cas typique : cmdlet + -ErrorAction Stop + try/catch
try {
    $contenu = Get-Content "$env:TEMP\memo_demo\inexistant.txt" -ErrorAction Stop
} catch [System.Management.Automation.ItemNotFoundException] {
    "Fichier absent (exception typée) : $($_.TargetObject)"
} catch {
    "Autre erreur : $($_.Exception.Message)"
} finally {
    "Nettoyage (toujours exécuté)"
}

# Lever sa propre exception
function Get-Donnee {
    param([string]$Source)
    if (-not (Test-Path $Source)) {
        throw "Source introuvable : $Source"    # exception terminante
    }
    Get-Content $Source
}
try { Get-Donnee -Source 'C:\nulle-part.txt' } catch { "Intercepté : $_" }

# Inspecter l'erreur en détail
try { [int]'pas-un-nombre' } catch {
    $_.Exception.GetType().Name     # => ParameterBindingException / PSInvalidCastException
    $_.InvocationInfo.PositionMessage
}
```

### Pièges

- Sans `-ErrorAction Stop`, une cmdlet qui échoue **n'entre pas** dans le `catch` : le piège n°1 des scripts « try/catch qui ne catch rien ».
- Plusieurs `catch` : le premier type compatible gagne ; mettez les plus spécifiques d'abord.
- `throw` avec une chaîne lève une `RuntimeException` : pour un type précis, `[System.Exception]::new('msg')` ou `Write-Error -Exception`.

## Codes de sortie (`exit`, `$LASTEXITCODE`, `$?`)

**À quoi ça sert** : communiquer le succès/échec d'un script aux systèmes externes (planificateur, CI, shell appelant).

**Comment ça marche** : `$LASTEXITCODE` contient le code de retour du **dernier programme natif** (exe) lancé ; 0 = succès par convention. `exit <n>` termine le script/session avec ce code. `$?` est un booléen PowerShell : `$true` si la **dernière commande PowerShell** a réussi (indépendant de `$LASTEXITCODE`).

Syntaxe : `exit <int>` — lecture : `$LASTEXITCODE`, `$?`

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `exit 0` | Sortie avec succès | `exit 0` |
| `exit 1` | Sortie avec échec | `exit 1` |
| `$LASTEXITCODE` | Code du dernier exe natif | `ping.exe -n 1 x; $LASTEXITCODE` |
| `$?` | Succès de la dernière cmdlet PS | `Get-Item x; $?` |

### Exemples commentés

```powershell
# Exécuter un programme natif et vérifier son code
cmd.exe /c 'exit 3'
"Code natif : $LASTEXITCODE"        # => 3

# cmdlet PowerShell : $? (pas $LASTEXITCODE, qui reste l'ancien code !)
Get-Item C:\Windows\notepad.exe | Out-Null
"Cmdlet OK ? $?"                    # => True

# Pattern de fin de script
try {
    Get-Item 'C:\Windows\notepad.exe' -ErrorAction Stop
    exit 0     # succès
} catch {
    exit 1     # échec
}
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : PS 7.4+ copie `$LASTEXITCODE` en sortie quand le script se termine sans `exit` ; PS 5.1 ne le fait pas. Soyez explicite : terminez toujours par `exit $code`.
- `$?` et `$LASTEXITCODE` sont **indépendants** : après un exe natif, `$?` dit si *l'appel* a réussi, pas le programme.

## `ExecutionPolicy`

**À quoi ça sert** : contrôler quels scripts `.ps1` peuvent être exécutés (mesure de sécurité Windows).

**Comment ça marche** : `Get-ExecutionPolicy -List` montre les niveaux (MachinePolicy, UserPolicy, Process, CurrentUser, LocalMachine), le plus prioritaire défini gagne. `-Scope` cible un niveau. `Bypass` : tout est permis sans question ; `RemoteSigned` : les scripts locaux s'exécutent, ceux téléchargés (Zone.Identifier) doivent être signés. Les politiques **bloquent** les scripts, pas les commandes interactives ni les `-Command`.

Syntaxe : `Get-ExecutionPolicy [-List]` / `Set-ExecutionPolicy -ExecutionPolicy <nom> [-Scope <Process|CurrentUser|LocalMachine>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-ExecutionPolicy` | Politique à appliquer | `-ExecutionPolicy RemoteSigned` |
| `-Scope Process` | Pour la session courante seulement (pas d'admin requis) | `-Scope Process` |
| `-Scope CurrentUser` | Pour cet utilisateur (persistant) | `-Scope CurrentUser` |
| `-Scope LocalMachine` | Pour la machine (admin requis) | `-Scope LocalMachine` |
| `-Force` | Sans confirmation | `-Force` |

### Exemples commentés

```powershell
# Voir la politique effective et les niveaux
Get-ExecutionPolicy
Get-ExecutionPolicy -List

# Autoriser les scripts locaux pour l'utilisateur courant (besoin ponctuel d'une console admin)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

# Bypass pour UNE session seulement (ne modifie rien de persistant)
powershell.exe -ExecutionPolicy Bypass -File .\mon-script.ps1

# Politiques possibles : Restricted (défaut client), AllSigned, RemoteSigned, Unrestricted, Bypass
```

### Pièges

- `Restricted` (défaut Windows client) **bloque tous les .ps1** : le fameux « running scripts is disabled ». La solution propre : `RemoteSigned` en `CurrentUser`.
- `-Scope Process` est le plus sûr pour un test ponctuel : aucun changement persistant, aucune élévation requise.
- `ExecutionPolicy` n'est **pas** un périmètre de sécurité dur (contournable) ; c'est un garde-fou anti-erreur. La vraie sécurité passe par la signature de code et les AppLocker/WDAC.

---

*Suite : [07-process-systeme.md](07-process-systeme.md) — processus et système.*
