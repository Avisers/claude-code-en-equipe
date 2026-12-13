#!/usr/bin/env bash
# PreToolUse (Bash) : bloque les commandes destructrices ou dangereuses.
# Code de sortie 2 = commande bloquée, stderr est renvoyé à Claude.
# Compatible bash 3.2 (macOS). Analyse lexicale volontairement simple : c'est une
# ceinture de sécurité, pas un coffre-fort (voir docs/gouvernance.md, « Limites des hooks »).
# Les commandes propres à une stack (Doctrine, npm, Flyway, Terraform, forge…) ne sont pas ici :
# elles sont listées dans motifs/*.conf, une règle par ligne.
set -euo pipefail
# Chaînes traitées à l'octet : en locale UTF-8, les substitutions de bash deviennent quadratiques
# sur une commande longue (plusieurs secondes pour un heredoc de 20 Ko).
export LC_ALL=C
input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
[ -z "$cmd" ] && exit 0
projet=${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$input")}
shopt -s nocasematch

bloquer() { echo "Commande bloquée : $1" >&2; exit 2; }
# Une erreur interne (variable absente, bash plus ancien ou plus récent) rendrait le code 1, que
# Claude Code traite comme non bloquant : le hook échouerait ouvert. Tout code autre que 0 et 2 bloque.
trap 'rc=$?; if [ $rc -ne 0 ] && [ $rc -ne 2 ]; then echo "Commande bloquée : erreur interne du hook (code $rc)." >&2; exit 2; fi' EXIT
a() { grep -Eiq -- "$1" <<<"$cmd"; }

# ---------- Découpage en segments ----------
# Séparateurs : ; && || | & ( ) { } ` $( et retours à la ligne. Les guillemets sont
# ignorés pour le découpage, ce qui ouvre aussi le contenu de bash -c "…".
s=$cmd
# shellcheck disable=SC2016 # « $( » est un séparateur littéral.
for sep in '&&' '||' ';' '|' '&' '(' ')' '{' '}' '`' '$('; do
  s=${s//"$sep"/$'\n'}
done

# Retire guillemets et antislash initial d'un mot (« \rm », "rm", '$HOME'). Résultat dans D,
# sans sous-shell : un sous-shell par mot coûtait plusieurs centaines de ms sur une commande longue.
deq() { D=${1//\"/}; D=${D//\'/}; D=${D#\\}; }

# Vrai si la cible d'une suppression est dangereuse : variable, ~, .., absolu hors projet.
cible_dangereuse() {
  case "$1" in
    *'$'*|*'`'*|'~'*|..|../*|*/..|*/../*|'*'|'/*') return 0 ;;
    /*) [ -n "$projet" ] && [[ $1 == "$projet"/* ]] && return 1; return 0 ;;
  esac
  return 1
}

# Vrai si un élément de chemin peut tout désigner : il contient « [ » (classes POSIX,
# « []a] » : refus par défaut) ou il ne reste ni lettre ni chiffre une fois *, ? et . retirés.
# « *.log », « build* » ont une ancre littérale et restent permis ; « *.* », « ?* » non.
joker() {
  [[ $1 == *'['* ]] && return 0
  [[ $1 == *[\*?]* ]] || return 1
  [ -z "${1//[*?.]/}" ]
}

# Vrai si la cible de rm -rf est la racine du projet ou tout son contenu : « . », « ./ »,
# « ./* », « ?* », « .[!.]* », « */* », « <projet>/ », « <projet>/* ». Un chemin absolu est
# résolu (liens, casse) puis comparé au projet. find . -delete garde ses filtres, hors champ.
racine_projet() {
  local c=$1 p=${projet%/} d rp rd x parts
  c=${c//\\/}
  while [[ $c == *//* ]]; do c=${c//\/\//\/}; done
  while :; do
    case "$c" in
      ./*) c=${c#./} ;;
      ?*/) c=${c%/} ;;
      */.) c=${c%/.} ;;
      *) break ;;
    esac
  done
  if [[ $c == /* ]]; then
    [ -n "$p" ] || return 1
    d=$c; joker "${c##*/}" && d=${c%/*}
    # Texte d'abord (casse ignorée, chemin même inexistant), puis chemins résolus.
    [ "$(tr '[:upper:]' '[:lower:]' <<<"$d")" = "$(tr '[:upper:]' '[:lower:]' <<<"$p")" ] && return 0
    rp=$(cd -P -- "$p" 2>/dev/null && pwd -P) || return 1
    if rd=$(cd -P -- "${d:-/}" 2>/dev/null && pwd -P); then
      [ "$(tr '[:upper:]' '[:lower:]' <<<"$rd")" = "$(tr '[:upper:]' '[:lower:]' <<<"$rp")" ] && return 0
    fi
    # Sous le projet (casse ignorée) : même règle que le chemin relatif.
    [[ $c == "$p"/* ]] || return 1
    c=${c:${#p}+1}
  fi
  IFS=/ read -r -a parts <<<"$c"
  for x in ${parts[@]+"${parts[@]}"}; do
    [ -z "$x" ] || [ "$x" = . ] || joker "$x" || return 1
  done
  return 0
}

# Vrai si le chemin désigne un fichier de secrets (casse ignorée, exemples exclus).
sensible() {
  local p=$1 n
  while [[ $p == */ ]]; do p=${p%/}; done
  n=${p##*/}
  case "$n" in
    *.exemple|*.example|*.sample|*.dist|*.template|*.pub) return 1 ;;
    .env|.env.*|.envrc|*.pem|*.key|*.p12|*.pfx|*.jks|*.keystore|id_rsa|id_ed25519|id_ecdsa|id_dsa|credentials.json|secrets.*|.npmrc|.pgpass|.netrc|_netrc|.git-credentials) return 0 ;;
  esac
  case "$p" in
    secrets/*|*/secrets/*|.aws/credentials|*/.aws/credentials|*/.ssh/*|.docker/config.json|*/.docker/config.json|.env/*|*/.env/*) return 0 ;;
  esac
  return 1
}

# Vrai si les mots contiennent à la fois une option récursive et une option forcée.
rf_options() {
  local m r=0 f=0
  for m in "$@"; do
    case "$m" in
      --recursive) r=1 ;;
      --force) f=1 ;;
      --*) ;;
      -*) [[ $m == *r* ]] && r=1; [[ $m == *f* ]] && f=1 ;;
    esac
  done
  [ $r -eq 1 ] && [ $f -eq 1 ]
}

# Vrai si une cible de cd ou de rm est simple : relative, sans .., $, ~ ni / en tête.
simple() {
  case "$1" in
    ''|'/'*|'~'*|*'$'*|*'`'*|..|../*|*/..|*/../*|'*') return 1 ;;
  esac
  return 0
}

protegee() {
  case "$1" in
    main|master|develop|release*|head|@) return 0 ;;
  esac
  return 1
}

# Normalise chaque segment : mots dé-guillemetés, préfixes (env, command, exec, sudo,
# nice, nohup, time, doas, VAR=val) et enveloppes sh -c / bash -c retirés.
segs=()
while IFS= read -r seg; do
  read -r -a brut <<<"$seg" || true
  mots=()
  for m in ${brut[@]+"${brut[@]}"}; do deq "$m"; mots+=("$D"); done
  tete=1
  while [ -n "${mots[0]:-}" ]; do
    premier=${mots[0]}
    # Mot de tête dynamique ($x, $(…), `…`, eval, ou option orpheline laissée par
    # « $(echo rm) -rf ») suivi d'options récursives et forcées : refus.
    case "$tete$premier" in
      *'$'*|*'`'*|*eval|1-*)
        rf_options "${mots[@]}" && bloquer "commande dynamique (\$x, \$(…), eval) avec options récursives et forcées. Écrivez la commande en clair." ;;
    esac
    tete=0
    case "$premier" in -*|*=*) mots=("${mots[@]:1}"); continue ;; esac
    premier=${premier##*/}
    case "$premier" in
      env|command|exec|sudo|doas|nice|nohup|time|builtin|eval) mots=("${mots[@]:1}") ;;
      xargs)
        # xargs exécute la suite : on saute ses options (et leur valeur) puis on analyse la commande.
        mots=("${mots[@]:1}")
        while [[ ${mots[0]:-} == -* ]]; do
          case "${mots[0]}" in
            -I|-n|-P|-L|-d|-s|-E|-a) mots=("${mots[@]:2}") ;;
            *) mots=("${mots[@]:1}") ;;
          esac
        done
        # Les cibles viennent de stdin : impossibles à vérifier ici.
        if [ "${mots[0]:-}" ] && [ "${mots[0]##*/}" = rm ] && rf_options "${mots[@]}"; then
          bloquer "xargs rm -rf : les cibles viennent de stdin et ne peuvent pas être vérifiées. Listez les chemins explicitement."
        fi ;;
      sh|bash|zsh|dash|ksh)
        if [ ${#mots[@]} -gt 1 ] && [[ ${mots[1]} == -*c* ]]; then mots=("${mots[@]:2}"); else break; fi ;;
      *) break ;;
    esac
  done
  # bash 3.2 : "${t[@]:1}" d'un tableau à un élément peut laisser un élément vide.
  [ -z "${mots[0]:-}" ] && continue
  mots[0]=${mots[0]##*/}
  segs+=("${mots[*]}")
done <<<"$s"
[ ${#segs[@]} -eq 0 ] && exit 0

# Premier passage : contexte de la commande entière.
avec_cd=0; telechargement=0; interpreteur=0
for seg in "${segs[@]}"; do
  read -r -a w <<<"$seg"
  c=${w[0]:-}
  case "$c" in
    # cd vers une cible simple (cd app) ne rend pas rm -rf ambigu ; cd /, cd ~, cd .., cd seul, si.
    cd|pushd) simple "${w[1]:-}" || avec_cd=1 ;;
    curl|wget|aria2c|fetch) telechargement=1 ;;
    source|.|./*) interpreteur=1 ;;
    sh|bash|zsh|dash|ksh|fish|python*|perl|ruby|node|nodejs|php|deno|bun|pwsh)
      # Bloqué s'il exécute stdin ou un fichier ; -c/-e (code en ligne) et -m (module) passent.
      code_en_ligne=0
      for m in "${w[@]:1}"; do
        case "$m" in -c|-e|-E|-m|-r|--eval|--version|-V) code_en_ligne=1 ;; esac
      done
      [ $code_en_ligne -eq 0 ] && interpreteur=1 ;;
  esac
done
if [ $telechargement -eq 1 ] && [ $interpreteur -eq 1 ]; then
  bloquer "téléchargement exécuté dans la même commande (curl | sh, curl -o f; sh f, | python…). Téléchargez, relisez, vérifiez la somme de contrôle, puis exécutez séparément."
fi

# Texte tel que bash le verra après retrait des guillemets et des antislashs :
# « .e"n"v », « .e\nv » et « '.env' » redeviennent « .env ».
nu=$(tr -d "\\\\\"'" <<<"$cmd")

# Vrai si un mot contenant un joker (? * [) peut s'étendre en un nom sensible.
# Comme bash sans dotglob, un joker en tête ne capture pas un nom commençant par un point ;
# un joker d'extension pur (*.json) ne vise que les clés (*.pem, *.key…).
candidats_point=(.env .env.local .env.prod .envrc .npmrc .pgpass .netrc .git-credentials)
candidats=(id_rsa id_ed25519 id_ecdsa server.pem server.key cert.p12 cert.pfx credentials.json secrets.yaml secrets.json)
joker_sensible() {
  local b=${1%/} c
  b=${b##*/}
  case "$b" in *[?*[]*) ;; *) return 1 ;; esac
  for c in "${candidats_point[@]}"; do
    # shellcheck disable=SC2053 # $b est volontairement un motif.
    [[ $b == .* ]] && [[ $c == $b ]] && return 0
  done
  case "$b" in '*'|'**') return 1 ;; esac
  for c in "${candidats[@]}"; do
    case "$b" in '*.'*) case "$c" in *.pem|*.key|*.p12|*.pfx) ;; *) continue ;; esac ;; esac
    # shellcheck disable=SC2053
    [[ $c == $b ]] && return 0
  done
  return 1
}

