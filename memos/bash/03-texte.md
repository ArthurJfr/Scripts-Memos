# 03 — Traitement de texte

Fichier autonome : afficher, chercher, filtrer et transformer du texte dans le terminal. Tous les exemples s'enchaînent : créez d'abord le fichier de test

```bash
$ printf "banane\npomme\nbanane\nkiwi\nCerise\n" > /tmp/fruits.txt
```

## `cat`

**À quoi ça sert** : afficher le contenu d'un fichier (ou le concaténer) sur la sortie standard.

**Comment ça marche** : `cat` lit chaque fichier donné (ou l'entrée standard si aucun) et l'écrit tel quel sur la sortie. Code 0 en succès, 1 si un fichier est introuvable.

Syntaxe : `cat [OPTIONS] [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Affiche le(s) fichier(s) | `cat /tmp/fruits.txt` |
| `-n` | Numérote toutes les lignes | `cat -n /tmp/fruits.txt` |
| `-b` | Numérote seulement les lignes non vides | `cat -b fichier` |
| `-A` | Montre les caractères invisibles (fins de ligne, tabulations) | `cat -A fichier` |
| `-s` | Compresse les lignes vides consécutives | `cat -s fichier` |

### Exemples commentés

```bash
$ cat /tmp/fruits.txt              # affiche les 5 lignes
$ cat /tmp/fruits.txt /tmp/autre.txt 2>/dev/null   # concatène (l'autre est ignoré s'il manque)
$ cat < /tmp/fruits.txt | wc -l    # redirige un fichier dans un tube : compte 5 lignes
```

### Pièges

- `cat fichier | grep x` est redondant : `grep x fichier` suffit (voir `09-pieges.md`).
- Pour lire un gros fichier de façon interactive, utilisez `less`, pas `cat`.
- `cat` affiche tout d'un coup : un fichier binaire déborde le terminal de caractères illisibles.

---

## `less`

**À quoi ça sert** : lire un fichier page par page, avec recherche et navigation.

**Comment ça marche** : `less` affiche le fichier écran par écran et permet de naviguer (flèches, Espace, `/mot` pour chercher, `q` pour quitter). Il charge au fur et à mesure : il ouvre instantanément des fichiers énormes. C'est un pager interactif, pas une commande qui se termine seule.

Syntaxe : `less [OPTIONS] [FICHIER]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `+F` | Mode « suivi » comme `tail -f` (Ctrl+C pour arrêter) | `less +f app.log` |
| `-N` | Affiche les numéros de lignes | `less -N script.sh` |
| `-i` | Recherche insensible à la casse | `less -i fichier` |
| `-S` | Coupe les longues lignes au lieu de les replier | `less -S data.csv` |
| `-R` | Interprète les couleurs ANSI | `less -R sortie_coloree` |

Touches de navigation (dans le pager) : `Espace`=page suivante, `b`=page précédente, `/mot`=chercher, `n`=occurrence suivante, `g`/`G`=début/fin, `q`=quitter.

### Exemples commentés

```bash
$ less /tmp/fruits.txt            # ouvre le fichier, q pour sortir
$ grep -r TODO . | less           # parcoure confortablement les résultats d'un grep
$ man ls                          # la commande man utilise less en interne
```

### Pièges

- Dans un script non interactif, `less` se comporte bizarrement sans terminal : réservez-le à l'usage humain.
- `q` est obligatoire pour sortir, sinon on reste bloqué dans le pager (Ctrl+C ne quitte pas toujours).
- Sur certains systèmes anciens, `more` est le pager de secours, moins puissant.

---

## `head`

**À quoi ça sert** : afficher les premières lignes (ou octets) d'un fichier ou d'un flux.

**Comment ça marche** : `head` copie les 10 premières lignes par défaut (ou les N lignes avec `-n N`, ou N octets avec `-c N`) puis s'arrête. Code 0 en succès.

Syntaxe : `head [OPTIONS] [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-n N` | Nombre de lignes à afficher | `head -n 5 /tmp/fruits.txt` |
| `-N` | Raccourci équivalent à `-n N` | `head -3 /tmp/fruits.txt` |
| `-c N` | Nombre d'octets à afficher | `head -c 100 fichier` |
| `-q` | Ne met pas d'en-tête quand plusieurs fichiers | `head -q a.txt b.txt` |

### Exemples commentés

```bash
$ head /tmp/fruits.txt            # les 10 premières lignes (ici les 5, fichier court)
$ head -n 2 /tmp/fruits.txt       # les 2 premières lignes : banane, pomme
$ ls -t | head                    # les 10 entrées les plus récentes du répertoire
```

### Pièges

- `head -5` (sans `n`) marche sur GNU/Linux mais la forme portable est `head -n 5`.
- Dans un tube, quand `head` s'arrête, la commande amont reçoit un `SIGPIPE` (c'est voulu, mais certains outils affichent une erreur).

