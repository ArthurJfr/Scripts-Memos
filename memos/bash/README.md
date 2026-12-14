# Mémo Bash — index

Mémos bash détaillés, un thème par fichier. Chaque fichier est autonome : vous pouvez lire `03-texte.md` sans avoir lu les autres.

| Fichier | Contenu |
|---|---|
| `01-navigation.md` | Se déplacer et lister : `pwd`, `cd`, `ls`, `mkdir`, `tree`, `pushd`/`popd` |
| `02-fichiers.md` | Manipuler fichiers et droits : `cp`, `mv`, `rm`, `touch`, `ln`, `chmod`, `chown`, `stat`, `tar`, `zip` |
| `03-texte.md` | Traiter du texte : `cat`, `less`, `head`, `tail`, `grep`, `sed`, `awk`, `cut`, `sort`, `uniq`, `tr`, `wc`, `diff` |
| `04-variables.md` | Variables bash : affectation, lecture, expansions `${...}`, variables spéciales, `read`, `export`, `set -euo pipefail` |
| `05-conditions-boucles.md` | Contrôle de flux : `if`/`elif`/`else`, tests `[[ ]]`, `for`, `while`, `until`, `case`, `break`/`continue` |
| `06-fonctions-scripts.md` | Écrire des scripts : fonctions, `local`, `getopts`, codes de sortie, shebang, `set -x`, here-documents |
| `07-process-systeme.md` | Processus et système : `ps`, `top`/`htop`, `kill`, `jobs`/`fg`/`bg`, `nohup`, `&`, `time`, `df`, `du`, `free`, `uname` |
| `08-reseau.md` | Réseau : `curl`, `wget`, `ping`, `ssh`, `scp`, `ss`/`netstat`, `dig` |
| `09-pieges.md` | Pièges classiques bash : symptôme, explication, solution |

Conventions utilisées partout :
- Les exemples sont testables et sans danger (pas de `rm` destructeur sur des chemins réels).
- Les noms de commandes et d'options restent en anglais ; le texte est en français.
- `$` en début de ligne signifie « invite du shell », à ne pas taper.