# La levée de garde-branche appartient à l'humain : nom littéral, accolades ou joker qui s'y étendent.
# Contrôlé seulement si la commande peut écrire. Chaque mot (découpé aux seuls métacaractères du shell) est
# d'abord normalisé : guillemets et \ retirés, échappement de $'…' et variable remplacés par un joker.
# Accolades (branche-{libre,}, .cl{a,x}ude/{b,y}ranche-libre, branche-{li:,li}bre) : elles fabriquent le nom,
# donc le fichier. Le mot est développé comme le ferait le shell, sans rien exécuter, dans un budget borné ;
# au-delà, ou avec un caractère spécial, chaque groupe d'accolades devient un joker.
# Joker : sans correspondance, il reste littéral et ne crée pas le fichier. Seuls comptent ceux qui visent
# .claude/ ou commencent comme le nom, pour ne pas bloquer le texte d'un heredoc (**gras** Markdown,
# /** PHPDoc */, [[ $x == ?* ]]).
mot_shell() { # $1 → t (sans sous-shell : appelée pour chaque mot d'une commande qui écrit)
  t=$1
  if [[ $t == *\$\'* ]]; then
    t=$(sed -E 's/\\(x[0-9a-fA-F]{1,2}|u[0-9a-fA-F]{1,4}|[0-7]{1,3}|.)/?/g' <<<"$t")
  fi
  [[ $t == *[\$\"\'\\]* ]] || return 0
  t=${t//\$\'/}; t=${t//\$\"/}; t=${t//[\"\'\\]/}
  while [[ $t =~ \$\{[^{}]*\} ]]; do t=${t/"${BASH_REMATCH[0]}"/*}; done
  while [[ $t =~ \$[A-Za-z0-9_@*#?!-]+ ]]; do t=${t/"${BASH_REMATCH[0]}"/*}; done
}
vise_libre() {
  local t=$1 b=${1##*/}
  [[ $t == *branche-libre* ]] && return 0
  case "$t" in *[?*[]*) ;; *) return 1 ;; esac
  [[ $b =~ ^[*?]+$ ]] && return 1
  [[ $t == *.claude/* || $b == [b?[]* ]] || return 1
  # shellcheck disable=SC2053
  [[ branche-libre == $b ]]
}
# Remplit mots avec le développement des accolades de $1 (mot normalisé) ; sinon, chaque groupe devient
# un joker. Le budget (mots produits) vaut pour toute la commande.
budget=4096
developper() {
  local t=$1 a=$1 r g c n=1
  while [[ $a =~ \{[^{}]*\} ]]; do a=${a/"${BASH_REMATCH[0]}"/*}; done
  mots=("$a")
  [[ $t =~ ^[][A-Za-z0-9._/{},*?~+@%=:-]+$ ]] || return 0
  r=$t
  while [[ $r =~ \{([^{}]*)\} ]]; do
    g=${BASH_REMATCH[1]}
    if [[ $g == *..* ]]; then
      if [[ $g =~ ^(-?[0-9]{1,4})\.\.(-?[0-9]{1,4})(\.\.-?[0-9]{1,4})?$ ]]; then
        c=$(( BASH_REMATCH[1] - BASH_REMATCH[2] )); n=$(( n * (${c#-} + 1) ))
      elif [[ $g =~ ^[A-Za-z]\.\.[A-Za-z]$ ]]; then n=$(( n * 58 ))
      else return 0
      fi
    else
      c=${g//[^,]/}; n=$(( n * (${#c} + 1) ))
    fi
    (( n > budget )) && return 0
    r=${r/"${BASH_REMATCH[0]}"/x}
  done
  budget=$(( budget - n ))
  # Caractères sûrs uniquement ($, `, (, ;, guillemets exclus) et set -f : seul le développement des
  # accolades (et du tilde) a lieu ; set -- ne fait aucune affectation, donc aucune évaluation arithmétique.
  set -f
  eval "set -- $t"
  set +f
  mots=("$@")
}
if grep -Eiq '>|(^|[^a-z])(touch|cp|mv|tee|ln|install|rsync|dd|mkdir|truncate|sed|python[0-9.]*|perl|ruby|node)([^a-z]|$)' <<<"$nu"; then
  libre=0
  grep -Eiq 'branche-libre' <<<"$nu" && libre=1
  if [ $libre -eq 0 ]; then
    while read -r t; do
      [ -n "$t" ] || continue
      mot_shell "$t"
      mots=("$t")
      [[ $t =~ \{[^{}]*(,|\.\.)[^{}]*\} ]] && developper "$t"
      for m in "${mots[@]}"; do
        vise_libre "$m" && { libre=1; break 2; }
      done
    done < <(tr " \t;|&<>()\`" '\n' <<<"$nu")
  fi
  [ $libre -eq 1 ] && bloquer "écriture de .claude/branche-libre. Seul un humain lève la garde de branche."
fi

# Mention d'un fichier de secrets n'importe où dans la commande (cat .env, < .env, dd if=.env,
# git show HEAD:.env, python3 -c "open('.env')", cat .e*v…), sur le texte dé-guillemeté,
# découpé sur les blancs, = : ( ) , ; | & < et accolades. Seule la cible d'une redirection
# de sortie (> .env) est tolérée : écrire n'expose pas le contenu existant.
# Exception étroite : « cp [-n] / install » d'un modèle (*.example, *.exemple, *.sample, *.dist)
# VERS .env ou .env.* — l'initialisation classique. La suite de la commande reste analysée.
# ls ne lit que des noms : ses jokers (ls .e*, ls -d .[a-z]*) sont tolérés.
# Un joker entre guillemets compte aussi, volontairement : find -name '.e*', rg -g '.e*', bash -c 'cat .*'
# ou glob.glob('.e*') l'interprètent eux-mêmes. Prix à payer : une regex « .* » dans une commande est
# refusée ; écrivez le script dans un fichier (outil Write), puis exécutez-le.
seul_ls=1
for seg in "${segs[@]}"; do [ "${seg%% *}" = ls ] || seul_ls=0; done
# Pas d'exemption si la commande contient une expansion ou une substitution.
grep -Eq '[$`]|<\(|>\(' <<<"$cmd" && seul_ls=0

# Expansions qui fabriquent un nom à l'exécution ($'…', {a,b}, ${…}) dans un mot qui commence
# comme un fichier caché sensible (.e → .env, .n → .npmrc/.netrc, .p → .pgpass, .g → .git-credentials,
# .d → .docker, .a → .aws, .s → .ssh) : refus, le nom réel est invisible ici.
# Un $'…' seul est refusé s'il commence par un point ou par un échappement capable d'en produire
# un (\0-7 octal, \x, \u, \U, \c) :
# git commit -m $'titre\n\ncorps' reste permis.
if [ $seul_ls -eq 0 ] && grep -Eq "(^|[[:space:]/=:<'\"])(\.([enpgdas]|\\$|\\{)[^[:space:]]*(\\$'|\\{[^}[:space:]]*,|\\$\\{)|\\$'(\.|\\\\[0-7xuUc]))" <<<"$cmd"; then
  bloquer "nom de fichier caché construit par expansion (\$'…', {a,b} ou \${…}) : il peut désigner un fichier de secrets. Écrivez le nom en clair."
fi

modele='(^|[;&|[:space:]])(cp|install)([[:space:]]+-n)?[[:space:]]+[^[:space:];&|]+\.(example|exemple|sample|dist)[[:space:]]+([^[:space:];&|]*/)?\.env(\.[A-Za-z0-9_-]+)?([[:space:]]*($|[;&|]))'
while read -r t; do
  [ -z "$t" ] && continue
  sensible "$t" && bloquer "accès à « $t » : fichier de secrets. Lisez le fichier d'exemple (.env.example) ou demandez la valeur à un humain."
  [ $seul_ls -eq 0 ] && joker_sensible "$t" && bloquer "joker « $t » qui peut désigner un fichier de secrets. Nommez le fichier voulu explicitement."
done < <(sed -E -e "s#$modele#\1\7#g" -e 's/>>?[[:space:]]*[^[:space:]]+//g' <<<"$nu" | tr " \t=:(),;|&<{}\`" '\n' || true)

# Second passage : analyse segment par segment.
for seg in "${segs[@]}"; do
  read -r -a w <<<"$seg"
  c=${w[0]:-}
  [ -z "$c" ] && continue
  args=("${w[@]:1}")
  case "$c" in
    rm)
      r=0; f=0; cibles=()
      for m in ${args[@]+"${args[@]}"}; do
        case "$m" in
          --recursive) r=1 ;;
          --force) f=1 ;;
          --*) ;;
          -*) [[ $m == *r* ]] && r=1; [[ $m == *f* ]] && f=1 ;;
          *) cibles+=("$m") ;;
        esac
      done
      { [ $r -eq 1 ] && [ $f -eq 1 ]; } || continue
      # Cible avalée par le découpage ({*,}, `pwd`/*) ou fournie par xargs : illisible.
      [ ${#cibles[@]} -eq 0 ] && bloquer "rm -rf sans cible lisible (accolades, substitution, xargs). Écrivez les chemins en clair."
      [ $avec_cd -eq 1 ] && bloquer "rm -rf combiné à cd : la cible réelle dépend du répertoire courant. Lancez rm -rf seul, avec un chemin relatif au projet."
      for t in ${cibles[@]+"${cibles[@]}"}; do
        case "$t" in
          /|/\*|\~*|\$HOME*|\$\{HOME\}*|..|../*|*/../*|*/..)
            bloquer "rm -rf sur « $t » (racine, home ou dossier parent). Supprimez des chemins précis à l'intérieur du projet." ;;
        esac
        racine_projet "$t" && bloquer "rm -rf sur « $t » : c'est la racine du projet ou tout son contenu. Supprimez des dossiers précis (build, dist…)."
        cible_dangereuse "$t" && bloquer "rm -rf sur « $t », variable ou chemin hors du projet. Ne supprimez que dans le dépôt, avec un chemin relatif explicite."
      done ;;
    find)
      if [[ " ${args[*]:-} " == *" -delete "* ]] || [[ " ${args[*]:-} " =~ \ -exec(dir)?\ (rm|shred|unlink)\  ]]; then
        for t in ${args[@]+"${args[@]}"}; do
          case "$t" in -*|'('|'!') break ;; esac
          cible_dangereuse "$t" && bloquer "find … -delete sur « $t », hors du projet. Limitez la recherche à un dossier du dépôt."
        done
      fi ;;
    chmod)
      for m in ${args[@]+"${args[@]}"}; do
        case "$m" in
          -*) ;;
          0[0-7][0-7][2367]|[0-7][0-7][2367]|[0-7][0-7][0-7][2367]|a+*w*|o+*w*|+*w*|a=*w*|o=*w*|ugo+*w*|*,o+*w*|*,a+*w*)
            bloquer "chmod « $m » rend le fichier modifiable par tous. Donnez les droits minimaux (ex. 755 ou 644)." ;;
        esac
      done ;;
    rg)
      for m in ${args[@]+"${args[@]}"}; do
        case "$m" in --pre|--pre=*) bloquer "rg --pre exécute un programme arbitraire sur chaque fichier." ;; esac
      done ;;
    git)
      i=0; n=${#args[@]}
      while [ "$i" -lt "$n" ]; do
        m=${args[$i]}
        case "$m" in
          -c)
            v=${args[$((i+1))]:-}
            case "$v" in
              *pager*|*sshcommand*|*external*|*fsmonitor*|*hookspath*|*editor*|*textconv*|alias.*|*gitproxy*|*credential.helper*|*askpass*|protocol.*)
                bloquer "git -c « $v » peut exécuter un programme arbitraire." ;;
            esac
            i=$((i+2)) ;;
          -C|--git-dir|--work-tree|--namespace) i=$((i+2)) ;;
          -*) i=$((i+1)) ;;
          *) break ;;
        esac
      done
      sous=${args[$i]:-}
      reste=("${args[@]:$((i+1))}")
      for m in ${reste[@]+"${reste[@]}"}; do
        case "$m" in
          --ext-diff|--output|--output=*|--upload-pack*|--receive-pack*|--exec=*)
            bloquer "option git « $m » : exécution ou écriture de fichier arbitraire." ;;
        esac
      done
      case "$sous" in
        clean)
          drapeaux=""
          for m in ${reste[@]+"${reste[@]}"}; do
            case "$m" in --force) drapeaux+="f" ;; --*) ;; -*) drapeaux+="${m#-}" ;; esac
          done
          if [[ $drapeaux == *f* ]] && [[ $drapeaux == *[dxX]* ]]; then
            bloquer "git clean -fd/-fx supprime les fichiers non suivis (travail non commité, .env…). Utilisez git clean -n pour lister, puis supprimez des chemins précis."
          fi ;;
        push)
          force=0; supp=0; tout=0; pos=()
          j=0; nr=${#reste[@]}
          while [ "$j" -lt "$nr" ]; do
            m=${reste[$j]}
            case "$m" in
              --force|--force-with-lease*|--force-if-includes) force=1 ;;
              --delete) supp=1 ;;
              --mirror|--all|--branches) tout=1 ;;
              --push-option|--repo|--receive-pack) j=$((j+1)) ;;
              --*) ;;
              -o) j=$((j+1)) ;;
              -*) [[ $m == *f* ]] && force=1; [[ $m == *d* ]] && supp=1 ;;
              *) pos+=("$m") ;;
            esac
            j=$((j+1))
          done
          refs=(); k=0
          for m in ${pos[@]+"${pos[@]}"}; do
            k=$((k+1)); [ $k -gt 1 ] && [ -n "$m" ] && refs+=("$m")
          done
          if [ $tout -eq 1 ] && { [ $force -eq 1 ] || [[ " ${reste[*]} " == *" --mirror "* ]]; }; then
            bloquer "git push --mirror/--all forcé : réécrit toutes les branches, partagées comprises."
          fi
          if [ $force -eq 1 ] && [ ${#refs[@]} -eq 0 ]; then
            bloquer "git push forcé sans refspec : la branche visée n'est pas explicite. Nommez une branche de travail (git push -f origin feat/x)."
          fi
          for ref in ${refs[@]+"${refs[@]}"}; do
            plus=0; deux=0
            [[ $ref == +* ]] && plus=1 && ref=${ref#+}
            [[ $ref == :* ]] && deux=1
            dst=${ref##*:}
            dst=${dst#refs/heads/}
            dst=${dst%%[~^@]*}
            [ -z "$dst" ] && dst=${ref##*:}
            if protegee "$dst" && { [ $force -eq 1 ] || [ $plus -eq 1 ] || [ $supp -eq 1 ] || [ $deux -eq 1 ]; }; then
              bloquer "push forcé ou suppression de la branche partagée « $dst » (main/master/develop/release). Poussez sur une branche de travail et ouvrez une PR."
            fi
          done ;;
      esac ;;
  esac
done

if a 'git[[:space:]]+(-[^[:space:]]+[[:space:]]+([^-][^[:space:]]*[[:space:]]+)?)*reset[[:space:]].*--hard'; then
  bloquer "git reset --hard détruit le travail non commité. Utilisez git stash ou git restore sur des fichiers précis."
fi
if a '(^|[[:space:]])--no-verify([[:space:]]|$)'; then
  bloquer "--no-verify contourne les hooks. Corrigez ce que signalent les hooks au lieu de les sauter."
fi

# ---------- Motifs par stack ----------
# Règles dans motifs/*.conf, à côté de ce script (ou dans $CLAUDE_GARDE_MOTIFS), une par ligne :
#   motif ## message [## sauf=ERE] [## avec=ERE]
# « motif » et « sauf » sont cherchés dans une même commande (guillemets retirés, espaces réduits
# à un seul, casse ignorée) ; « avec », dans cette commande et celles qui la précèdent sur la ligne.
# Citer n'est pas exécuter : ne sont pas analysés les recherches (rg, grep, jq),
# les messages (git commit, gh pr create…), une commande suivie de --help, un echo ou printf que
# rien n'exécute, ni le corps d'un heredoc qui n'est qu'écrit ou cité.
# Une règle illisible bloque tout, pour que l'erreur se voie. Détail : motifs/LISEZMOI.md.
source_hook=${BASH_SOURCE[0]}
case "$source_hook" in */*) dossier_motifs=${source_hook%/*}/motifs ;; *) dossier_motifs=./motifs ;; esac
dossier_motifs=${CLAUDE_GARDE_MOTIFS:-$dossier_motifs}
[ -d "$dossier_motifs" ] || bloquer "dossier de motifs introuvable ($dossier_motifs) : installation incomplète, copiez .claude/hooks/motifs/ avec les hooks."

NL=$'\n'; BT='`'; TUBE=$'\001'; SUBST=$'\002'
# shellcheck disable=SC2016 # « $( » est un séparateur littéral.
DS='$('
rogner() { R=${1#"${1%%[![:space:]]*}"}; R=${R%"${R##*[![:space:]]}"}; }

# Commandes qui cherchent, filtrent ou portent un texte sans l'exécuter.
cite='^(rg|grep|egrep|fgrep|jq|yq)( |$)|^git (-[^ ]+ ([^- ][^ ]* )?)*(commit|log|grep|show|blame|diff|tag|notes)( |$)|^(gh|glab) (pr|mr|issue) (create|edit|update|comment|note)( |$)'
# Seuls des outils qui ne savent rien lancer figurent ici. sed, awk, ag et ack en sont absents :
# ils peuvent exécuter un programme (commande e de sed, system d'awk, option de pagination),
# et aucune liste de syntaxes à risque ne serait complète. Ils sont analysés comme les autres.
# Options qui font lancer un programme à une commande de citation : git -c core.pager=…, git grep -O,
# --ext-diff, --textconv, --exec-path ; rg --pre. Une commande qui en porte une est analysée.
re_git_opts='^git ((-[^ ]+ ([^- ][^ ]* )?)*)(commit|log|grep|show|blame|diff|tag|notes)( |$)'
re_git_open=' (-[A-Za-z]*O[^ ]*|--op[a-z-]*)( |=|$)'
re_git_exec=' (-O[^ ]*|--open-files-in-pager[^ ]*|--ext-diff|--textconv)( |$)'
re_git_pre='(^| )(-c|--config-env[^ ]*|--exec-path[^ ]*)( |$)'
re_rg_pre='^rg (.* )?--pre(-glob)?( |=|$)'
# git grep -O, --open-files-in-pager et rg --pre lancent le programme qu'on leur donne : bloqués d'emblée
# (le programme peut être collé à l'option, -O"dropdb app", et échapper aux motifs).
option_exec() {
  shopt -u nocasematch
  local r=1
  if [[ $1 =~ $re_git_opts ]] && [ "${BASH_REMATCH[4]}" = grep ] && [[ $1 =~ $re_git_open ]]; then r=0; fi
  if [[ $1 =~ $re_rg_pre ]]; then r=0; fi
  shopt -s nocasematch
  return $r
}
citation() {
  [[ $1 =~ $cite ]] || return 1
  # Les options distinguent -c de -C et -O de -o : la casse compte ici.
  shopt -u nocasematch
  local r=0
  if [[ $1 =~ $re_git_opts ]]; then
    local avant_sub=${BASH_REMATCH[1]}
    if [[ $avant_sub =~ $re_git_pre ]] || [[ $1 =~ $re_git_exec ]]; then r=1; fi
  fi
  if [[ $1 =~ $re_rg_pre ]]; then r=1; fi
  shopt -s nocasematch
  return $r
}
# --help n'exempte que « commande [mots] --help » : aucune option avant lui, et pas un interpréteur
# (sh -c "dropdb --help; dropdb app" ne doit pas passer).
re_aide='^[^ -][^ ]*( [^ -][^ ]*){0,4} (--help|-help)( |$)'
re_interp='^(sh|bash|zsh|dash|ksh|fish|eval|source|\.|ssh|su|runuser|watch|script|timeout|perl|python[0-9.]*|node|ruby|find|xargs|parallel|awk|gawk|mawk|nawk|sed|busybox|env|stdbuf|setsid|flock|chroot|nsenter|unshare|make|deno|bun|lua|tclsh|expect|osascript|pwsh)( |$)'
aide() { [[ $1 =~ $re_aide ]] && ! [[ $1 =~ $re_interp ]]; }
# Commandes qui ne font qu'écrire ou afficher ce qu'elles reçoivent.
puits='^(tee|cat|pbcopy|wc|head|tail|sort|uniq|nl|cut|less|more)( |$)'
re_affiche='^(echo|printf)( |$)'

# Normalise le texte d'une commande. COMPLET : mots séparés par une espace, préfixes compris.
# SEG : la même chose sans préfixes (VAR=val, sudo, env, xargs et ses options), nom sans chemin.
normaliser() {
  read -r -a W <<<"$1" || true
  COMPLET=${W[*]:-}
  while [ -n "${W[0]:-}" ]; do
    case "${W[0]}" in
      xargs)
        W=("${W[@]:1}")
        while [[ ${W[0]:-} == -* ]]; do
          case "${W[0]}" in -I|-n|-P|-L|-d|-s|-E|-a) W=("${W[@]:2}") ;; *) W=("${W[@]:1}") ;; esac
        done ;;
      -*|*=*|env|command|exec|sudo|doas|nice|nohup|time|builtin) W=("${W[@]:1}") ;;
      *) break ;;
    esac
  done
  if [ -n "${W[0]:-}" ]; then W[0]=${W[0]##*/}; fi
  SEG=${W[*]:-}
}

# 1. Retire le corps des heredocs qui ne sont que du texte : lus par cat, tee ou une commande de
# citation (git commit -F -, gh pr create --body-file -), et suivis au plus de filtres et de puits.
# Délimiteur sans guillemets (<<EOF) : le shell y exécute $( ) et ` `, ces lignes-là restent analysées.
re_heredoc='(^|[^<])<<-?[[:space:]]*(['\''"\\]?)([A-Za-z_][A-Za-z0-9_]*)'
texte=""; fin=""; muet=0
while IFS= read -r l || [ -n "$l" ]; do
  if [ -n "$fin" ]; then
    t=${l#"${l%%[![:space:]]*}"}
    if [ "$t" = "$fin" ]; then fin=""; muet=0; continue; fi
    [ $muet -eq 2 ] && continue
    if [ $muet -eq 1 ] && [[ $l != *"$DS"* ]] && [[ $l != *"$BT"* ]]; then continue; fi
  elif [[ $l =~ $re_heredoc ]]; then
    fin=${BASH_REMATCH[3]}
    # 2 : délimiteur entre guillemets, corps inerte ; 1 : sans guillemets, substitutions exécutées.
    if [ -n "${BASH_REMATCH[2]}" ]; then inerte=2; else inerte=1; fi
    avant=${l%%<<*}
    lecteur=${avant##*[;&|(]}
    normaliser "${lecteur//[\"\'\\]/}"
    # Une substitution ouverte avant le heredoc ($( ), ` `, <( ), { ) n'est tolérée que dans un argument
    # d'une commande de message : git commit -m "$(cat <<'EOF' … )". Ailleurs elle peut exécuter ce que
    # le heredoc produit (sh -c "$(cat <<EOF …)") : le corps reste analysé.
    ouvre=1; ouvrants='[(`{]'
    if [[ $avant == *'('* || $avant == *"$BT"* || $avant == *'{'* ]]; then
      # shellcheck disable=SC2295 # ouvrants est volontairement un motif.
      pre=${avant%%$ouvrants*}
      pre=${pre//[\"\'\\]/}; pre=${pre%\$}; pre=${pre%[<>]}
      normaliser "${pre##*[;&|]}"
      citation "$SEG" || ouvre=0
      # shellcheck disable=SC2295 # ouvrants est volontairement un motif.
      reste_avant=${avant#*$ouvrants}
      # shellcheck disable=SC2053 # idem : motif.
      [[ $reste_avant == *$ouvrants* ]] && ouvre=0
      normaliser "${lecteur//[\"\'\\]/}"
    fi
    if [ $ouvre -eq 1 ] && { [[ $SEG =~ $puits ]] || citation "$SEG"; }; then
      muet=$inerte
      aval=${l#*<<}; aval=${aval//'||'/;}; aval=${aval%%;*}; aval=${aval%%&&*}
      while [[ $aval == *'|'* ]]; do
        aval=${aval#*|}
        normaliser "${aval%%|*}"
        if ! [[ $SEG =~ $puits ]] && ! citation "$SEG"; then muet=0; fi
      done
    fi
  fi
  texte+=$l$NL
done <<<"$cmd"

# 2. Découpe en commandes hors guillemets : le « | » de rg "a|b" ne coupe pas, et un SQL entre
# guillemets reste entier. Dans des guillemets doubles, $( et ` ouvrent quand même une commande.
# Une commande qui reçoit un tube est marquée en tête par TUBE ; une commande placée dans une
# substitution ($( ), ` `, <( ), >( )) l'est par SUBST : sa sortie peut être exécutée.
couper() {
  local x=${1//\\$NL/ } sep
  x=${x//'{}'/@@}
  for sep in "$DS" "$BT" '<('; do x=${x//"$sep"/$NL$SUBST}; done
  x=${x//'>('/$NL$SUBST$TUBE}
  x=${x//'>&'/'>@'}; x=${x//'&>'/'@>'}
  for sep in '&&' '||' ';'; do x=${x//"$sep"/$NL}; done
  x=${x//'|&'/|}
  x=${x//|/$NL$TUBE}
  for sep in '&' "$DS" '(' ')' '{' '}' "$BT"; do x=${x//"$sep"/$NL}; done
  C=${x//\\/}
}
# Un guillemet échappé (\") ne ferme pas la chaîne : il devient une espace avant la découpe.
decoupe=""; queue=${texte//\\\"/ }
while :; do
  avant=${queue%%[\"\']*}
  couper "$avant"; decoupe+=$C
  [ "$avant" = "$queue" ] && break
  q=${queue:${#avant}:1}
  queue=${queue:$((${#avant} + 1))}
  dedans=${queue%%"$q"*}
  if [ "$dedans" = "$queue" ]; then queue=""; else queue=${queue:$((${#dedans} + 1))}; fi
  dedans=${dedans//$NL/ }
  if [ "$q" = '"' ]; then dedans=${dedans//"$DS"/$NL$SUBST}; dedans=${dedans//"$BT"/$NL$SUBST}; fi
  # Guillemets imbriqués et parenthèses deviennent des espaces : system("flyway clean") → system flyway clean.
  dedans=${dedans//[\"\'()]/ }
  decoupe+=${dedans//\\/}
done

# 3. Commandes à analyser (msegs). ctx cumule le texte complet des commandes, préfixes compris :
# mfin[i] dit jusqu'où va le contexte de la commande i (elle-même et ce qui la précède).
msegs=(); mfin=(); ctx=""; attente=""; attente_fin=0; derniere=""; aff_txt=""; report=0; lect=0
re_lecture='^(echo|printf|wc|cat|ls|head|tail|sort|uniq|test|\[)( |$)'
re_affecte='^[A-Za-z_][A-Za-z0-9_]*=$'
re_subst_lue='^(wc|test|\[)$'
while IFS= read -r l; do
  recu=0; subst=0
  if [ "$report" -eq 1 ]; then recu=1; report=0; fi
  case "$l" in *"$TUBE"*) recu=1; l=${l//"$TUBE"/} ;; esac
  case "$l" in *"$SUBST"*) subst=1; l=${l//"$SUBST"/} ;; esac
  precedent=$derniere; derniere=$l
  # La sortie d'une recherche placée dans une substitution n'est exécutée que si la substitution
  # est un mot de commande ou l'argument d'un interpréteur. Affectation seule (n=$(rg …)), wc, test :
  # la sortie n'est que lue, la citation reste exemptée. Le texte est alors gardé (aff_txt) et analysé
  # si une commande suivante exécute une variable ($x, eval).
  lu=0
  if [ $subst -eq 1 ]; then
    rogner "$precedent"
    if [[ $precedent =~ $re_affecte ]] || [[ $R =~ $re_subst_lue ]]; then subst=0; lu=1; fi
  fi
  normaliser "$l"
  if [ -z "$SEG" ]; then [ $recu -eq 1 ] && report=1; continue; fi
  # Un lecteur (echo $x, wc $x) ne suffit pas à rassurer : si sa sortie part par un tube vers autre
  # chose qu'un filtre, le texte affecté est analysé (echo "$x" | sh).
  if [ "$lect" -eq 1 ]; then
    if [ $recu -eq 0 ]; then
      lect=0
    elif ! [[ $SEG =~ $puits ]] && ! citation "$SEG"; then
      msegs+=("$aff_txt"); mfin+=("${#ctx}"); lect=0
    fi
  fi
  if [ -n "$aff_txt" ] && [[ $SEG == *'$'* ]]; then
    if [[ $SEG =~ $re_lecture ]] && [ $subst -eq 0 ]; then lect=1; else msegs+=("$aff_txt"); mfin+=("${#ctx}"); fi
  fi
  # Le texte d'un echo ou printf n'est analysé que s'il part, par un tube, vers autre chose
  # qu'un filtre ou un puits (echo "DROP TABLE x" | psql).
  if [ -n "$attente" ]; then
    if [ $recu -eq 0 ]; then
      attente=""
    elif ! [[ $SEG =~ $puits ]] && ! citation "$SEG"; then
      msegs+=("$attente"); mfin+=("$attente_fin")
      # Une option collée (--format=dropdb app, --pretty=format:dropdb app ; format: tformat: sont retirés) : le mot est aussi cherché séparé.
      if [[ $attente == *=* ]]; then v=${attente//=/ }; msegs+=("${v//format:/ }"); mfin+=("$attente_fin"); fi
      attente=""
    fi
  fi
  # Une recherche ou un message dont le texte part par un tube vers un interpréteur est analysé
  # comme un echo : rg "dropdb app" f | sh exécute ce que rg affiche.
  # Dans une substitution, la sortie est exécutée : la commande n'est plus une simple citation.
  if option_exec "$SEG"; then bloquer "option qui lance un programme (git grep -O, --open-files-in-pager, rg --pre) : $SEG"; fi
  if [ $subst -eq 0 ] && citation "$SEG"; then
    if [ $lu -eq 1 ]; then aff_txt+=" $SEG"; fi
    if [ -z "$attente" ]; then attente=$SEG; attente_fin=${#ctx}; fi
    continue
  fi
  aide "$SEG" && continue
  if [[ $SEG =~ $re_affiche ]]; then attente=$SEG; attente_fin=${#ctx}; continue; fi
  ctx+=" $COMPLET "
  msegs+=("$SEG"); mfin+=("${#ctx}")
  if [[ $SEG == *=* ]]; then v=${SEG//=/ }; msegs+=("${v//format:/ }"); mfin+=("${#ctx}"); fi
done <<<"$decoupe"
# Toutes les commandes bout à bout, chacune entourée d'espaces : sert de pré-filtre aux règles.
joint=""
for seg in ${msegs[@]+"${msegs[@]}"}; do joint+=" $seg "; done

for f in "$dossier_motifs"/*.conf; do
  [ -f "$f" ] || continue
  n=0
  while IFS= read -r l || [ -n "$l" ]; do
    n=$((n + 1))
    case "$l" in ''|'#'*) continue ;; esac
    ou="${f##*/}:$n"
    [[ $l == *' ## '* ]] || bloquer "règle illisible ($ou) : format attendu « motif ## message »."
    motif=${l%% ## *}; suite=${l#* ## }
    msg=${suite%% ## *}; opts=${suite#"$msg"}
    sauf=""; avec=""
    while [ -n "$opts" ]; do
      opts=${opts# ## }; o=${opts%% ## *}; opts=${opts#"$o"}
      rogner "$o"
      case "$R" in
        sauf=*) sauf=${R#sauf=} ;;
        avec=*) avec=${R#avec=} ;;
        *) bloquer "règle illisible ($ou) : option « $R » inconnue (attendu sauf= ou avec=)." ;;
      esac
    done
    rogner "$motif"; motif=$R
    rogner "$msg"; msg=$R
    if [ -z "$motif" ] || [ -z "$msg" ]; then bloquer "règle illisible ($ou) : motif ou message vide."; fi
    for e in "$motif" "$sauf" "$avec"; do
      [ -z "$e" ] && continue
      rc=0
      # shellcheck disable=SC2319 # on veut le code de [[ ]] : 2 signale une expression invalide.
      [[ x =~ $e ]] || rc=$?
      if [ $rc -eq 2 ]; then bloquer "règle illisible ($ou) : expression « $e » invalide."; fi
    done
    if [ -n "$avec" ] && ! [[ $ctx =~ $avec ]]; then continue; fi
    # Pré-filtre : le motif, ancres ^ et $ assouplies en « espace ou bord », est d'abord cherché
    # dans l'ensemble des commandes. Sans objet si le motif contient un ^ ou un $ littéral.
    if [[ $motif != *'\^'* ]] && [[ $motif != *'\$'* ]]; then
      pm=$motif
      [[ $pm == '^'* ]] && pm="(^| )${pm#^}"
      pm=${pm//'(^'/'((^| )'}; pm=${pm//'|^'/'|(^| )'}
      [[ $pm == *'$' ]] && pm="${pm%$}( |$)"
      pm=${pm//'$)'/'( |$))'}; pm=${pm//'$|'/'( |$)|'}
      rc=0
      # shellcheck disable=SC2319
      [[ $joint =~ $pm ]] || rc=$?
      [ $rc -eq 1 ] && continue
    fi
    i=0
    for seg in ${msegs[@]+"${msegs[@]}"}; do
      fin_ctx=${mfin[$i]}; i=$((i + 1))
      [[ $seg =~ $motif ]] || continue
      if [ -n "$sauf" ] && [[ $seg =~ $sauf ]]; then continue; fi
      if [ -n "$avec" ] && ! [[ ${ctx:0:$fin_ctx} =~ $avec ]]; then continue; fi
      bloquer "$msg [$ou]"
    done
  done <"$f"
done
exit 0