---

## `tail`

**À quoi ça sert** : afficher les dernières lignes d'un fichier, ou suivre un fichier en continu.

**Comment ça marche** : `tail` copie les 10 dernières lignes par défaut. Avec `-f` (follow), il ne se termine pas : il affiche les nouvelles lignes au fil de leur écriture (idéal pour les logs). Interrompre `-f` se fait avec Ctrl+C.

Syntaxe : `tail [OPTIONS] [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-n N` | Nombre de lignes finales | `tail -n 5 /tmp/fruits.txt` |
| `-f` | Suit le fichier en temps réel | `tail -f /var/log/syslog` |
| `-F` | Comme `-f`, mais retente si le fichier est recréé (rotation de logs) | `tail -F app.log` |
| `-c N` | N derniers octets | `tail -c 500 fichier` |
| `-n +N` | À partir de la ligne N jusqu'à la fin | `tail -n +2 fichier` |

### Exemples commentés

```bash
$ tail -n 2 /tmp/fruits.txt       # les 2 dernières lignes : kiwi, Cerise
$ tail -n +2 /tmp/fruits.txt      # tout sauf la 1re ligne (saute l'en-tête d'un CSV)
$ tail -f /tmp/fruits.txt         # suit le fichier ; terminez par Ctrl+C
```

### Pièges

- `tail -f` ne se termine jamais seul : dans un script, pensez à `timeout 10 tail -f fichier`.
- `-f` suit le descripteur du fichier : si le log est rotaté, utilisez `-F`.
- `tail -f fichier &` en arrière-plan écrit dans votre terminal jusqu'à ce que vous tuiez le processus.

---

## `grep`

**À quoi ça sert** : chercher des lignes correspondant à un motif (expression régulière) dans des fichiers ou un flux.

**Comment ça marche** : `grep` teste chaque ligne contre le motif et écrit celles qui correspondent. Code de sortie : 0 si au moins une correspondance, 1 si aucune, 2 en cas d'erreur — exploitable dans un `if`.

Syntaxe : `grep [OPTIONS] MOTIF [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-i` | Insensible à la casse | `grep -i pomme /tmp/fruits.txt` |
| `-v` | Inverse : les lignes qui ne correspondent PAS | `grep -v banane /tmp/fruits.txt` |
| `-r` | Récursif dans les répertoires | `grep -r TODO .` |
| `-n` | Affiche les numéros de lignes | `grep -n kiwi /tmp/fruits.txt` |
| `-E` | Expressions régulières étendues (ou `egrep`) | `grep -E '^p|ki' fichier` |
| `-c` | Compte les lignes correspondantes | `grep -c banane /tmp/fruits.txt` |
| `-l` | Liste juste les noms de fichiers qui correspondent | `grep -l TODO *.sh` |
| `-A/-B/-C N` | Affiche N lignes après/avant/autour | `grep -C 2 kiwi fichier` |

### Exemples commentés

```bash
$ grep banane /tmp/fruits.txt         # affiche les lignes contenant "banane"
$ grep -i -n cerise /tmp/fruits.txt   # insensible à la casse, avec numéro : ligne 5
$ grep -c . /tmp/fruits.txt           # compte les lignes non vides
$ grep -q banane /tmp/fruits.txt && echo trouvé   # -q : silencieux, juste le code
```

### Pièges

- Toujours quotter le motif : `grep "Erreur 404"`, sinon les espaces coupent en deux arguments.
- Pour chercher un littéral contenant `.` ou `*`, utilisez `-F` (chaîne fixe) : `grep -F "a.b"`.
- Code de sortie 1 = « pas trouvé » n'est pas une erreur shell : avec `set -e`, un `grep` sans résultat arrête le script.

