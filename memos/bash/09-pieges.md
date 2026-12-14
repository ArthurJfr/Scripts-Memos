# 09 — Pièges classiques de bash

Fichier autonome : les erreurs que tout le monde fait, avec pour chacune le **symptôme**, l'**explication** et la **solution**.

## 1. `rm -rf` avec une variable vide

**Symptôme** : le script efface tout le répertoire courant (ou refuse de partir de `/`) sans erreur apparente.

**Explication** : avec `DIR=""`, la commande `rm -rf "$DIR/"` devient `rm -rf "/"` (ou, sans quotes, `rm -rf /` selon les versions de rm) : la variable vide disparaît et la cible devient la racine.

**Solution** :
- Garde-fou au niveau de la variable : `DIR="${DIR:?DIR non définie}"` arrête le script si vide (voir `04-variables.md`).
- Vérifiez le chemin avant : `[[ "$DIR" == /tmp/* ]] || exit 1`.
- Ajoutez `-v`/`-i` pour un premier passage en mode verbeux ou interactif.
- Alternative sûre : déplacez vers une corbeille (`mv "$DIR" /tmp/corbeille/`) au lieu de supprimer.

```bash
# Sûr :
$ DIR="${1:?usage: $0 <répertoire>}"
$ [[ "$DIR" == /tmp/testrm* ]] || { echo "chemin non autorisé: $DIR" >&2; exit 1; }
$ rm -rf "$DIR"        # ne s'exécute que pour un chemin explicitement autorisé
```

---

## 2. Quoting : espaces et mots découpés

**Symptôme** : `grep Erreur 404 log` dit « no such file or directory: 404 » ; `cp $FICHIER /tmp/` plante dès que le nom contient un espace.

**Explication** : sans quotes, le shell découpe la valeur sur les espaces (word splitting) et développe les globs : `"$F"` devient deux mots `mon fichier.txt` → `mon` et `fichier.txt`.

**Solution** : quotez **toujours** les variables : `"$VAR"`, `"$@"`, `"${arr[@]}"`. Uniquement pour les tests, `[[ ]]` tolère les variables nues, mais gardez l'habitude de quoter.

```bash
$ f="mon rapport.txt"
$ cp "$f" /tmp/            # OK
$ wc -l < "$f"             # OK, pas de découpage
```

---

## 3. `ls | grep` pour itérer sur des fichiers

**Symptôme** : la boucle casse sur « Mes Documents », ou traite `Mes` et `Documents.txt` comme deux fichiers.

**Explication** : la sortie de `ls` est du **texte** pour un humain, pas des noms de fichiers fiables : espaces, retours à la ligne dans les noms, et découpage par le shell en font un carrefour d'erreurs.

**Solution** : utilisez un glob pour le répertoire courant, `find -print0 | xargs -0` ou `find -exec` pour la récursion.

```bash
# FAUX : for f in $(ls *.txt)
$ for f in *.txt; do echo "[$f]"; done                    # fiable, même avec des espaces
$ find . -name '*.txt' -print0 | xargs -0 -I{} echo "{}"  # récursif, noms quelconques
$ find . -name '*.tmp' -exec rm -v {} +                   # suppression directe par find
```

---

## 4. Sous-shell dans un pipe : les variables perdues

**Symptôme** : le compteur reste à 0 après la boucle.

```bash
$ compteur=0
$ cat /tmp/fruits.txt | while read -r l; do compteur=$((compteur+1)); done
$ echo "$compteur"        # 0, pas 5 !
```

**Explication** : chaque commande d'un pipe tourne dans un **sous-shell**, une copie du script : les modifications de variables y restent confinées.

**Solution** : redirigez le fichier dans la boucle (`< fichier`, même shell), ou utilisez un fichier temporaire / un tableau.

```bash
$ compteur=0
$ while read -r l; do compteur=$((compteur+1)); done < /tmp/fruits.txt
$ echo "$compteur"        # 5
```

---

## 5. `sed -i` : macOS vs Linux

**Symptôme** : `sed -i 's/a/b/' f` fonctionne sous Linux, mais sur macOS affiche `sed: 1: "f": extra characters at the end of h command`.

**Explication** : le `sed` BSD de macOS exige un argument d'extension de sauvegarde après `-i` (souvent une chaîne vide `''`), contrairement au GNU sed de Linux.

**Solution** : syntaxe portable par OS, ou script de détection.

```bash
# GNU/Linux :
$ sed -i 's/ancien/nouveau/' /tmp/fruits.txt
# macOS :
$ sed -i '' 's/ancien/nouveau/' /tmp/fruits.txt
# Portable :
$ if sed --version >/dev/null 2>&1; then SED_I=(-i); else SED_I=(-i ''); fi
$ sed "${SED_I[@]}" 's/banane/BANANE/' /tmp/fruits.txt
```

---

## 6. Noms de fichiers avec saut de ligne ou tiret initial

**Symptôme** : `-fichier.txt` est interprété comme une option ; `echo "$f" | cmd` confond deux fichiers.

**Explication** : les commandes analysent leurs arguments dès le premier tiret, et le contenu d'une variable n'est pas distinct d'un argument.

**Solution** : `--` pour marquer la fin des options, `./` devant un chemin relatif.

```bash
$ rm -- "-fichier.txt"     # le -- indique que ce qui suit est un nom, pas une option
$ rm ./-fichier.txt        # équivalent avec un chemin relatif
```

---

## 7. `$?` écrasé par la commande suivante

**Symptôme** : le test d'échec dit toujours « succès ».

```bash
$ grep -q absent /tmp/fruits.txt 2>/dev/null
$ ls > /dev/null
$ echo $?                 # 0 : c'est le code de ls, pas de grep
```

**Explication** : `$?` ne contient que le code de la **dernière** commande exécutée.

