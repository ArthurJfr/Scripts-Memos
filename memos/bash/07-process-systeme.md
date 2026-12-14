# 07 — Processus et système

Fichier autonome : voir et piloter les processus, mesurer les ressources disque et mémoire.

## `ps`

**À quoi ça sert** : photographier les processus en cours d'exécution.

**Comment ça marche** : `ps` sans option montre seulement vos processus du terminal courant ; `ps aux` (style BSD) ou `ps -ef` (style System V) listent tous les processus du système. Les colonnes utiles : PID, %CPU, %MEM, commande. Code 0 en succès.

Syntaxe : `ps [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `aux` | Tous les processus, tous utilisateurs, avec CPU/mémoire | `ps aux` |
| `-ef` | Tous les processus, format complet avec PPID | `ps -ef` |
| `u` | Format orienté utilisateur avec %CPU/%MEM | `ps -u alice` |
| `-p PID` | Seulement le(s) PID donnés | `ps -p 1234` |
| `--sort=-%mem` | Tri décroissant sur un critère | `ps aux --sort=-%mem` |
| `-f` | Arbre : montre les liens parent/enfant (avec `-e`) | `ps -ef --forest` |

### Exemples commentés

```bash
$ ps aux | head                        # les 10 premières lignes de tous les processus
$ ps aux | grep -v grep | grep bash    # les processus bash, sans la ligne du grep
$ ps aux --sort=-%cpu | head -5        # les 5 plus gros consommateurs de CPU
$ ps -p $$                             # infos sur le shell courant
```

### Pièges

- `ps aux | grep nom` affiche aussi le grep lui-même : filtrez avec `grep -v grep` ou utilisez `pgrep`.
- Les options BSD (`aux`, sans tiret) et System V (`-ef`) ne se mélangent pas : `ps -aux` n'est pas `ps aux`.
- `ps` est une photo instantanée : pour un suivi continu, utilisez `top`.

---

## `top` / `htop`

**À quoi ça sert** : surveiller en temps réel CPU, mémoire et processus.

**Comment ça marche** : `top` rafraîchit l'affichage toutes les 3 s par défaut et se pilote au clavier (`P` tri CPU, `M` tri mémoire, `k` tuer, `q` quitter). `htop` est une version interactive plus riche (défilement, couleurs, arbre) souvent à installer séparément. Ce sont des commandes interactives : elles ne se terminent pas seules.

Syntaxe : `top [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-d N` | Délai de rafraîchissement en secondes | `top -d 1` |
| `-p PID` | Ne surveille que ces PID | `top -p 1234` |
| `-u USER` | Processus d'un seul utilisateur | `top -u alice` |
| `-b` | Mode batch : sortie pour fichier/script | `top -b -n 1` |
| `-n N` | N rafraîchissements puis arrêt | `top -b -n 1 > snap.txt` |

Touches `top` : `P`/`M`=trier par CPU/mémoire, `k`=tuer un PID, `1`=CPU par cœur, `q`=quitter.

### Exemples commentés

```bash
$ top                     # surveillance interactive ; q pour sortir
$ top -b -n 1 | head -20  # un seul cliché, sans interactivité
$ htop                    # si installé : équivalent plus confortable
```

### Pièges

- `top` sans `-b` dans un script ou un cron ne produit rien d'exploitable : toujours `-b -n 1`.
- La ligne `load average` dépend du nombre de cœurs : 2.0 est calme sur 8 cœurs, saturé sur 2.
- `htop` n'est pas préinstallé partout : `sudo apt install htop`, `brew install htop`.

---

## `kill`

**À quoi ça sert** : envoyer un signal à un processus, le plus souvent pour le terminer.

**Comment ça marche** : `kill PID` envoie par défaut `SIGTERM` (15) : une demande d'arrêt propre que le processus peut ignorer. `kill -9 PID` envoie `SIGKILL`, que le noyau applique sans discussion (pas de nettoyage possible). `kill -l` liste les signaux. Code 0 si le signal a été envoyé.

Syntaxe : `kill [SIGNAL] PID...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Envoie SIGTERM (15), arrêt propre | `kill 1234` |
| `-9` / `-KILL` | SIGKILL : tue immédiatement, sans nettoyage | `kill -9 1234` |
| `-15` / `-TERM` | Comme le défaut, explicite | `kill -15 1234` |
| `-1` / `-HUP` | SIGHUP : souvent « recharge la config » | `kill -HUP 1234` |
| `-l` | Liste les signaux disponibles | `kill -l` |
| `pkill MOTIF` | Tue par nom de processus (hors `kill` propre) | `pkill firefox` |

### Exemples commentés

```bash
$ sleep 300 & echo $!               # lance un sleep en fond, affiche son PID
$ kill $!                           # SIGTERM : arrêt propre du sleep
$ sleep 300 & kill -9 $!            # SIGKILL : arrêt immédiat
$ pgrep -f monscript.sh             # trouve le PID avant de tuer
```

### Pièges

- Ordre recommandé : TERM d'abord, patienter, puis KILL seulement si le processus résiste.
- `kill -9` empêche tout nettoyage : fichiers temporaires orphelins, données non écrites.
- Un PID réutilisé peut tuer le mauvais processus : vérifiez avec `ps -p PID` avant.

---

## `jobs` / `fg` / `bg`

**À quoi ça sert** : gérer les tâches lancées depuis le shell en arrière-plan ou suspendues.

**Comment ça marche** : `&` lance une commande en arrière-plan (`[1] 4321` : numéro de job + PID) ; Ctrl+Z suspend la tâche au premier plan ; `jobs` les liste ; `fg %N` ramène une tâche au premier plan ; `bg %N` reprend une tâche suspendue en arrière-plan. Ce sont des builtins : ils n'existent que dans un shell interactif ou un script.

Syntaxe : `jobs [-l]` — `fg [%JOB]` — `bg [%JOB]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) (jobs) | Liste les tâches du shell | `jobs` |
| `-l` (jobs) | Ajoute les PID | `jobs -l` |
| `%N` | Cible la tâche N | `fg %1` |
| `%chaîne` | Tâche dont la commande commence par `chaîne` | `fg %sleep` |
| (aucun) (fg/bg) | Tâche courante (marquée `+`) | `fg` |

### Exemples commentés

```bash
$ sleep 60 &                  # lance en arrière-plan : [1] 12345
$ jobs -l                     # [1]+  12345 En cours  sleep 60
$ sleep 100                   # Ctrl+Z ici : la tâche est suspendue
$ bg %2                       # reprend la tâche suspendue en arrière-plan
$ fg %1                       # ramène la tâche 1 au premier plan
```

### Pièges

- Une tâche en arrière-plan qui veut lire le clavier est **suspendue** automatiquement (SIGTTIN).
- Les jobs meurent avec le shell qui les a lancés (sauf `nohup`/`disown` ou gestionnaire de session).
- Ctrl+Z ne tue pas : la tâche est suspendue (`T` dans `ps`), il faut `bg`/`fg` ou `kill`.

---

## `nohup` et `&`

**À quoi ça sert** : lancer un processus qui survit à la fermeture du terminal (`nohup`), éventuellement en arrière-plan (`&`).

**Comment ça marche** : `nohup cmd` ignore le signal SIGHUP envoyé à la fermeture du terminal et redirige la sortie vers `nohup.out`. Combiné à `&`, le processus tourne en fond et survit à la déconnexion. Pour détacher aussi stderr : `nohup cmd > f.log 2>&1 &`.

Syntaxe : `nohup COMMANDE [ARGS] &`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `&` | Lance en arrière-plan, rend la main immédiatement | `sleep 100 &` |
| `nohup` | Ignore SIGHUP : survit à la fermeture du terminal | `nohup ./batch.sh &` |
| `> f.log 2>&1` | Redirige sortie ET erreurs vers un log | `nohup cmd > run.log 2>&1 &` |
| `disown` | Détache un job déjà lancé du shell courant | `sleep 100 & disown` |
| `setsid` | Nouvelle session : détachement plus radical | `setsid cmd &` |

### Exemples commentés

```bash
$ nohup sleep 300 > /dev/null 2>&1 &     # tournera même si on ferme le terminal
$ echo $!                                 # PID du processus détaché
$ jobs                                    # il apparaît comme job du shell
```

### Pièges

- Sans redirection, `nohup` crée `nohup.out` dans le répertoire courant : pollution garantie.
- Sur un serveur, préférez `tmux`/`screen` ou un vrai service systemd : on peut s'y rattacher et suivre le job.
- `&` seul ne protège pas du SIGHUP : fermer le terminal tue la tâche, sauf `nohup`/`disown`.

---

## `time`

**À quoi ça sert** : mesurer la durée d'exécution d'une commande (réel, utilisateur, système).

**Comment ça marche** : `time cmd` exécute `cmd` puis affiche sur stderr : `real` (temps total mur), `user` (CPU en mode utilisateur), `sys` (CPU noyau). En bash, `time` est un mot-clé capable de mesurer un pipeline entier. Code de sortie = celui de la commande mesurée.

Syntaxe : `time COMMANDE`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Mesure real/user/sys | `time sleep 1` |
| `TIMEFORMAT` | Variable de format de sortie personnalisé | `TIMEFORMAT=%R; time cmd` |
| `/usr/bin/time -v` | Binaire GNU, avec stats détaillées (mémoire max...) | `/usr/bin/time -v cmd` |

### Exemples commentés

```bash
$ time sleep 1                     # real ≈ 1s, user/sys ≈ 0
$ time tar -czf /tmp/a.tar.gz .    # mesure une vraie commande
$ TIMEFORMAT='total: %R s'; time sleep 0.5    # sortie personnalisée
```

### Pièges

- Ne pas confondre `time` (builtin bash) et `/usr/bin/time` : les options comme `-v` n'existent que pour le binaire.
- `real` peut être très supérieur à `user+sys` : le processus attendait des I/O ou dormait.
- La mesure inclut le temps de démarrage de la commande : pour du benchmark fin, répétez plusieurs fois.

---

## `df`

**À quoi ça sert** : afficher l'espace disque utilisé et libre par système de fichiers.

**Comment ça marche** : `df` interroge le noyau sur chaque montage : taille, utilisé, disponible, point de montage. Sans argument, tous les montages ; avec un chemin, le système de fichiers qui le contient. Code 0 en succès.

Syntaxe : `df [OPTIONS] [CHEMIN...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-h` | Tailles lisibles (Go, Mo) | `df -h` |
| `-T` | Affiche le type de système de fichiers | `df -Th` |
| `-i` | Compte les inœuds au lieu des octets | `df -i` |
| `CHEMIN` | Seulement le FS contenant ce chemin | `df -h /home` |
| `-x TYPE` | Exclut un type (tmpfs...) | `df -h -x tmpfs` |

### Exemples commentés

```bash
$ df -h                       # espace disque de tous les montages, lisible
$ df -h /tmp                  # espace du système de fichiers de /tmp
$ df -i /                     # inœuds libres (problème de "trop de petits fichiers")
```

### Pièges

- Un disque « plein » avec de l'espace libre = inœuds épuisés : vérifiez `df -i`.
- `df` compte l'espace **réservé** (souvent 5 % pour root) : `du` et `df` divergent sur les FS très remplis.
- `tmpfs` et autres FS virtuels remplissent la sortie : filtrez avec `-x tmpfs` ou `grep -v tmpfs`.

---

## `du`

**À quoi ça sert** : mesurer la taille réellement occupée par des répertoires et fichiers.

**Comment ça marche** : `du` parcourt l'arborescence et additionne les tailles sur disque (blocs alloués, pas la taille logique). `du -sh RÉP` donne un total lisible par répertoire. Sur de gros arbres, la commande prend du temps. Code 0 si tout a été lu.

Syntaxe : `du [OPTIONS] [CHEMIN...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-s` | Un seul total par argument | `du -sh /var/log` |
| `-h` | Tailles lisibles (Ko, Mo, Go) | `du -h` |
| `--max-depth=1` | Détail d'un niveau seulement | `du -h --max-depth=1 /var` |
| `-a` | Fichiers aussi, pas que les répertoires | `du -ah` |
| `--exclude=MOTIF` | Ignore un motif | `du -sh --exclude='*.iso' .` |

### Exemples commentés

```bash
$ du -sh /tmp                       # taille totale de /tmp
$ du -h --max-depth=1 . | sort -h   # les sous-répertoires, du plus petit au plus gros
$ du -sh * | sort -h                # ce qui prend de la place dans le répertoire courant
```

### Pièges

- `du` et `ls -l` diffèrent : `du` compte les blocs alloués (un fichier de 1 octet occupe 4 Ko).
- Les liens physiques sont comptés une seule fois ; les liens symboliques presque pas.
- Sur des répertoires système, `du` peut signaler des erreurs de droits : ajoutez `2>/dev/null` pour épurer.

---

## `free`

**À quoi ça sert** : afficher la mémoire vive et le swap utilisés et disponibles.

**Comment ça marche** : `free` lit `/proc/meminfo` et présente total/utilisé/libre par ligne (`Mem`, `Swap`). La colonne à lire est **available** : c'est ce que le système peut encore allouer sans.swap-out. Code 0 en succès.

Syntaxe : `free [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-h` | Tailles lisibles (Go, Mo) | `free -h` |
| `-m` / `-g` | En Mo / Go | `free -m` |
| `-s N` | Rafraîchit toutes les N secondes | `free -s 2` |
| `-c N` | N affichages puis arrêt | `free -h -c 3` |
| `-t` | Ajoute une ligne total RAM+swap | `free -h -t` |

### Exemples commentés

```bash
$ free -h               # mémoire totale, utilisée, libre, disponible, swap
$ free -h -s 2 -c 5     # 5 mesures espacées de 2 secondes
```

### Pièges

- La colonne `free` est toujours faible sur Linux : le noyau utilise la RAM pour le cache. Lisez `available`.
- `free` n'existe pas tel quel sur macOS (BSD) : utilisez `vm_stat` ou `top`.
- Un swap très utilisé avec beaucoup de RAM libre peut indiquer une config de swappiness atypique, pas forcément un manque de mémoire.

---

## `uname`

**À quoi ça sert** : afficher les informations du noyau et du système.

**Comment ça marche** : `uname` sans option affiche le nom du noyau (`Linux`, `Darwin` pour macOS) ; `-a` donne tout : nom, hostname, version de noyau, architecture. Pour la **distribution**, préférez lire `/etc/os-release` ou `lsb_release -a`. Code 0 en succès.

Syntaxe : `uname [OPTIONS]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Nom du noyau | `uname` |
| `-a` | Toutes les infos sur une ligne | `uname -a` |
| `-r` | Version du noyau | `uname -r` |
| `-m` | Architecture (x86_64, arm64) | `uname -m` |
| `-s` | Nom du système (Linux, Darwin) | `uname -s` |
| `-n` | Nom d'hôte | `uname -n` |

### Exemples commentés

```bash
$ uname -s                     # Linux ou Darwin
$ uname -r                     # ex. 6.5.0-14-generic
$ uname -m                     # x86_64 ou arm64 : utile pour télécharger un binaire
$ cat /etc/os-release          # la vraie distribution (Ubuntu 22.04...)
```

### Pièges

- `uname` dit le **noyau**, pas la distribution : « Linux » ne dit pas Debian, Ubuntu ou Fedora.
- Sur WSL, `uname -r` contient `microsoft` : détection pratique de l'environnement.
- `Darwin` = macOS ; ne testez pas `uname -s` contre « mac », ça n'existe pas.