---

## `sed`

**À quoi ça sert** : éditer un flux de texte par commandes : remplacer, supprimer, insérer des lignes.

**Comment ça marche** : `sed` lit ligne par ligne, applique le script d'édition demandé et écrit le résultat. Par défaut il écrit sur la sortie standard sans modifier le fichier ; `-i` modifie le fichier en place. La commande la plus utilisée est la substitution `s/motif/remplacement/drapeaux`.

Syntaxe : `sed [OPTIONS] 'COMMANDES' [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `s/a/b/` | Remplace la 1re occurrence `a` par `b` par ligne | `sed 's/banane/POMME/' f` |
| `s/a/b/g` | `g` : remplace toutes les occurrences de la ligne | `sed 's/o/0/g' f` |
| `-i` | Modifie le fichier en place | `sed -i 's/a/b/' f` |
| `-n` + `p` | Mode silencieux + imprimer : extrait des lignes | `sed -n '2p' f` |
| `/motif/d` | Supprime les lignes correspondantes | `sed '/kiwi/d' f` |
| `'2,5d'` | Supprime les lignes 2 à 5 | `sed '1d' f` |

### Exemples commentés

```bash
$ sed 's/banane/BANANE/' /tmp/fruits.txt   # affiche avec la 1re occurrence remplacée
$ sed 's/banane/BANANE/g' /tmp/fruits.txt  # toutes les occurrences
$ sed -n '2p' /tmp/fruits.txt              # n'affiche que la ligne 2 : pomme
$ sed '/Cerise/d' /tmp/fruits.txt          # supprime les lignes contenant Cerise
```

### Pièges

- `sed -i` diffère entre GNU/Linux (`sed -i 's/a/b/' f`) et macOS (`sed -i '' 's/a/b/' f`) : voir `09-pieges.md`.
- Le délimiteur `/` peut être changé : `sed 's|/usr/bin|/opt/bin|'` évite d'échapper les slashes.
- Sans `-i`, `sed` n'écrit jamais dans le fichier : croire le contraire est une erreur fréquente.

---

## `awk`

**À quoi ça sert** : traiter du texte champ par champ : extraire des colonnes, calculer, filtrer.

**Comment ça marche** : `awk` découpe chaque ligne en champs (`$1`, `$2`, … `$NF` = dernier), exécute un programme `MOTIF { ACTION }` par ligne et peut tenir des totaux entre les lignes. `NR` = numéro de ligne, `NF` = nombre de champs, `-F` fixe le séparateur. Code 0 en général.

Syntaxe : `awk [OPTIONS] 'PROGRAMME' [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `'{print $1}'` | Affiche le 1er champ de chaque ligne | `awk '{print $1}' f` |
| `-F';'` | Séparateur de champs personnalisé | `awk -F';' '{print $2}' f` |
| `'/motif/'` | Ne traite que les lignes correspondantes | `awk '/banane/' f` |
| `$3 > 10` | Condition sur un champ numérique | `awk '$3 > 10' f` |
| `END{...}` | Bloc exécuté après la dernière ligne | `awk 'END{print NR}' f` |
| `-v VAR=x` | Passe une variable shell à awk | `awk -v seuil=5 '$1>seuil' f` |

### Exemples commentés

```bash
$ awk '{print $1}' /tmp/fruits.txt          # 1re colonne de chaque ligne
$ awk 'END{print NR" lignes"}' /tmp/fruits.txt   # compte les lignes : 5 lignes
$ printf "a;1\nb;2\n" | awk -F';' '{s+=$2} END{print s}'   # somme des 2e champs : 3
```

### Pièges

- Le programme awk est entre **simples quotes** : avec des doubles, le shell développerait `$1` avant awk.
- `awk '{print $1}'` découpe sur les espaces par défaut : pour un CSV, toujours préciser `-F';'`.
- macOS embarque BSD awk : la plupart des usages simples sont identiques, les extensions GNU (`gensub`) non.

---

## `cut`

**À quoi ça sert** : extraire des colonnes de lignes, par délimiteur ou par position d'octets.

**Comment ça marche** : `cut` lit chaque ligne et n'imprime que les champs sélectionnés (`-d` fixe le délimiteur, un seul caractère). Plus simple qu'awk pour l'extraction pure, mais sans calcul. Code 0 en succès.

Syntaxe : `cut [OPTIONS] [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-d C` | Délimiteur de champs (1 seul caractère) | `cut -d';' -f2 f` |
| `-f LISTE` | Champs à afficher (`1`, `1,3`, `2-4`) | `cut -d, -f1,3 f` |
| `-c LISTE` | Caractères par position | `cut -c1-3 f` |
| `--complement` | Inverse la sélection | `cut -d, -f2 --complement f` |

### Exemples commentés

```bash
$ printf "a;1;x\nb;2;y\n" | cut -d';' -f2     # 2e champ de chaque ligne : 1, 2
$ cut -c1-2 /tmp/fruits.txt                    # les 2 premiers caractères : ba, po...
$ cut -d';' -f1,3 notes.txt 2>/dev/null        # champs 1 et 3 d'un CSV
```

### Pièges

- Si le délimiteur est absent d'une ligne, `cut` affiche la ligne entière : filtrage nécessaire parfois.
- Un seul caractère pour `-d` : pour un multi-séparateur ou du remplacement, passez à `awk` ou `sed`.

---

## `sort`

**À quoi ça sert** : trier les lignes d'un fichier ou d'un flux.

**Comment ça marche** : `sort` trie alphabétiquement par défaut (locale en cours), numériquement avec `-n`, en inversant avec `-r`, et peut dédoublonner avec `-u`. Il écrit sur la sortie standard, sans toucher au fichier. Code 0 en succès.

Syntaxe : `sort [OPTIONS] [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-n` | Tri numérique | `sort -n nombres.txt` |
| `-r` | Ordre inverse | `sort -r f` |
| `-u` | Dédoublonne après tri | `sort -u f` |
| `-k N` | Trie sur le champ N | `sort -k2 -n data.txt` |
| `-t C` | Délimiteur de champs | `sort -t';' -k2 data.csv` |
| `-h` | Tri de tailles lisibles (2K, 1M, 3G) | `du -sh * | sort -h` |
| `-f` | Insensible à la casse | `sort -f f` |

### Exemples commentés

```bash
$ sort /tmp/fruits.txt            # tri alphabétique (Cerise, banane, kiwi, pomme...)
$ sort -u /tmp/fruits.txt         # trié et dédoublonné
$ printf "3\n10\n1\n" | sort -n   # tri numérique : 1, 3, 10 (sans -n : 1, 10, 3)
```

### Pièges

- Sans `-n`, `10` vient avant `2` (tri lexicographique) : piège classique sur des nombres.
- Le tri dépend de la locale (`LC_ALL=C sort` pour un tri strict par octets, reproductible).

---

## `uniq`

**À quoi ça sert** : supprimer (ou compter) les lignes dupliquées **consécutives**.

**Comment ça marche** : `uniq` ne compare que chaque ligne à la précédente : il ne dédoublonne pas un fichier non trié. D'où l'idiome canonique `sort fichier | uniq`. Avec `-c`, il préfixe chaque ligne par son nombre d'occurrences.

Syntaxe : `uniq [OPTIONS] [ENTRÉE [SORTIE]]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Supprime les doublons consécutifs | `sort f | uniq` |
| `-c` | Compte les occurrences | `sort f | uniq -c` |
| `-u` | N'affiche que les lignes uniques (1 seule fois) | `sort f | uniq -u` |
| `-d` | N'affiche que les lignes dupliquées | `sort f | uniq -d` |
| `-i` | Insensible à la casse | `sort f | uniq -i` |

### Exemples commentés

```bash
$ sort /tmp/fruits.txt | uniq            # chaque fruit une seule fois
$ sort /tmp/fruits.txt | uniq -c         # compte : 2 banane, 1 Cerise...
$ sort /tmp/fruits.txt | uniq -d         # seulement les doublons : banane
```

### Pièges

- `uniq` seul sur un fichier non trié laisse des doublons : toujours `sort` avant.
- `uniq -c` pad les compteurs avec des espaces : pour trier ensuite, `sort -rn | sed 's/^ *//'` ou `awk`.

---

## `tr`

**À quoi ça sert** : traduire ou supprimer des caractères, caractère par caractère.

**Comment ça marche** : `tr` lit **l'entrée standard** (pas de fichier en argument !) et remplace chaque caractère du 1er jeu par celui du 2e jeu, ou les supprime avec `-d`. Code 0 en succès.

Syntaxe : `tr [OPTIONS] JEU1 [JEU2]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| (aucun) | Traduit JEU1 vers JEU2 (même taille) | `tr a-z A-Z` |
| `-d` | Supprime les caractères de JEU1 | `tr -d '\r'` |
| `-s` | Compresse les répétitions en un seul | `tr -s ' '` |
| `-c` | Complément de JEU1 | `tr -cd '0-9'` |

### Exemples commentés

```bash
$ echo "bonjour" | tr a-z A-Z            # BONJOUR
$ printf "a  b    c\n" | tr -s ' '       # compresse les espaces : "a b c"
$ printf "abc123\n" | tr -cd '0-9'       # ne garde que les chiffres : 123
$ printf "ligne\r\n" | tr -d '\r'        # supprime les \r (fichiers Windows)
```

### Pièges

- `tr` ne prend pas de nom de fichier : toujours `tr ... < fichier` ou via un tube.
- `-s` et `-d` se combinent : `tr -s '\n'` réduit les lignes vides consécutives.
- Les classes `[:upper:]` `[:lower:]` sont plus sûres pour les accents : `tr '[:lower:]' '[:upper:]'`.

---

## `wc`

**À quoi ça sert** : compter lignes, mots et octets d'un fichier ou d'un flux.

**Comment ça marche** : `wc` affiche par défaut « lignes mots octets » ; chaque option (`-l`, `-w`, `-c`) restreint le comptage. Code 0 en succès.

Syntaxe : `wc [OPTIONS] [FICHIER...]`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-l` | Compte les lignes | `wc -l /tmp/fruits.txt` |
| `-w` | Compte les mots | `wc -w fichier` |
| `-c` | Compte les octets | `wc -c fichier` |
| `-m` | Compte les caractères (multioctets) | `wc -m fichier` |

### Exemples commentés

```bash
$ wc -l /tmp/fruits.txt           # 5 /tmp/fruits.txt
$ wc -l < /tmp/fruits.txt         # 5 : juste le nombre, sans le nom
$ ls | wc -l                      # nombre d'entrées du répertoire
```

### Pièges

- `wc -l fichier` ajoute le nom en sortie : pour un nombre propre en script, redirigez (`wc -l < fichier`).
- Un fichier sans saut de ligne final compte une ligne de moins que ce qu'on voit.

---

## `diff`

**À quoi ça sert** : comparer deux fichiers ligne par ligne et montrer les différences.

**Comment ça marche** : `diff` affiche les lignes à changer (`<` = fichier 1, `>` = fichier 2) ; code 0 si identiques, 1 s'ils diffèrent, 2 en erreur — pratique dans un `if`. `-u` produit le format unifié (celui des patchs).

Syntaxe : `diff [OPTIONS] FICHIER1 FICHIER2`

### Paramètres

| Paramètre | Rôle | Exemple |
|---|---|---|
| `-u` | Format unifié (contexte + `---`/`+++`) | `diff -u a.txt b.txt` |
| `-q` | Juste dire si différents, sans détails | `diff -q a.txt b.txt` |
| `-r` | Récursif : compare deux répertoires | `diff -r src1/ src2/` |
| `-i` | Ignore la casse | `diff -i a.txt b.txt` |
| `-w` | Ignore les différences d'espaces | `diff -w a.txt b.txt` |

### Exemples commentés

```bash
$ printf "a\nb\n" > /tmp/a.txt; printf "a\nc\n" > /tmp/b.txt   # deux fichiers de test
$ diff /tmp/a.txt /tmp/b.txt       # montre que "b" devient "c"
$ diff -q /tmp/a.txt /tmp/b.txt    # juste "Les fichiers ... diffèrent"
$ diff /tmp/a.txt /tmp/b.txt > /dev/null || echo différents   # utilise le code de sortie
```

### Pièges

- L'ordre des arguments compte : `diff a b` dit comment passer de `a` à `b`.
- Pour comparer des arbres complets, `diff -r` ; pour comparer à une version git, préférez `git diff`.
- `diff` n'est pas un outil de fusion : `vimdiff` ou `patch` pour appliquer/éditer.
