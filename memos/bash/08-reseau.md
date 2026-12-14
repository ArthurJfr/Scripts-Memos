# 08 — Réseau

Fichier autonome : télécharger, tester la connectivité, se connecter à distance et inspecter le réseau.

## `curl`

**À quoi ça sert** : transférer des données vers/depuis une URL : télécharger, appeler une API, envoyer un formulaire.

**Comment ça marche** : `curl URL` affiche la réponse sur la sortie standard ; `-o` l'écrit dans un fichier, `-I` ne demande que les en-têtes. Il retourne 0 en succès et un code d'erreur spécifique sinon (6 = hôte inconnu, 7 = connexion refusée, 22 = HTTP >= 400 avec `-f`). HTTPS, proxy, cookies et authentification sont gérés nativement.

Syntaxe : `curl [OPTIONS] URL`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-o FICHIER` | Écrit la réponse dans un fichier | `curl -o page.html URL` |
| `-O` | Sauvegarde avec le nom distant | `curl -O https://ex.tld/arch.tar.gz` |
| `-L` | Suit les redirections (301, 302...) | `curl -L https://git.io/xxx` |
| `-I` | Requête HEAD : juste les en-têtes | `curl -I https://example.com` |
| `-X MÉTHODE` | Méthode HTTP (GET, POST, DELETE...) | `curl -X POST URL` |
| `-d DONNÉES` | Corps de la requête (POST) | `curl -d '{"a":1}' -H 'Content-Type: application/json' URL` |
| `-H EN-TÊTE` | Ajoute un en-tête | `curl -H "Authorization: Bearer $T" URL` |
| `-f` | Échoue (code 22) sur les erreurs HTTP 4xx/5xx | `curl -fsSL URL` |
| `-s` / `-S` | Silencieux / silencieux mais erreurs affichées | `curl -sS URL` |
| `--max-time N` | Timeout global en secondes | `curl --max-time 10 URL` |

### Exemples commentés

```bash
$ curl -I https://example.com             # en-têtes HTTP seulement
$ curl -fsSL https://example.com -o /tmp/page.html && echo "téléchargé"   # silencieux, échec si 4xx/5xx
$ curl -s "https://api.github.com/zen"    # réponse d'une API publique
$ curl -L -o /tmp/fichier "https://example.com/fichier" --max-time 30     # suit redirections, timeout 30 s
```

### Pièges

- Sans `-f`, curl retourne 0 même sur une page 404 : en script, toujours `-fsSL` (ou testez le code avec `-w '%{http_code}'`).
- Le JSON de `-d` doit être quoté en simple quotes : les doubles quotes du shell casseront la requête.
- `-o` sans `-s` pollue la sortie de la barre de progression : combinez les deux en script.

---

## `wget`

**À quoi ça sert** : télécharger des fichiers, y compris récursivement tout un site.

**Comment ça marche** : `wget URL` télécharge dans le répertoire courant avec le nom distant, en affichant une barre de progression. Contrairement à curl, il reprend les téléchargements interrompus (`-c`) et peut spider un site (`-r`). Codes de sortie : 0 succès, 1-8 selon l'erreur (4 = échec réseau, 8 = erreur serveur).

Syntaxe : `wget [OPTIONS] URL`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-O FICHIER` | Nom de fichier de destination | `wget -O /tmp/x.zip URL` |
| `-c` | Reprend un téléchargement interrompu | `wget -c URL` |
| `-q` | Silencieux | `wget -q URL` |
| `-r` / `-l N` | Récursif / profondeur max | `wget -r -l 2 URL` |
| `-P RÉP` | Répertoire de destination | `wget -P /tmp/downloads URL` |
| `--limit-rate=V` | Limite la bande passante | `wget --limit-rate=200k URL` |
| `-nv` | Peu verbeux, mais log lisible | `wget -nv URL` |

### Exemples commentés

```bash
$ wget -q -O /tmp/page.html https://example.com && echo ok   # téléchargement silencieux
$ wget -c https://example.com/gros.iso                       # reprend là où c'était arrêté
$ wget -P /tmp/downloads https://example.com/fichier.txt     # télécharge dans un dossier précis
```

### Pièges

- `wget` n'est pas installé par défaut partout (Git Bash Windows : `curl` oui, `wget` non).
- `wget -r` peut aspirer un site entier : limite avec `-l`, `--domains`, `--no-parent`.
- `wget` vs `curl` : wget pour télécharger des fichiers, curl pour appeler des APIs et des requêtes fines.

---

## `ping`

**À quoi ça sert** : tester qu'une machine répond sur le réseau et mesurer la latence.

**Comment ça marche** : `ping hôte` envoie des paquets ICMP echo et attend les réponses ; chaque ligne affiche le temps aller-retour (`time=12.3 ms`). Sur Linux il tourne **sans fin** jusqu'à Ctrl+C (utilisez `-c N`) ; sur macOS il s'arrête par défaut. Code 0 si au moins une réponse, 1 si aucune.

Syntaxe : `ping [OPTIONS] HÔTE`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-c N` | Envoie N paquets puis s'arrête (Linux) | `ping -c 4 example.com` |
| `-W N` | Timeout d'attente en secondes | `ping -c 1 -W 2 hôte` |
| `-i N` | Intervalle entre paquets | `ping -i 0.2 hôte` |
| `-4` / `-6` | Force IPv4 / IPv6 | `ping -6 example.com` |

