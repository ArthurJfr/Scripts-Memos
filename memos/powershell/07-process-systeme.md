# 07 — Processus et système

Inspecter et piloter processus, services, tâches planifiées, informations système, lecteurs PowerShell et journaux d'événements. La plupart des commandes exigent Windows (pas de monde Linux/macOS sauf indication).

## `Get-Process`

**À quoi ça sert** : lister les processus en cours et leurs propriétés (PID, mémoire, CPU, chemin de l'exe).

**Comment ça marche** : sans paramètre, retourne tous les processus (`System.Diagnostics.Process`). `-Name` filtre par nom (jokers OK, sans extension `.exe`), `-Id` par PID. Retourne une erreur non-terminante si le nom/PID n'existe pas. Les propriétés utiles : `Id`, `Name`, `Path`, `WorkingSet64` (mémoire), `StartTime` (souvent bloquée sans droits).

Syntaxe : `Get-Process [[-Name] <string[]>] [-Id <int[]>] [-IncludeUserName] [-FileVersionInfo]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Name` | Filtrer par nom de processus (jokers, sans `.exe`) | `-Name notepad` ou `-Name 'svc*'` |
| `-Id` | Filtrer par PID | `-Id 4280` |
| `-IncludeUserName` | Ajoute la colonne propriétaire (admin requis) | `-IncludeUserName` |
| `-FileVersionInfo` | Version du fichier exécutable | `-FileVersionInfo` |
| `-Module` | Liste les DLL chargées (admin souvent requis) | `-Module` |

### Exemples commentés

```powershell
# Tous les processus
Get-Process

# Un processus précis (sans .exe)
Get-Process -Name explorer | Select-Object Name, Id, Path

# Les 5 processus les plus gourmands en mémoire
Get-Process |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First 5 Name, Id,
        @{N='Mo';E={ [math]::Round($_.WorkingSet64 / 1MB, 0) }}

# Trouver un processus par PID puis inspecter son exécutable
$p = Get-Process -Id (Get-Process -Name explorer | Select-Object -First 1).Id
$p.Path

# Processus lancés dans les dernières 24 h ( StartTime souvent interdite hors session élevée)
Get-Process -ErrorAction SilentlyContinue |
    Where-Object { $_.StartTime -gt (Get-Date).AddDays(-1) } |
    Select-Object -First 5 Name, Id, StartTime
```

### Pièges

- Le nom n'inclut **pas** l'extension : `-Name notepad`, pas `-Name notepad.exe`.
- `StartTime`, `Path` et `IncludeUserName` échouent pour les processus système si la session n'est pas élevée : prévoyez `-ErrorAction SilentlyContinue`.

## `Stop-Process`

**À quoi ça sert** : terminer un ou plusieurs processus (l'équivalent de tuer le processus).

**Comment ça marche** : envoie une demande d'arrêt ; `-Force` tue brutalement (équivalent TerminateProcess) sans laisser le processus s'arrêter proprement. Nécessite les droits suffisants (un process d'un autre utilisateur exige admin). Retourne rien par défaut, erreur non-terminante si le PID n'existe plus.

Syntaxe : `Stop-Process [-Name <string[]>] [-Id <int[]>] [-Force] [-PassThru] [-WhatIf] [-Confirm]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Name` | Processus à arrêter par nom | `-Name notepad` |
| `-Id` | Processus à arrêter par PID | `-Id 4280` |
| `-Force` | Tue sans demander au processus de se fermer proprement | `-Force` |
| `-PassThru` | Retourne le processus arrêté | `-PassThru` |
| `-WhatIf` / `-Confirm` | Simulation / confirmation | `-WhatIf` |

### Exemples commentés (sans danger)

```powershell
# Lancer un Notepad de test et l'arrêter proprement
Start-Process notepad
Start-Sleep -Seconds 1
Stop-Process -Name notepad -Force

# Arrêt par PID (plus sûr si plusieurs processus portent le même nom)
$p = Start-Process notepad -PassThru     # -PassThru retourne l'objet Process
Start-Sleep -Seconds 1
Stop-Process -Id $p.Id -Force

# Vérifier qu'il n'y a plus de notepad
Get-Process -Name notepad -ErrorAction SilentlyContinue   # (silence = arrêté)
```

### Pièges

- **DANGER** : `Stop-Process -Name 'svc*' -Force` peut tuer des services critiques. Vérifiez **toujours** avec `Get-Process -Name ...` avant, et testez avec `-WhatIf`.
- `Stop-Process` sur un processus système (`System`, `Idle`...) échoue même en admin — sauf exceptions à ne pas tenter.

## `Get-Service`

**À quoi ça sert** : lister les services Windows et leur état (`Running`, `Stopped`) et type de démarrage.

**Comment ça marche** : retourne des objets `ServiceController` ; `Status` donne l'état courant, mais **pas** le type de démarrage (Automatic/Manual/Disabled) : il faut passer par `Get-CimInstance Win32_Service` ou la propriété `StartType` (disponible sur l'objet retourné depuis PS 5.0 via `-ComputerName`... en pratique `StartType` est présent sur l'objet en PS 5.1+).

Syntaxe : `Get-Service [[-Name] <string[]>] [-DisplayName <string[]>] [-ComputerName <string[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Name` | Par nom de service (jokers) | `-Name 'wuauserv'` ou `-Name 'Win*'` |
| `-DisplayName` | Par nom affiché | `-DisplayName 'Windows Update*'` |
| `-DependentServices` | Services qui dépendent de celui-ci | `-Name LanmanServer -DependentServices` |
| `-RequiredServices` | Services dont il dépend | `-Name LanmanServer -RequiredServices` |

### Exemples commentés

```powershell
# Tous les services, état trié
Get-Service | Sort-Object Status | Select-Object -First 5 Name, Status

# Un service précis avec son type de démarrage
Get-Service -Name wuauserv | Select-Object Name, Status, StartType

# Détails techniques (compte d'exécution, description...) via CIM
Get-CimInstance Win32_Service -Filter "Name='wuauserv'" |
    Select-Object Name, State, StartMode, StartName, Description

# Services automatiques mais arrêtés (diagnostic classique)
Get-CimInstance Win32_Service |
    Where-Object { $_.StartMode -eq 'Automatic' -and $_.State -ne 'Running' -and $_.State -ne 'Paused' } |
    Select-Object Name, DisplayName, State, StartMode
```

### Pièges

- `Status` (ServiceController) et `StartMode`/`StartType` viennent d'objets différents : ne mélangez pas `Get-Service` et `Get-CimInstance Win32_Service` dans un même filtre sans uniformiser.
- La propriété `StartType` sur l'objet `Get-Service` peut être vide pour des services en mode pilote.

## `Start-Service` / `Stop-Service` / `Restart-Service`

**À quoi ça sert** : démarrer, arrêter ou redémarrer un service Windows.

**Comment ça marche** : agissent sur le gestionnaire de services ; la plupart des opérations exigent une session **administrateur**. `Stop-Service` respecte les dépendances (`-Force` arrête aussi les services dépendants). `-PassThru` retourne l'objet service après l'action. Erreurs non-terminantes par défaut si le service ne démarre pas : combinez avec `try/catch` et `-ErrorAction Stop`.

Syntaxe : `Start-Service [-Name] <string>` / `Stop-Service [-Name] <string> [-Force]` / `Restart-Service [-Name] <string> [-Force]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Name` | Nom du service | `-Name wuauserv` |
| `-DisplayName` | Par nom affiché | `-DisplayName 'Print Spooler'` |
| `-Force` (Stop/Restart) | Arrête aussi les services dépendants | `-Force` |
| `-PassThru` | Retourne l'objet service | `-PassThru` |
| `-ErrorAction Stop` | Rend l'échec interceptable | `-ErrorAction Stop` |

### Exemples commentés

```powershell
# Redémarrer le spouleur d'impression (session admin requise)
# Restart-Service -Name Spooler -Force

# Démarrer avec vérification (dans une session avec droits)
$svc = Get-Service -Name wuauserv
if ($svc.Status -ne 'Running') {
    try {
        Start-Service -Name $svc.Name -ErrorAction Stop
        "Service démarré"
    } catch {
        "Échec du démarrage : $($_.Exception.Message)"
    }
}
Get-Service -Name wuauserv | Select-Object Name, Status

# Pattern de redémarrage robuste (à exécuter élevé)
# Stop-Service -Name Spooler -Force -ErrorAction Stop
# Start-Sleep -Seconds 2
# Start-Service -Name Spooler -ErrorAction Stop
```

### Pièges

- La plupart des actions sur les services exigent une console **élevée** : sinon « PermissionDenied ».
- Un service « désactivé » (`StartType = Disabled`) ne démarre pas : changez d'abord `Set-Service -StartupType Manual` (admin requis).

## `Get-ScheduledTask`

**À quoi ça sert** : lister et interroger les tâches planifiées de Windows (module `ScheduledTasks`, Windows 8+/2012+).

**Comment ça marche** : retourne des objets `CimInstance` (fournisseur ScheduledTasks) ; `State` donne Ready/Running/Disabled. Les actions, déclencheurs et la dernière exécution se lisent via `Get-ScheduledTaskInfo` ou en creusant `.Actions` / `.Triggers`. Pas d'admin requis pour lire la plupart des tâches.

Syntaxe : `Get-ScheduledTask [[-TaskName] <string[]>] [[-TaskPath] <string[]>] [-State <state[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-TaskName` | Nom de la tâche (jokers) | `-TaskName '\MonScript*'` |
| `-TaskPath` | Dossier logique de la planification | `-TaskPath '\Microsoft\Windows\*'` |
| `-State` | Filtrer par état (Ready, Running, Disabled...) | `-State Disabled` |

### Exemples commentés

```powershell
# Toutes les tâches non-Microsoft
Get-ScheduledTask |
    Where-Object { $_.TaskPath -notlike '\Microsoft*' } |
    Select-Object TaskName, State

# Infos d'exécution : dernier résultat, prochaine exécution
Get-ScheduledTask -TaskName '\Microsoft\Windows\UpdateOrchestrator\Universal Orchestrator Start' -ErrorAction SilentlyContinue |
    Get-ScheduledTaskInfo |
    Select-Object TaskName, LastRunTime, LastTaskResult, NextRunTime

# Tâches désactivées (souvent un signe de nettoyage ou d'un souci)
Get-ScheduledTask -State Disabled | Select-Object -First 5 TaskName, TaskPath

# Actions d'une tâche (quel programme, quels arguments)
(Get-ScheduledTask -TaskName 'MapsToastTask' -ErrorAction SilentlyContinue).Actions |
    Select-Object Execute, Arguments
```

### Pièges

- `LastTaskResult` = `0x0` (0) : succès ; `0x41303` : tâche jamais exécutée ; les autres codes sont des codes d'erreur Windows.
- Certaines tâches système refusent la lecture de leurs actions sans élévation : filtrez vos recherches sur vos propres dossiers de tâches.

## `Get-ComputerInfo`

**À quoi ça sert** : récupérer un lot d'informations système (OS, RAM, processeur, BIOS, réseau...).

**Comment ça marche** : retourne un objet unique aux dizaines de propriétés ; la sélection ciblée (`Select-Object`) est quasi indispensable. ⚠️ **PS 5.1 vs 7** : sur PS 7+, `Get-ComputerInfo` est plus lent et parfois moins complet que sous PS 5.1 selon les classes CIM disponibles — pour les infos essentielles, les commandes CIM restent fiables.

Syntaxe : `Get-ComputerInfo [-Property <string[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Property` | Filtre les propriétés retournées (jokers) | `-Property 'Os*'` |

### Exemples commentés

```powershell
# Version OS, RAM, nom de machine
Get-ComputerInfo | Select-Object CsName, WindowsProductName, OsVersion, CsTotalPhysicalMemory

# Sélection par motif : toutes les propriétés liées à l'OS
Get-ComputerInfo -Property 'Os*' | Select-Object -First 10

# Alternatives CIM, plus rapides et plus stables
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, LastBootUpTime
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, TotalPhysicalMemory
```

### Pièges

- Sans `-Property`, la commande peut prendre plusieurs secondes (inventaire complet) : filtrez.
- Les noms de propriétés diffèrent selon la version de Windows : préférez les classes CIM documentées (`Win32_*`) pour des scripts à travers plusieurs machines.

## `Get-PSDrive`

**À quoi ça sert** : lister les lecteurs PowerShell : disques (`C:`), réseau (`Z:`), registre (`HKLM:`), env, certificats, fonctions...

**Comment ça marche** : retourne des objets `PSDriveInfo` ; la colonne `Provider` indique le type de contenu (FileSystem, Registry, Environment...). `New-PSDrive -Persist` crée un lecteur réseau mappé visible dans l'explorateur. Les PSDrives permettent de naviguer dans des données non-fichiers avec les mêmes cmdlets (`Get-ChildItem HKLM:\SOFTWARE`).

Syntaxe : `Get-PSDrive [[-Name] <string[]>] [-PSProvider <string[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Name` | Un lecteur précis | `-Name C` |
| `-PSProvider` | Filtrer par fournisseur | `-PSProvider FileSystem` |
| *(New-PSDrive)* | Créer un lecteur (temporaire ou persistant) | `New-PSDrive -Name Z -PSProvider FileSystem -Root \\srv\partage -Persist` |
| *(Remove-PSDrive)* | Supprimer un lecteur PS | `Remove-PSDrive -Name Z` |

### Exemples commentés

```powershell
# Tous les lecteurs PowerShell (bien plus que les lettres de disque !)
Get-PSDrive | Select-Object Name, Provider, Root

# Uniquement les lecteurs de fichiers, avec usage disque
Get-PSDrive -PSProvider FileSystem |
    Select-Object Name,
        @{N='Libre(To)';E={ if ($_.Free) { "{0:N1} Go" -f ($_.Free/1GB) } } },
        Used, Free

# Naviguer dans le registre comme dans un système de fichiers
Get-ChildItem HKLM:\SOFTWARE\Microsoft | Select-Object -First 5 Name

# Créer/supprimer un mappage réseau persistant (visible dans l'Explorateur)
# New-PSDrive -Name Z -PSProvider FileSystem -Root '\\serveur\partage' -Persist
# Remove-PSDrive -Name Z
```

### Pièges

- `Get-PSDrive` liste aussi `Alias`, `Env`, `Function`, `Variable` : filtrez avec `-PSProvider FileSystem` si vous cherchez des disques.
- Les lecteurs créés **sans** `-Persist` n'existent que dans la session PowerShell courante.

## `Get-EventLog` vs `Get-WinEvent`

**À quoi ça sert** : lire les journaux d'événements Windows (Application, System, Security...). `Get-WinEvent` est la commande moderne et complète ; `Get-EventLog` est hérité.

**Comment ça marche** : `Get-WinEvent` interroge le sous-système ETW, accepte les journaux classiques **et** les journaux modernes (Operational, Analytic), et supporte des requêtes **XPath** (puissantes et rapides). `Get-EventLog` ne voit que les journaux classiques et est **déprécié** (signalé comme tel sous PS 7). Pour le journal Security, des droits admin sont nécessaires.

Syntaxe : `Get-WinEvent [-LogName <string[]>] [-MaxEvents <int>] [-FilterXml <xml>] [-FilterHashtable <hashtable>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-LogName` | Journal(s) à lire | `-LogName System` |
| `-MaxEvents` | Limite le nombre d'événements retournés | `-MaxEvents 10` |
| `-FilterHashtable` | Filtre structuré (rapide, côté fournisseur) | `@{LogName='System'; Level=2}` |
| `-FilterXPath` | Requête XPath brute | `-FilterXPath "*[System[(Level=2)]]"` |
| `-Oldest` | Ordre chronologique (requis sur certains journaux) | `-Oldest` |

### Exemples commentés

```powershell
# Les 10 derniers événements critiques ou erreurs du journal System
Get-WinEvent -FilterHashtable @{ LogName='System'; Level=1,2 } -MaxEvents 10 |
    Select-Object TimeCreated, Id, ProviderName, Message

# Erreurs des dernières 24 h uniquement
Get-WinEvent -FilterHashtable @{
    LogName   = 'Application'
    Level     = 2
    StartTime = (Get-Date).AddDays(-1)
} -MaxEvents 5 -ErrorAction SilentlyContinue

# Lister les journaux disponibles (beaucoup plus que les 3 classiques)
Get-WinEvent -ListLog * -ErrorAction SilentlyContinue |
    Where-Object RecordCount -gt 0 |
    Select-Object -First 5 LogName, RecordCount

# Équivalent legacy : Get-EventLog (déprécié, à éviter dans du nouveau code)
# Get-EventLog -LogName System -Newest 5 -EntryType Error
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : `Get-EventLog` n'existe plus nativement en PS 7 (via compatibilité uniquement) ; tout nouveau script doit utiliser `Get-WinEvent`.
- Sans événement correspondant, `Get-WinEvent` lève une erreur terminante (« No events were found ») : enveloppez dans `try/catch` ou ajoutez `-ErrorAction SilentlyContinue`.
- `-FilterHashtable` est **beaucoup** plus rapide que `| Where-Object` sur de gros journaux : filtrez côté fournisseur.

---

*Suite : [08-reseau.md](08-reseau.md) — HTTP, DNS et connectivité.*
