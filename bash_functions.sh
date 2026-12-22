# ~/.bash_functions : 100 fonctions utiles (Linux, Bash 4+)
# Installation : cp bash_functions.sh ~/.bash_functions
# puis ajouter dans ~/.bashrc :  [ -f ~/.bash_functions ] && . ~/.bash_functions
# Aide : fhelp [mot]

# Évite les conflits avec d'éventuels alias du même nom
unalias -a

# ===== Navigation =====
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }                      # créer un dossier et y entrer
up() { local i p=; for ((i=0;i<${1:-1};i++)); do p+=../; done; cd "$p"; } # remonter de N niveaux
cl() { cd -- "${1:-$HOME}" && ls -lah; }                        # cd puis ls
croot() { cd "$(git rev-parse --show-toplevel)"; }              # racine du dépôt git
tmpd() { cd "$(mktemp -d)"; }                                   # dossier temporaire
mark() { mkdir -p ~/.marks && ln -sfn "$PWD" ~/.marks/"${1:?nom}"; } # créer un signet
jump() { cd -P ~/.marks/"${1:?nom}"; }                          # aller au signet
marks() { ls -l ~/.marks 2>/dev/null; }                         # lister les signets
unmark() { rm -i -- ~/.marks/"${1:?nom}"; }                     # supprimer un signet
fcd() { local d; d=$(find . -type d -iname "*${1:?motif}*" -print -quit); [ -n "$d" ] && cd "$d"; } # cd par nom partiel

# ===== Fichiers et dossiers =====
extract() {                                                     # décompresser une archive
  [ -f "$1" ] || { echo "Fichier introuvable" >&2; return 1; }
  case "$1" in
    *.tar|*.tar.*|*.tgz|*.tbz2|*.txz) tar xf "$1" ;;
    *.zip) unzip "$1" ;;  *.rar) unrar x "$1" ;;  *.7z) 7z x "$1" ;;
    *.gz) gunzip -k "$1" ;;  *.bz2) bunzip2 -k "$1" ;;  *.xz) unxz -k "$1" ;;
    *) echo "Format inconnu" >&2; return 1 ;;
  esac
}
targz() { tar czf "${1%/}.tar.gz" "${1%/}"; }                   # créer un .tar.gz
zipd() { zip -r "${1%/}.zip" "${1%/}"; }                        # créer un .zip
lstar() { tar tf "$1"; }                                        # lister un tar
bak() { cp -a -- "$1" "$1.$(date +%Y%m%d-%H%M%S).bak"; }        # sauvegarde datée
restore() { cp -ai -- "$1" "${1%.*.bak}"; }                     # restaurer une sauvegarde
trash() { mkdir -p ~/.trash && mv --backup=numbered -t ~/.trash -- "$@"; } # corbeille
swap() { local t; t=$(mktemp -u "$1.XXXX") && mv -- "$1" "$t" && mv -- "$2" "$1" && mv -- "$t" "$2"; } # échanger deux fichiers
ff() { find . -type f -iname "*$1*"; }                          # chercher un fichier
fdir() { find . -type d -iname "*$1*"; }                        # chercher un dossier
ftext() { grep -rniI --exclude-dir=.git -- "$1" "${2:-.}"; }    # chercher du texte
biggest() { find . -type f -printf '%s\t%p\n' | sort -nr | head -n "${1:-10}" | numfmt --field=1 --to=iec; } # plus gros fichiers
dsize() { du -sh -- "${@:-.}"; }                                # taille
dtop() { du -h --max-depth=1 "${1:-.}" | sort -hr | head -n 15; } # plus gros dossiers
recent() { find . -type f -mmin -"${1:-60}"; }                  # modifiés depuis N minutes
emptyd() { find . -type d -empty; }                             # dossiers vides
countf() { find "${1:-.}" -type f | wc -l; }                    # compter les fichiers
extcount() { find . -type f -name '*.*' | sed 's/.*\.//' | sort | uniq -c | sort -nr; } # fichiers par extension
dups() { find . -type f -exec md5sum {} + | sort | uniq -w32 --all-repeated=separate; } # doublons
nospace() { local f; for f in "$@"; do mv -n -- "$f" "${f// /_}"; done; } # espaces -> _

# ===== Texte =====
upper() { tr '[:lower:]' '[:upper:]'; }                         # en majuscules (pipe)
lower() { tr '[:upper:]' '[:lower:]'; }                         # en minuscules (pipe)
trim() { sed 's/^[[:space:]]*//;s/[[:space:]]*$//'; }           # rogner les espaces
noblank() { grep -v '^[[:space:]]*$' "$@"; }                    # sans lignes vides
nocomment() { grep -Ev '^[[:space:]]*(#|$)' "$@"; }             # sans commentaires
col() { awk -v n="${1:-1}" '{print $n}'; }                      # colonne N
sumcol() { awk -v n="${1:-1}" '{s+=$n} END {print s+0}'; }      # somme d'une colonne
freq() { sort "$@" | uniq -c | sort -nr; }                      # fréquence des lignes
uniqk() { awk '!v[$0]++' "$@"; }                                # dédoublonner sans trier
line() { sed -n "${1}p" "$2"; }                                 # ligne N d'un fichier
between() { sed -n "${1},${2}p" "$3"; }                         # lignes A à B
replace() { sed -i.bak "s/$1/$2/g" "$3"; }                      # remplacer (avec .bak)
csvv() { column -s, -t < "$1" | less -S; }                      # voir un CSV simple
jsonf() { python3 -m json.tool "$@"; }                          # formater du JSON
dos2u() { sed -i 's/\r$//' "$@"; }                              # CRLF -> LF