### Exemples commentés

```bash
$ ping -c 4 example.com        # 4 paquets, puis résumé (pertes, latence moyenne)
$ ping -c 1 -W 2 8.8.8.8 > /dev/null && echo "réseau ok"   # test de connectivité en script
$ ping -c 3 localhost          # teste la pile réseau locale
```

### Pièges

- Ne pas oublier `-c` sur Linux : le ping ne s'arrête jamais seul et bloque un script.
- Beaucoup de serveurs et pare-feux **bloquent ICMP** : « pas de réponse » ne veut pas dire « machine morte » (essayez `curl` ou un port spécifique).
- Sous Windows (cmd), c'est `-n N` qui compte les paquets, pas `-c`.

---

## `ssh`

**À quoi ça sert** : ouvrir un shell distant sécurisé ou exécuter une commande sur un serveur.

**Comment ça marche** : `ssh utilisateur@hôte` établit une connexion chiffrée (authentification par clé ou mot de passe) et lance un shell distant. Avec une commande en argument, il exécute la commande, affiche le résultat et **retourne son code de sortie**. Les clés vivent dans `~/.ssh/` (`id_ed25519` + `id_ed25519.pub`), la config des hôtes dans `~/.ssh/config`.

Syntaxe : `ssh [OPTIONS] [utilisateur@]hôte [COMMANDE]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `user@hôte` | Cible de connexion | `ssh alice@serveur.ex` |
| `-p PORT` | Port distant (défaut 22) | `ssh -p 2222 alice@serveur` |
| `-i CLÉ` | Clé privée à utiliser | `ssh -i ~/.ssh/cle_prod alice@serveur` |
| `-v` / `-vvv` | Débogage de la connexion | `ssh -v alice@serveur` |
| `-L P:dst:p` | Tunnel de port local | `ssh -L 8080:localhost:80 srv` |
| `-C` | Compression | `ssh -C srv` |
| `-o Option=V` | Option ponctuelle | `ssh -o StrictHostKeyChecking=no srv` |

### Exemples commentés

```bash
$ ssh alice@serveur.example.com               # shell interactif distant
$ ssh alice@serveur 'uname -a'                # exécute et revient
$ ssh -p 2222 alice@serveur 'df -h /'         # port personnalisé + commande
$ ssh-keygen -t ed25519                       # crée une paire de clés (interactif)
$ ssh-copy-id alice@serveur                   # installe la clé publique sur le serveur
```

### Pièges

- La première connexion demande de valider l'empreinte du serveur : méfiez-vous si elle change soudain (possible MITM).
- Une commande distante entre quotes simples garde ses variables locales côté serveur ; entre doubles quotes, elles sont développées **avant** l'envoi.
- `ssh` sans TTY ne peut pas lancer un éditeur interactif : ajoutez `-t` pour forcer un pseudo-terminal.

---

## `scp`

**À quoi ça sert** : copier des fichiers entre machines via SSH.

**Comment ça marche** : `scp SOURCE DEST` fonctionne comme `cp`, mais chaque côté peut être distant sous la forme `user@hôte:/chemin`. Il utilise SSH : mêmes clés, mêmes ports (`-P`, majuscule !). Code 0 si toute la copie a réussi. Pour de gros transferts ou de la reprise, préférez `rsync`.

Syntaxe : `scp [OPTIONS] SOURCE... DEST`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-r` | Récursif : répertoires entiers | `scp -r projet/ srv:~/projets/` |
| `-P PORT` | Port SSH distant (⚠️ majuscule, contrairement à ssh) | `scp -P 2222 f srv:` |
| `-i CLÉ` | Clé privée | `scp -i ~/.ssh/cle f srv:` |
| `-p` | Préserve les dates et permissions | `scp -p f srv:` |
| `-C` | Compression du flux | `scp -C gros.tar srv:` |
| `user@hôte:` | Côté distant : sans chemin = répertoire home | `scp srv:log.txt .` |

