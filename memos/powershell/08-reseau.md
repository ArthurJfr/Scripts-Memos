# 08 — Réseau

HTTP et API REST, connectivité TCP, ports ouverts, DNS, et le piège historique de l'alias `curl`. Fonctionne sur Windows, et pour la plupart des cmdlets aussi sur Linux/macOS avec PowerShell 7.

## `Invoke-WebRequest`

**À quoi ça sert** : faire une requête HTTP(S) et récupérer la **réponse complète** (statut, en-têtes, contenu) — le `wget`/`curl` de PowerShell.

**Comment ça marche** : retourne un objet de réponse : `StatusCode`, `Headers`, et `Content` (chaîne ou tableau d'octets). Sous PS 7, `Content` d'une page HTML est une chaîne, et l'objet expose aussi `Links`, `Images`, `Forms` (parsing automatique). Sous PS 5.1, le parsing HTML repose sur Internet Explorer (`-UseBasicParsing` le désactive et évite des plantages en session non interactive). `-OutFile` écrit directement sur disque.

Syntaxe : `Invoke-WebRequest [-Uri] <uri> [-Method <string>] [-OutFile <string>] [-Headers <hashtable>] [-UseBasicParsing]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Uri` | URL cible | `-Uri https://example.com` |
| `-Method` | Verbe HTTP (Get, Post, Put, Delete, Head) | `-Method Post` |
| `-OutFile` | Enregistrer la réponse dans un fichier | `-OutFile page.html` |
| `-Headers` | En-têtes personnalisés | `-Headers @{Authorization="Bearer $token"}` |
| `-ContentType` | Type MIME du corps envoyé | `-ContentType 'application/json'` |
| `-Body` | Corps de la requête | `-Body $json` |
| `-TimeoutSec` | Délai d'attente maximal | `-TimeoutSec 15` |
| `-UserAgent` | En-tête User-Agent | `-UserAgent 'MonScript/1.0'` |

### Exemples commentés

```powershell
# Requête simple et inspection du statut
$reponse = Invoke-WebRequest -Uri 'https://example.com' -TimeoutSec 15
$reponse.StatusCode          # => 200
$reponse.Content.Length

# Télécharger un fichier
Invoke-WebRequest -Uri 'https://example.com' -OutFile "$env:TEMP\page.html"
(Get-Item "$env:TEMP\page.html").Length

# Envoyer du JSON en POST
$corps = @{ nom = 'test'; valeur = 42 } | ConvertTo-Json
# $reponse = Invoke-WebRequest -Uri 'https://api.exemple.com/items' `
#     -Method Post -Body $corps -ContentType 'application/json'

# Les erreurs HTTP (404, 500...) lèvent une exception : les intercepter
try {
    Invoke-WebRequest -Uri 'https://httpbin.org/status/404' -TimeoutSec 15 -ErrorAction Stop
} catch {
    $_.Exception.Response.StatusCode.value__    # => 404
}
Remove-Item "$env:TEMP\page.html" -ErrorAction SilentlyContinue
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : en PS 5.1, ajoutez `-UseBasicParsing` (le parsing IE échoue sur les serveurs sans GUI / sessions RDS sans IE initialisé). PS 7 n'en a plus besoin (paramètre ignoré, présent pour compatibilité).
- En PS 5.1, `Invoke-WebRequest` utilise .NET Framework (TLS 1.0 par défaut sur de vieux systèmes) : pour du TLS 1.2, `[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12`. PS 7 gère TLS moderne nativement.
- Un 404 lève une exception : `try/catch` ou `-SkipHttpErrorCheck` (PS 7 uniquement) pour lire le corps quand même.

## `Invoke-RestMethod`

**À quoi ça sert** : appeler une API REST et obtenir **directement des objets PowerShell** (JSON parsé, XML parsé) — sans étape de parsing.

**Comment ça marche** : comme `Invoke-WebRequest` mais le corps de la réponse est automatiquement converti : JSON → objets (`PSCustomObject`), XML → objets. Idéal pour consommer des API. Les erreurs HTTP lèvent des exceptions avec le corps accessible dans `$_.ErrorDetails.Message` (souvent du JSON explicatif).

Syntaxe : `Invoke-RestMethod [-Uri] <uri> [-Method <string>] [-Body <object>] [-Headers <hashtable>] [-ContentType <string>] [-TimeoutSec <int>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Uri` | URL de l'API | `-Uri https://api.github.com` |
| `-Method` | Verbe HTTP | `-Method Post` |
| `-Body` | Corps (chaîne, hashtable, ou objet avec `-ContentType json`) | `-Body $json` |
| `-Headers` | En-têtes (authentification...) | `-Headers @{ Accept = 'application/json' }` |
| `-ContentType` | Type MIME | `-ContentType 'application/json'` |
| `-TimeoutSec` | Délai maximal | `-TimeoutSec 10` |
| `-SkipHttpErrorCheck` (PS7+) | Ne pas lever d'exception sur 4xx/5xx | `-SkipHttpErrorCheck` |

### Exemples commentés

```powershell
# Consommer une API publique : le JSON devient directement un objet
$repos = Invoke-RestMethod -Uri 'https://api.github.com/repositories?per_page=3' -TimeoutSec 15
$repos | Select-Object full_name, stargazers_count   # objets, pas de parsing !

# Accéder aux champs comme à des propriétés normales
$repos[0].full_name

# POST d'un objet (converti en JSON automatiquement en PS 7)
$payload = @{ titre = 'essai' }
# $resultat = Invoke-RestMethod -Uri 'https://jsonplaceholder.typicode.com/posts' `
#     -Method Post -Body ($payload | ConvertTo-Json) -ContentType 'application/json'

# Gérer une erreur d'API avec le corps de la réponse
try {
    Invoke-RestMethod -Uri 'https://httpbin.org/status/500' -TimeoutSec 15 -ErrorAction Stop
} catch {
    "Statut : $($_.Exception.Response.StatusCode.value__)"
    "Corps  : $($_.ErrorDetails.Message)"    # souvent le JSON d'erreur de l'API
}
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : en PS 5.1, `-Body` n'auto-convertit pas les objets en JSON — passez `($obj | ConvertTo-Json)`. PS 7 le fait si `-ContentType` est JSON.
- Si l'API retourne **un seul objet** (pas un tableau), `$resultat` n'est pas un tableau : `$resultat.Count` peut échouer sous PS 5.1 (encapsulez avec `@($resultat)`).
- Les tokens ne doivent jamais figurer en clair dans un script versionné : utilisez `Get-Credential`, un coffre, ou une variable d'environnement.

## `Test-NetConnection`

**À quoi ça sert** : tester la connectivité vers un hôte : ping, port TCP, trace route (module `NetTCPIP`, Windows).

**Comment ça marche** : retourne un objet de diagnostic : `PingSucceeded`, `TcpTestSucceeded`, `RemoteAddress`, `TraceRoute`. Le paramètre `-Port` fait le test crucial « le port est-il ouvert ? » (beaucoup de serveurs bloquent l'ICMP : le ping peut échouer alors que le service répond). La trace route (`-TraceRoute`) est lente : évitez-la dans les scripts.

Syntaxe : `Test-NetConnection [-ComputerName] <string> [-Port <int>] [-TraceRoute] [-InformationLevel Detailed]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-ComputerName` | Hôte à tester | `-ComputerName github.com` |
| `-Port` | Tester un port TCP précis | `-Port 443` |
| `-TraceRoute` | Afficher la route (lent) | `-TraceRoute` |
| `-InformationLevel Detailed` | Sortie complète (avec `PingSucceeded`...) | `-InformationLevel Detailed` |
| `-CommonTCPPort` | Raccourcis : HTTP(80), RDP(3389), SMB(445) | `-CommonTCPPort HTTP` |

### Exemples commentés

```powershell
# Test complet d'un hôte web : ping + port 443
Test-NetConnection -ComputerName github.com -Port 443

# Juste la réponse booléenne (pour un script)
$ok = (Test-NetConnection -ComputerName github.com -Port 443 -WarningAction SilentlyContinue).TcpTestSucceeded
"Port 443 ouvert : $ok"

# Raccourcis par service
Test-NetConnection -ComputerName github.com -CommonTCPPort HTTP

# ⚠️ Lent mais parlant : route vers la cible
# Test-NetConnection -ComputerName github.com -TraceRoute
```

### Pièges

- **Windows uniquement** (module NetTCPIP). Portable : `[System.Net.Sockets.TcpClient]` ou `Test-Connection` (PS7 : `-TargetName`, plus léger).
- Affiche un avertissement quand le ping échoue : ajoutez `-WarningAction SilentlyContinue` en script.
- `PingSucceeded = False` ne veut **pas** dire que le service est down : fiez-vous à `TcpTestSucceeded`.
- ⚠️ **PS 5.1 vs 7** : identique dans les deux, mais `Test-Connection` a changé de signature en PS 7 (`-ComputerName` → `-TargetName`).

## `Get-NetTCPConnection`

**À quoi ça sert** : lister les connexions TCP et ports en écoute de la machine (le `netstat` moderne).

**Comment ça marche** : retourne des objets avec `LocalAddress`, `LocalPort`, `RemoteAddress`, `RemotePort`, `State` (Listen, Established...), et `OwningProcess` (PID) — joignable avec `Get-Process` pour savoir **quel programme** tient le port.

Syntaxe : `Get-NetTCPConnection [[-LocalPort] <int[]>] [-State <state[]>] [-RemoteAddress <string[]>]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-LocalPort` | Filtrer par port local | `-LocalPort 443` |
| `-State Listen` | Ports en écoute | `-State Listen` |
| `-State Established` | Connexions établies | `-State Established` |
| `-RemoteAddress` | Filtrer par IP distante | `-RemoteAddress 10.0.0.*` |
| `-OwningProcess` | Filtrer par PID | `-OwningProcess 1234` |

### Exemples commentés

```powershell
# Tous les ports en écoute, avec le processus propriétaire
Get-NetTCPConnection -State Listen |
    Select-Object LocalAddress, LocalPort, OwningProcess,
        @{N='Processus';E={ (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName }} |
    Sort-Object LocalPort -Unique

# Quel programme utilise le port 3389 (RDP) ?
Get-NetTCPConnection -LocalPort 3389 -State Listen -ErrorAction SilentlyContinue |
    ForEach-Object { Get-Process -Id $_.OwningProcess }

# Connexions sortantes établies vers un hôte
Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue |
    Where-Object { $_.RemoteAddress -notin @('0.0.0.0','::') } |
    Select-Object -First 5 RemoteAddress, RemotePort, OwningProcess
```

### Pièges

- **Windows uniquement**. Sous Linux/macOS/PS7 : `Get-NetTCPConnection` n'existe pas ; utilisez `netstat` ou `ss` en natif.
- `OwningProcess` peut renvoyer un PID qui a disparu au moment de la jointure : prévoyez `-ErrorAction SilentlyContinue` sur `Get-Process`.
- Les ports en écoute sur `127.0.0.1` ne sont accessibles qu'en local ; `[::]` et `0.0.0.0` signifient « toutes les interfaces ».

## `curl.exe` vs alias `curl`

**À quoi ça sert** : ne pas confondre le **vrai** `curl.exe` (outil natif Windows 10+ / installé) avec l'**alias** PowerShell de `Invoke-WebRequest`.

**Comment ça marche** : dans PowerShell, taper `curl` appelle **l'alias** de `Invoke-WebRequest` — syntaxe incompatible avec celle de curl (`-o` n'y signifie pas « output file »). En PS 7+, l'alias a été **supprimé** : `curl` appelle bien `curl.exe`. En PS 5.1, il faut écrire **`curl.exe`** explicitement pour utiliser l'outil natif. Même logique pour `wget` (alias d'IWR en PS 5.1).

Syntaxe : `curl.exe [OPTIONS] URL` (outil natif) vs `curl [OPTIONS] URL` (alias PowerShell en PS 5.1)

### Paramètres

| Élément | Rôle | Exemple |
|---|---|---|
| `curl.exe -o fichier` | Écrire la réponse dans un fichier | `curl.exe -o page.html https://example.com` |
| `curl.exe -I` | En-têtes uniquement (HEAD) | `curl.exe -I https://example.com` |
| `curl.exe -X POST` | Changer de verbe HTTP | `curl.exe -X POST -d 'a=1' URL` |
| `curl.exe -H` | Ajouter un en-tête | `curl.exe -H "Accept: application/json" URL` |
| `Get-Alias curl` | Vérifier ce que « curl » résout | `Get-Alias curl` |
| `Remove-Item alias:curl` | Supprimer l'alias dans la session (PS 5.1) | `Remove-Item alias:curl -ErrorAction SilentlyContinue` |

### Exemples commentés

```powershell
# Qu'appelle réellement "curl" ?
Get-Alias curl -ErrorAction SilentlyContinue   # PS 5.1 : Invoke-WebRequest ; PS 7 : rien

# Utiliser le VRAI curl (le .exe explicite marche partout)
curl.exe -I https://example.com      # en-têtes HTTP
curl.exe -o "$env:TEMP\curl-test.html" https://example.com
(Get-Item "$env:TEMP\curl-test.html").Length
Remove-Item "$env:TEMP\curl-test.html" -ErrorAction SilentlyContinue

# Équivalent PowerShell propre (préféré dans les scripts PS)
Invoke-WebRequest -Uri 'https://example.com' -OutFile "$env:TEMP\iwr.html"
Remove-Item "$env:TEMP\iwr.html" -ErrorAction SilentlyContinue
```

### Pièges

- ⚠️ **PS 5.1 vs 7** : c'est LE piège du copier-coller de commandes curl depuis le web vers PowerShell. Règle : en PS 5.1, **toujours écrire `curl.exe`** (et noter que `-d`, `-X`... ne passent pas par l'alias).
- `curl.exe` avec des arguments entre guillemets doubles : les `$` et `"` doivent être échappés selon les règles PowerShell, pas bash.
- Les messages d'erreur de curl vont sur **stderr** : `$LASTEXITCODE` et la redirection `2>&1` servent à les capturer, pas `$?`.

## `Resolve-DnsName`

**À quoi ça sert** : interroger le DNS : résoudre un nom en adresses, obtenir les enregistrements MX, TXT, CNAME... (module DnsClient, Windows).

**Comment ça marche** : retourne des objets selon le type demandé (`-Type A`, `MX`, `TXT`, `CNAME`, `NS`, `SOA`, `ANY`). `-Server` interroge un serveur DNS précis (diagnostic de réplication/résolution), `-DnsOnly` évite le cache local et les suffixes. Échoue avec une erreur terminante si le nom n'existe pas.

Syntaxe : `Resolve-DnsName [-Name] <string> [-Type <string>] [-Server <string[]>] [-DnsOnly]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-Name` | Nom à résoudre | `-Name github.com` |
| `-Type` | Type d'enregistrement (A, AAAA, MX, TXT, CNAME, NS) | `-Type MX` |
| `-Server` | Serveur DNS à interroger | `-Server 8.8.8.8` |
| `-DnsOnly` | Contourne le cache et NetBIOS | `-DnsOnly` |
| `-TcpOnly` | Force TCP au lieu d'UDP | `-TcpOnly` |

### Exemples commentés

```powershell
# Résoudre un nom (A + CNAME)
Resolve-DnsName -Name github.com | Select-Object Name, Type, IPAddress

# Enregistrements MX d'un domaine (serveurs mail)
Resolve-DnsName -Name github.com -Type MX | Select-Object NameExchange, Preference

# Enregistrements TXT (SPF, vérification de domaine...)
Resolve-DnsName -Name github.com -Type TXT | Select-Object -First 3 Strings

# Interroger un serveur DNS précis (diagnostic : le cache local est-il en cause ?)
Resolve-DnsName -Name github.com -Server 8.8.8.8 -DnsOnly

# Gérer un nom inexistant
try { Resolve-DnsName -Name 'ce-nom-nexiste-surtout-pas.example' -ErrorAction Stop } catch { 'Nom introuvable' }
```

### Pièges

- **Windows uniquement** (module DnsClient). Portable : `[System.Net.Dns]::GetHostAddresses('nom')` (A seulement).
- Le résultat mélange souvent plusieurs types (CNAME + A) : filtrez avec `Where-Object Type -eq 'A'` si vous voulez uniquement les adresses.
- Sans `-DnsOnly`, la résolution peut passer par le cache local ou NetBIOS : pour un vrai diagnostic DNS, ajoutez toujours `-DnsOnly`.

---

*Suite : [09-pieges.md](09-pieges.md) — les pièges classiques et leurs solutions.*
