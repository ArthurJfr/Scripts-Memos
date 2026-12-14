# 02 — Manipulation des fichiers

Fichier autonome : copier, déplacer, supprimer, lier, protéger et archiver des fichiers.

## `cp`

**À quoi ça sert** : copier des fichiers ou des répertoires.

**Comment ça marche** : `cp SOURCE DEST` copie un fichier (écrase DEST sans demander) ; avec plusieurs sources, DEST doit être un répertoire. Pour copier un répertoire, `-r` est obligatoire. Code 0 si tout a été copié.

Syntaxe : `cp [OPTIONS] SOURCE... DEST`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-r` | Récursif : copie un répertoire et son contenu | `cp -r src/ backup/` |
| `-i` | Demande avant d'écraser un fichier existant | `cp -i a.txt /tmp/` |
| `-n` | N'écrase jamais un fichier existant | `cp -n config /tmp/` |
| `-u` | Ne copie que si la source est plus récente (ou absente) | `cp -u *.txt archive/` |
| `-v` | Verbeux : affiche chaque copie | `cp -v a b` |
| `-p` | Préserve permissions, dates, propriétaire | `cp -p ~/.bashrc /tmp/` |
| `-a` | Archive : `-r -p` + liens symboliques, pour sauvegardes | `cp -a projet/ projet.bak/` |

### Exemples commentés

```bash
$ cp rapport.txt rapport.bak.txt       # copie simple dans le même dossier
$ cp -v *.txt /tmp/                    # copie tous les .txt dans /tmp, en verbeux
$ cp -r monprojet/ /tmp/               # copie un répertoire entier
$ cp -a important/ sauvegarde/         # copie fidèle (droits + dates)
```

### Pièges

- `cp` écrase silencieusement : utilisez `-i` ou `-n` pour les fichiers précieux.
- `cp src dest/` vs `cp src dest` : sans `/` final et si `dest` n'existe pas, le fichier est renommé `dest`, pas copié dedans.
- `cp -r src/* dest/` perd les fichiers cachés : préférez `cp -r src/ dest/`.

---

## `mv`

**À quoi ça sert** : déplacer ou renommer des fichiers et répertoires.

**Comment ça marche** : `mv SOURCE DEST` renomme si DEST n'existe pas, ou écrase DEST s'il s'agit d'un fichier existant. Déplacer dans le même système de fichiers est instantané (simple renommage d'inœud). Code 0 en succès.

Syntaxe : `mv [OPTIONS] SOURCE... DEST`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-i` | Demande avant d'écraser | `mv -i a.txt /tmp/` |
| `-n` | N'écrase jamais | `mv -n a.txt /tmp/` |
| `-v` | Verbeux | `mv -v a.txt b.txt` |
| `-u` | Ne déplace que si la source est plus récente | `mv -u *.txt archive/` |
| `-b` | Crée une sauvegarde du fichier écrasé | `mv -b a.txt b.txt` |

### Exemples commentés

```bash
$ mv brouillon.txt final.txt            # renomme dans le même dossier
$ mv -v *.log /tmp/logs/                # déplace tous les .log, en verbeux
$ mv dossier /tmp/                      # déplace tout un répertoire
$ mv -n notes.txt /tmp/                 # ne fait rien si /tmp/notes.txt existe déjà
```

### Pièges

- Même danger que `cp` : `mv` écrase sans avertissement par défaut.
- `mv dossier cible_inexistante` **renomme** le dossier en `cible_inexistante` au lieu d'y entrer.
- Pas d'option `-r` : `mv` déplace les répertoires récursivement par nature.

---

## `rm`

**À quoi ça sert** : supprimer des fichiers et répertoires. **Commande destructive : à manipuler avec précaution.**

**Comment ça marche** : `rm` supprime les liens vers les fichiers (les données disparaissent quand le dernier lien tombe) ; il n'y a **pas de corbeille**. `rm` refuse par défaut de supprimer un répertoire : il faut `-r`. Code 0 si tout est supprimé.

⚠️ Les exemples ci-dessous ne ciblent que des fichiers de test créés exprès dans `/tmp`. Ne **jamais** lancer `rm -rf` avec une variable potentiellement vide : voir `09-pieges.md`.

Syntaxe : `rm [OPTIONS] FICHIER...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-r` | Récursif : supprime répertoires et contenu | `rm -r /tmp/vieuxprojet` |
| `-f` | Force : ignore fichiers inexistants, ne demande rien | `rm -f /tmp/vide.txt` |
| `-i` | Demande confirmation pour chaque fichier | `rm -i /tmp/a.txt` |
| `-v` | Verbeux : affiche chaque suppression | `rm -v /tmp/a.txt` |
| `-d` | Supprime un répertoire vide seulement | `rm -d /tmp/dossier_vide` |

### Exemples commentés

```bash
$ mkdir -p /tmp/rmtest && touch /tmp/rmtest/a.txt   # prépare des fichiers de test
$ rm /tmp/rmtest/a.txt                               # supprime un fichier précis
$ rm -v /tmp/rmtest/*.tmp 2>/dev/null                # supprime les .tmp, verbeux
$ rm -ri /tmp/rmtest                                 # supprime le dossier, avec confirmation
```

### Pièges

- `rm -rf $VAR/` avec `VAR` vide devient `rm -rf /` selon le shell : toujours protéger (`"${VAR:?}"`) et vérifier le chemin.
- Pas de corbeille ni d'annulation : une fois parti, c'est parti.
- `rm -rf *` dans le mauvais répertoire est une faute classique : faites toujours `pwd` avant.

---

## `touch`

**À quoi ça sert** : créer un fichier vide, ou mettre à jour les dates d'un fichier existant.

**Comment ça marche** : `touch FICHIER` crée le fichier s'il n'existe pas (vide), sinon met à jour sa date de modification à maintenant (code 0). C'est l'usage standard pour créer des fichiers vides en script.

Syntaxe : `touch [OPTIONS] FICHIER...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Crée ou met à jour la date de modification | `touch note.txt` |
| `-c` | Ne crée pas le fichier s'il n'existe pas | `touch -c note.txt` |
| `-a` | Ne modifie que la date d'accès | `touch -a note.txt` |
| `-m` | Ne modifie que la date de modification | `touch -m note.txt` |
| `-d CHAÎNE` | Fixe une date précise | `touch -d "2024-01-15 10:00" note.txt` |

### Exemples commentés

```bash
$ touch /tmp/nouveau.txt          # crée un fichier vide
$ touch /tmp/nouveau.txt          # 2e fois : ne le vide pas, met juste à jour la date
$ touch -c /tmp/inexistant.txt    # n'existe pas -> rien ne se passe, code 0
$ touch -d "2024-06-01" /tmp/nouveau.txt   # fixe la date au 1er juin 2024
```

### Pièges

- `touch` ne **vide** pas un fichier existant (pour ça : `> fichier`).
- `touch` ne crée pas les répertoires parents : `touch a/b.txt` échoue si `a/` n'existe pas (précédé de `mkdir -p a`).

---

## `ln`

**À quoi ça sert** : créer des liens physiques (hard links) ou symboliques (symlinks) vers des fichiers.

**Comment ça marche** : sans option, `ln` crée un lien physique : un second nom pointant vers les mêmes données (même inœud). Avec `-s`, `ln` crée un lien symbolique : un petit fichier qui contient un chemin vers la cible. Code 0 en succès, 1 si la cible du lien existe déjà.

Syntaxe : `ln [OPTIONS] CIBLE [NOM_LIEN]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-s` | Crée un lien symbolique (le cas le plus courant) | `ln -s /opt/app latest` |
| `-f` | Écrase le lien existant | `ln -sf app-v2 latest` |
| `-n` | Traite un lien vers un répertoire comme un fichier | `ln -sfn v2 current` |
| `-v` | Verbeux | `ln -sv /tmp cible` |

### Exemples commentés

```bash
$ echo contenu > /tmp/original.txt        # fichier de test
$ ln -s /tmp/original.txt /tmp/lien.txt   # crée un symlink
$ cat /tmp/lien.txt                       # affiche "contenu" : lit la cible
$ ln -sf /tmp/autre.txt /tmp/lien.txt     # fait pointer le symlink ailleurs
```

### Pièges

- Les liens symboliques relatifs sont résolus **depuis l'emplacement du lien**, pas depuis votre répertoire courant.
- Un lien physique ne peut pas pointer vers un autre système de fichiers ni vers un répertoire.
- Supprimer la cible laisse un symlink cassé : `ls -L` ou `readlink -f` pour le détecter.

---

## `chmod`

**À quoi ça sert** : modifier les permissions d'accès (lecture/écriture/exécution) des fichiers.

**Comment ça marche** : les permissions s'expriment en octal (chaque chiffre = propriétaire, groupe, autres ; 4=lire, 2=écrire, 1=exécuter, on additionne) ou symboliquement (`u/g/o/a` + `+/-/=` + `rwx`). Code 0 si tout a été modifié.

Syntaxe : `chmod [OPTIONS] MODE FICHIER...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `755` (octal) | Propriétaire tout, groupe/autres lire+exécuter | `chmod 755 script.sh` |
| `644` (octal) | Propriétaire lire+écrire, autres lire | `chmod 644 doc.txt` |
| `+x` | Ajoute l'exécution (à tous) | `chmod +x script.sh` |
| `u+x` | Ajoute l'exécution au propriétaire seul | `chmod u+x script.sh` |
| `-R` | Récursif | `chmod -R go-rwx prive/` |
| `go-w` | Retire l'écriture au groupe et aux autres | `chmod go-w doc.txt` |

### Exemples commentés

```bash
$ echo 'echo ok' > /tmp/script.sh     # crée un script de test
$ chmod 755 /tmp/script.sh            # exécutable par tout le monde
$ /tmp/script.sh                      # affiche "ok"
$ chmod 600 /tmp/script.sh            # lecture/écriture propriétaire seulement
```

### Pièges

- `chmod +x` sur un fichier non exécutable ne suffit pas si le shebang (`#!/bin/bash`) manque ou est faux.
- `chmod -R 777` est presque toujours une erreur : donne l'écriture à tout le monde partout.
- Sur macOS, les ACL (`+` affiché par `ls -l`) complètent l'octal classique.

---

## `chown`

**À quoi ça sert** : changer le propriétaire et/ou le groupe d'un fichier.

**Comment ça marche** : `chown USER:GROUP FICHIER` transfère la propriété ; changer le propriétaire nécessite en général les droits root (`sudo`). `chgrp` ne change que le groupe. Code 0 en succès.

Syntaxe : `chown [OPTIONS] UTILISATEUR[:GROUPE] FICHIER...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `user` | Change le propriétaire | `sudo chown alice f.txt` |
| `user:group` | Change propriétaire + groupe | `sudo chown alice:dev f.txt` |
| `:group` | Change le groupe seulement (équivaut à `chgrp`) | `sudo chown :dev f.txt` |
| `-R` | Récursif | `sudo chown -R alice www/` |
| `-v` | Verbeux | `sudo chown -v alice f.txt` |

### Exemples commentés

```bash
$ touch /tmp/f.txt                    # fichier de test
$ sudo chown "$USER" /tmp/f.txt       # s'approprie le fichier
$ ls -l /tmp/f.txt                    # vérifie le propriétaire
```

### Pièges

- Sans `sudo`, `chown` échoue avec `Operation not permitted` (sauf pour le groupe, si vous en êtes membre).
- `chown -R` récursif sur le mauvais répertoire (`/`, `/usr`) casse le système : vérifiez le chemin deux fois.
- Les noms d'utilisateur et de groupe sont séparés par `:`, pas par `.` (ancienne syntaxe source d'erreurs).

---

## `stat`

**À quoi ça sert** : afficher les métadonnées détaillées d'un fichier (taille, dates, permissions, inœud).

**Comment ça marche** : `stat` lit les métadonnées du système de fichiers et les affiche ; avec `-c`, on choisit un format personnalisé (ex. `%s` = taille, `%y` = date de modification). Idéal en script pour obtenir une seule info proprement. Code 0 si le fichier existe.

Syntaxe : `stat [OPTIONS] FICHIER...`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Affiche toutes les métadonnées | `stat note.txt` |
| `-c '%s'` | Format personnalisé : taille en octets | `stat -c %s note.txt` |
| `-c '%y'` | Date de modification lisible | `stat -c %y note.txt` |
| `-c '%a'` | Permissions en octal | `stat -c %a note.txt` |
| `-f` | Informations sur le système de fichiers | `stat -f .` |
| `-L` | Suit les liens symboliques | `stat -L lien` |

### Exemples commentés

```bash
$ stat /tmp/original.txt              # toutes les métadonnées
$ stat -c '%s octets : %n' /tmp/original.txt   # taille + nom personnalisés
$ stat -c %Y /tmp/original.txt        # date de modification en epoch (scriptable)
```

### Pièges

- macOS (BSD) utilise `-f` pour le format personnalisé (`stat -f '%z'`), pas `-c` : syntaxe non portable, à tester selon l'OS.
- Les dates affichées sont dans le fuseau local : pour comparer, préférez `%Y` (epoch).

---

## `tar`

**À quoi ça sert** : regrouper des fichiers dans une archive (tar) et les en extraire, avec compression optionnelle.

**Comment ça marche** : `tar` lit une liste d'options où la première lettre donne l'action : `c` (créer), `x` (extraire), `t` (lister), puis `f` désigne le fichier archive. `z` ajoute la compression gzip, `j` bzip2. Code 0 si l'opération complète a réussi.

Syntaxe : `tar [OPTIONS] -f ARCHIVE [FICHIERS...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-c` | Crée une archive | `tar -cf a.tar dossier/` |
| `-x` | Extrait une archive | `tar -xf a.tar` |
| `-t` | Liste le contenu sans extraire | `tar -tf a.tar` |
| `-f ARCHIVE` | Nom du fichier archive (presque toujours requis) | `tar -cf a.tar .` |
| `-z` | Compression/décompression gzip (.tar.gz) | `tar -czf a.tar.gz dossier/` |
| `-v` | Verbeux : liste les fichiers traités | `tar -czvf a.tar.gz dossier/` |
| `-C RÉP` | Change de répertoire avant l'opération | `tar -xf a.tar -C /tmp` |
| `--exclude=M` | Exclut un motif | `tar --exclude='*.log' -czf a.tgz .` |

### Exemples commentés

```bash
$ tar -czf /tmp/projet.tar.gz projet/      # crée une archive compressée de projet/
$ tar -tzf /tmp/projet.tar.gz              # liste le contenu sans extraire
$ mkdir -p /tmp/extrait && tar -xzf /tmp/projet.tar.gz -C /tmp/extrait   # extrait ailleurs
```

### Pièges

- Toujours `tar -t` avant d'extraire une archive inconnue : elle peut contenir des chemins absolus qui écrasent.
- L'ordre des options compte : `-f` doit précéder immédiatement le nom d'archive (`tar -fz a.tar` est faux).
- `.tar.gz` se décompresse avec `-z`, `.tar.bz2` avec `-j`, `.tar.xz` avec `-J` ; `tar` moderne devine souvent seul.

---

## `zip` / `unzip`

**À quoi ça sert** : créer (zip) et extraire (unzip) des archives ZIP, format universel.

**Comment ça marche** : `zip ARCHIVE FICHIERS...` crée ou **met à jour** l'archive (elle doit exister si on passe par `zip` seul, d'où l'usage de `-r` sur un répertoire existant ou `zip -r` qui la crée). `unzip` extrait sans détruire l'archive. Code 0 en succès.

Syntaxe : `zip [OPTIONS] ARCHIVE [FICHIERS...]` — `unzip [OPTIONS] ARCHIVE`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-r` | Récursif : ajoute les répertoires entiers | `zip -r a.zip dossier/` |
| `-e` | Chiffre l'archive (mot de passe demandé) | `zip -re a.zip dossier/` |
| `-9` | Compression maximale | `zip -9r a.zip dossier/` |
| `-u` | Met à jour les fichiers modifiés | `zip -u a.zip f.txt` |
| (unzip) `-l` | Liste le contenu | `unzip -l a.zip` |
| (unzip) `-d RÉP` | Extrait dans un répertoire | `unzip a.zip -d /tmp/x` |
| (unzip) `-n` | N'écrase pas les fichiers existants | `unzip -n a.zip` |

### Exemples commentés

```bash
$ zip -r /tmp/projet.zip projet/          # archive compressée de projet/
$ unzip -l /tmp/projet.zip                # liste le contenu
$ unzip /tmp/projet.zip -d /tmp/extrait_zip   # extrait dans /tmp/extrait_zip
```

### Pièges

- `zip` n'est pas toujours installé : `sudo apt install zip unzip`, `brew install zip`.
- Contrairement à `tar`, `zip` réajoute : relancer `zip a.zip f.txt` ajoute/remplace `f.txt` dans l'archive existante.
- Les noms de fichiers avec accents peuvent mal se relire sous Windows (encodages différents).