# ===== Système =====
psg() { ps aux | grep -i -- "$1" | grep -v grep; }              # chercher un processus
topcpu() { ps aux --sort=-%cpu | head -n "${1:-11}"; }          # top CPU
topmem() { ps aux --sort=-%mem | head -n "${1:-11}"; }          # top mémoire
killname() { pgrep -af -- "$1" || return; confirm "Tuer ces processus ?" && pkill -f -- "$1"; } # tuer par nom
memi() { free -h; }                                             # mémoire
disk() { df -hT -x tmpfs -x devtmpfs; }                         # disques
cpui() { lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core'; }  # processeur
osinfo() { . /etc/os-release; echo "$PRETTY_NAME ($(uname -r))"; } # version du système
sysinfo() { osinfo; uptime; memi; disk; }                       # résumé système
svc() { systemctl status "$1"; }                                # état d'un service
svcr() { sudo systemctl restart "$1" && svc "$1"; }             # redémarrer un service
svcfail() { systemctl --failed; }                               # services en échec
logs() { journalctl -u "$1" -n "${2:-50}" -f; }                 # journal d'un service
errs() { journalctl -p err -b -n "${1:-50}"; }                  # erreurs depuis le démarrage

# ===== Réseau =====
myip() { curl -fsS https://ifconfig.me; echo; }                 # IP publique
localip() { hostname -I; }                                      # IP locales
ports() { ss -tulpn; }                                          # ports ouverts
port() { ss -tulpn | grep -E ":$1\b"; }                         # qui écoute sur ce port
serve() { python3 -m http.server "${1:-8000}" --bind "${2:-127.0.0.1}"; } # serveur web local
headers() { curl -sSIL "$1"; }                                  # en-têtes HTTP
httpcode() { curl -s -o /dev/null -w '%{http_code}\n' "$1"; }   # code HTTP
timing() { curl -s -o /dev/null -w 'DNS %{time_namelookup}s\nTCP %{time_connect}s\nTotal %{time_total}s\n' "$1"; } # temps de réponse
dnsq() { dig +short "$1" "${2:-A}"; }                           # requête DNS
certinfo() { openssl s_client -connect "$1:${2:-443}" -servername "$1" </dev/null 2>/dev/null | openssl x509 -noout -subject -issuer -dates; } # certificat TLS
weather() { curl -fsS "https://wttr.in/${1}?lang=fr"; }         # météo

# ===== Git =====
gs() { git status -sb; }                                        # état court (masque Ghostscript)
gl() { git log --oneline --graph --decorate -n "${1:-20}"; }    # historique
gac() { git add -A && git commit -m "$*"; }                     # ajouter et valider
gnew() { git switch -c "$1"; }                                  # nouvelle branche
gsw() { git switch "$1"; }                                      # changer de branche
gpu() { git push -u origin HEAD; }                              # pousser la branche
gup() { git pull --rebase --autostash; }                        # mise à jour
gundo() { git reset --soft HEAD~1; }                            # annuler le dernier commit
gdf() { git diff "$@"; }                                        # différences
gbr() { git branch --sort=-committerdate; }                     # branches récentes

# ===== Docker =====
dps() { docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'; } # conteneurs
dsh() { docker exec -it "$1" sh; }                              # shell dans un conteneur
dlog() { docker logs -f --tail "${2:-100}" "$1"; }              # logs d'un conteneur

# ===== Utilitaires =====
confirm() { local r; read -rp "${1:-Continuer ?} [o/N] " r; [[ $r == [oOyY] ]]; } # demander confirmation
calc() { python3 -c 'import sys; from math import *; print(eval(sys.argv[1]))' "$*"; } # calculatrice
genpass() { LC_ALL=C tr -dc 'A-Za-z0-9_@%+=-' </dev/urandom | head -c "${1:-20}"; echo; } # mot de passe
b64e() { printf %s "$1" | base64 -w0; echo; }                   # encoder en base64
b64d() { printf %s "$1" | base64 -d; echo; }                    # décoder du base64
epoch() { if [ -n "$1" ]; then date -d "@$1"; else date +%s; fi; } # horodatage Unix
retry() { local i n=$1; shift; for ((i=1;i<=n;i++)); do "$@" && return; sleep 2; done; return 1; } # réessayer N fois
timer() { sleep "$1" && printf '\a%s\n' "Terminé !"; }          # minuteur (ex. 5m)
path() { tr ':' '\n' <<< "$PATH"; }                             # afficher le PATH
fhelp() { grep -hE '^[a-z0-9_]+\(\).*# ' "${BASH_SOURCE[0]}" | sed -E 's/\(\).*# /\t/' | grep -i -- "${1:-}"; } # aide

# ===== Compléments =====
have() { command -v "$1" >/dev/null 2>&1; }                     # commande disponible ?
reload() { . ~/.bashrc; }                                       # recharger la configuration
hg() { history | grep -i -- "$1"; }                             # chercher dans l'historique
htop10() { history | awk '{print $2}' | sort | uniq -c | sort -nr | head; } # commandes les plus tapées
today() { date +%F; }                                           # date du jour
note() { if [ $# -gt 0 ]; then echo "$(date '+%F %T') $*" >> ~/notes.txt; else cat ~/notes.txt; fi; } # prise de notes
sha() { sha256sum -- "$@"; }                                    # empreinte SHA-256