### Exemples commentés

```bash
$ scp /tmp/fruits.txt alice@serveur:~/            # local -> distant (home)
$ scp alice@serveur:/var/log/app.log /tmp/        # distant -> local
$ scp -r projet/ alice@serveur:~/sauves/          # un répertoire entier
$ scp alice@srv1:f.txt alice@srv2:/tmp/           # de serveur à serveur
```

### Pièges

- `-P` (majuscule) chez `scp` mais `-p` (minuscule) chez `ssh` : confusion classique.
- Le `:` après l'hôte est **obligatoire** pour un chemin distant : `scp f serveur/tmp` copie dans un fichier local nommé `serveur/tmp`.
- Les chemins distants avec espaces doivent être quotés deux fois : `srv:"/chemin/avec espaces/"`.

---

## `ss` / `netstat`

**À quoi ça sert** : lister les connexions réseau et les ports en écoute de la machine.

**Comment ça marche** : `ss` (outil moderne, remplace `netstat` sur les Linux récents) lit directement le noyau : sockets TCP/UDP, état (`LISTEN`, `ESTAB`), ports. Options courantes combinées : `-tlnp` = TCP, en écoute, numérique, avec processus. `netstat` garde la même logique (`-tlnp` aussi). Code 0 en succès.

Syntaxe : `ss [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-t` | TCP seulement | `ss -t` |
| `-l` | Sockets en écoute seulement | `ss -tl` |
| `-n` | Ne résout pas les noms (numérique, rapide) | `ss -tln` |
| `-p` | Montre le processus qui tient le socket (root souvent requis) | `sudo ss -tlnp` |
| `-u` | UDP | `ss -uln` |
| `-a` | Toutes les connexions, pas seulement LISTEN | `ss -tan` |
| `state established` | Filtre par état | `ss -tn state established` |

### Exemples commentés

```bash
$ ss -tln                     # tous les ports TCP en écoute, en numérique
$ sudo ss -tlnp | grep :22    # quel processus écoute sur le port 22
$ ss -tn state established    # connexions TCP actives
```

### Pièges

- `-p` ne montre les processus que pour vos propres processus, sauf root : utilisez `sudo`.
- `netstat` est déprécié sur les Linux récents (paquet `net-tools`) : `ss` est l'outil de référence.
- Sur macOS, `netstat` n'accepte pas `-p` pour les processus : utilisez `lsof -i :PORT`.

---

## `dig`

**À quoi ça sert** : interroger le DNS : résoudre un nom, inspecter les enregistrements, tester un serveur de noms.

**Comment ça marche** : `dig NOM` interroge le résolveur configuré (`/etc/resolv.conf`) pour l'enregistrement A et affiche la réponse dans une section `ANSWER SECTION` ; `+short` donne juste la/les adresses. Le TTL et le serveur interrogé figurent dans la sortie. Pour d'autres types : `dig NOM MX`, `TXT`, `NS`, `CNAME`. Code 0 si la requête a été émise (même sans réponse).

Syntaxe : `dig [OPTIONS] NOM [TYPE]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `NOM` | Nom de domaine à interroger | `dig example.com` |
| `TYPE` | Type d'enregistrement (A, MX, TXT, NS, AAAA) | `dig example.com MX` |
| `@SERVEUR` | Interroge un serveur DNS précis | `dig @8.8.8.8 example.com` |
| `+short` | Sortie minimale : juste la réponse | `dig +short example.com` |
| `+trace` | Suit la chaîne DNS depuis la racine | `dig +trace example.com` |
| `-x IP` | Résolution inverse (IP -> nom) | `dig -x 8.8.8.8` |

### Exemples commentés

```bash
$ dig +short example.com            # les adresses IP, rien d'autre
$ dig example.com MX +short         # serveurs de messagerie du domaine
$ dig @8.8.8.8 example.com          # interroge Google DNS explicitement
$ dig +short txt example.com        # enregistrements TXT
```

### Pièges

- `dig` retourne 0 même si le domaine n'existe pas (status NXDOMAIN) : testez la sortie, pas le code de retour, ou utilisez `+short` vide.
- `dig` n'est pas installé par défaut partout : paquet `dnsutils` (Debian), `bind-utils` (RHEL) ; `brew install bind` (macOS).
- Ne pas confondre A (IPv4) et AAAA (IPv6) : `dig +short` sans type ne renvoie que le A par défaut.