**Solution** : capturez immédiatement (`rc=$?`) ou utilisez un `if` direct.

```bash
$ if grep -q absent /tmp/fruits.txt 2>/dev/null; then echo trouvé; else echo absent; fi
$ grep -q absent /tmp/fruits.txt 2>/dev/null; rc=$?; ls > /dev/null; echo "grep=$rc"
```

---

## 8. Un `grep` sans résultat arrête le script (`set -e`)

**Symptôme** : le script s'arrête en pleine route sur une ligne anodine, code 1.

**Explication** : avec `set -e`, tout code de sortie non nul est fatal — y compris `grep` (1 = pas trouvé), `diff`, ou `[ ]` faux dans une affectation.

**Solution** : entourez la commande d'un `if`, ou ajoutez `|| true` quand l'échec est attendu.

```bash
$ if grep -q banane /tmp/fruits.txt; then echo présent; fi    # sûr avec set -e
$ grep -q banane /tmp/fruits.txt || true                      # l'échec est accepté
```

---

## 9. Test `[ $x == y ]` qui plante quand la variable est vide

**Symptôme** : `bash: [: ==: unary operator expected` ou `binary operator expected`.

**Explication** : dans `[ ]` POSIX, une variable vide disparaît après word splitting : le test reçoit un seul argument au lieu de deux.

**Solution** : quotez les deux côtés dans `[ ]` (`[ "$x" = y ]`), ou utilisez `[[ ]]` qui n'a pas ce problème.

```bash
$ x=""
$ [ "$x" = "valeur" ] && echo égal || echo "différent"    # différent, sans erreur
$ [[ $x == "valeur" ]] && echo égal || echo différent     # OK aussi, même sans quotes
```

---

## 10. Boucle `for f in $(cat fichier)` et les espaces

**Symptôme** : chaque mot est traité comme un élément, pas chaque ligne.

**Explication** : la substitution `$( )` est découpée sur les caractères de `$IFS` (espace, tabulation, saut de ligne) : une ligne « pomme golden » donne deux itérations.

**Solution** : `while read -r` pour du ligne à ligne, ou changez `IFS` si nécessaire.

```bash
$ while IFS= read -r ligne; do echo "[$ligne]"; done < /tmp/fruits.txt   # fiable
```

---

## 11. Glob sans résultat : le motif est passé littéralement

**Symptôme** : `for f in *.txt; do wc -l "$f"; done` affiche une erreur `wc: *.txt: No such file or directory` quand il n'y a aucun .txt.

**Explication** : par défaut, un glob qui ne correspond à rien **n'est pas développé** : le shell passe le motif tel quel à la commande.

**Solution** : testez l'existence, ou activez `shopt -s nullglob`.

```bash
$ shopt -s nullglob       # les globs vides deviennent une liste vide
$ for f in /tmp/*.inexistant; do echo "trouvé: $f"; done   # n'affiche rien
$ shopt -u nullglob       # restaure le comportement par défaut
```

---

## 12. CRLF : les scripts Windows ne démarrent pas sous Linux

**Symptôme** : `bash: ./script.sh: /bin/bash^M: bad interpreter: No such file or directory`.

**Explication** : le fichier a des fins de ligne Windows (`\r\n`) : le shebang devient `/bin/bash\r`, un chemin inexistant.

**Solution** : convertissez les fins de ligne.

```bash
$ dos2unix script.sh                       # outil dédié
$ sed -i 's/\r$//' script.sh               # équivalent sans dos2unix
```

---

## 13. Commande introuvable : code 127 et PATH

**Symptôme** : `command not found` en script alors que la commande marche dans le terminal interactif.

**Explication** : le `PATH` d'un script (cron, service, ssh non interactif) est souvent minimal (`/usr/bin:/bin`) : les outils installés via le gestionnaire utilisateur (`~/.local/bin`, `/usr/local/bin`, Homebrew) n'y sont pas.

**Solution** : utilisez des chemins absolus, ou exportez le PATH en tête de script, ou vérifiez la présence de l'outil.

```bash
$ command -v rsync > /dev/null || { echo "rsync manquant" >&2; exit 127; }
$ /usr/bin/rsync -a src/ dst/              # chemin absolu : pas d'ambiguïté
```

---

## 14. Oubli du shebang : le script tourne sous `sh`

**Symptôme** : `[[ : unexpected operator`, tableaux refusés, tout marche à la main mais pas en exécutant le fichier.

**Explication** : sans shebang, le système lance le script avec `/bin/sh` (souvent `dash` sur Debian), qui ne connaît pas les extensions bash.

**Solution** : première ligne `#!/usr/bin/env bash` + `chmod +x`, et testez avec `bash -n script.sh` (vérification de syntaxe).

```bash
$ printf '#!/usr/bin/env bash\n[[ -n "$HOME" ]] && echo ok\n' > /tmp/t.sh
$ chmod +x /tmp/t.sh && /tmp/t.sh          # ok
$ bash -n /tmp/t.sh && echo "syntaxe valide"   # vérification sans exécution
```

---

## 15. Mots de passe et secrets dans les commandes

**Symptôme** : les secrets apparaissent dans `ps aux`, l'historique shell ou les logs CI.

**Explication** : les arguments de processus sont visibles par tous (`ps auxww`, `/proc/PID/cmdline`), et l'historique bash garde tout.

**Solution** : lisez les secrets depuis des fichiers/fichiers d'environnement, jamais en argument de ligne de commande.

```bash
$ read -rs MOTDEPASSE                       # saisie cachée au clavier
$ curl -u "user:$MOTDEPASSE" https://api.ex  # la variable n'apparaît pas dans ps
$ export HISTFILE=/dev/null                 # (session ponctuelle) n'enregistre pas l'historique
```
