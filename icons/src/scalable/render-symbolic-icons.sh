#!/usr/bin/env bash
# -*- coding: UTF-8 -*-
## Optimize SVG icons with [scour](https://github.com/scour-project/scour)
## usage:
##
## Batch rendering uses all available CPU cores.
##
## options:
##     -a, --all                Optimize ALL the icons in icons/src/<variant> [default:0]
##     -v, --variant <name>     Optimize the icons in icons/src/<variant> [default:default]
##     -c, --context <name>     Optimize ALL the icons in icons/src/<variant>/<context> and save them under icons/Sucharu/<context>
##     -f, --file <name>        Optimize only the icon in icons/src/<variant>/<context>/<path> and save it under icons/Sucharu/<context>/<name> (needs --context)
##
## NOTE:
## contexts are: actions, apps, camera, categories, devices, emblems, emotes, generic-symbols, hicolor, legacy, mimetypes, multimedia, phosh, places, status, time, ui.

# CLInt GENERATED_CODE: start
# Default values
_all=0
_variant=default

# No-arguments is not allowed
[ $# -eq 0 ] && sed -ne 's/^## \(.*\)/\1/p' $0 && exit 1

# Converting long-options into short ones
for arg in "$@"; do
  shift
  case "$arg" in
"--all") set -- "$@" "-a";;
"--variant") set -- "$@" "-v";;
"--context") set -- "$@" "-c";;
"--file") set -- "$@" "-f";;
  *) set -- "$@" "$arg"
  esac
done

function print_illegal() {
    echo Unexpected flag in command line \"$@\"
}

# Parsing flags and arguments
while getopts 'hav:c:f:' OPT; do
    case $OPT in
        h) sed -ne 's/^## \(.*\)/\1/p' $0
           exit 1 ;;
        a) _all=1 ;;
        v) _variant=$OPTARG ;;
        c) _context=$OPTARG ;;
        f) _file=$OPTARG ;;
        \?) print_illegal $@ >&2;
            echo "---"
            sed -ne 's/^## \(.*\)/\1/p' $0
            exit 1
            ;;
    esac
done
# CLInt GENERATED_CODE: end

info() {
  echo [+] $@
}

fatal() {
  echo [!] $@
  exit 1
}

contexts=( actions apps camera categories devices emblems emotes generic-symbols hicolor legacy mimetypes multimedia phosh places status time ui )

###################################################
# CHECKS
###################################################

# current workding directory expected to be Sucharu/icons/src/scalable
CWD=$(pwd)
if [[ ! ${CWD} =~ "icons/src/scalable" ]]; then
  fatal "unexpected working directory ${CWD}. Please execute the script under Sucharu/icons/src/scalable folder."
fi
info "working directory OK."

if ! command -v scour >/dev/null; then
  fatal "missing dependency: scour."
fi
info "dependencies OK."

###################################################
# FUNCTIONS
###################################################
optimize() {
  VARIANT=$1
  GROUP=$2
  NAME=$3

  if [[ ${VARIANT} == "default" ]]; then
    SUFFIX=""
  else
    SUFFIX=-${VARIANT}
  fi

  INPUT=${VARIANT}/${GROUP}/${NAME}
  [[ ! -f ${INPUT} ]] && fatal "could not find input file: ${INPUT}"

  OUTDIR=../../Sucharu${SUFFIX}/scalable/${GROUP}/
  OUTPUT=../../Sucharu${SUFFIX}/scalable/${GROUP}/${NAME}
  if [[ ! -d ${OUTDIR} ]]; then
    mkdir -p -- "$OUTDIR"
  fi
  # [[ ! -d ${OUTDIR} ]] && fatal "could not find output directory: ${OUTDIR}"

  # Replace stale aliases instead of writing through them to another icon.
  local tmp
  tmp=$(mktemp "${OUTDIR}.${NAME}.XXXXXX") || fatal "cannot create temporary output for $NAME"
  if ! scour -i "$INPUT" -o "$tmp" --enable-viewboxing --create-groups --shorten-ids \
      --enable-id-stripping --enable-comment-stripping --disable-embed-rasters \
      --remove-metadata --strip-xml-prolog >/dev/null ||
      ! chmod 644 "$tmp" || ! mv -fT "$tmp" "$OUTPUT"; then
    rm -f "$tmp"
    fatal "could not render $INPUT"
  fi
}

###################################################
# MAIN
###################################################

# render single file
if [[ ! -z ${_file} ]]; then
  [[ -z ${_context} ]] && fatal "No icon context found! Please provide the icon context with --context."
  info "rendering ${_variant}/${_context}/${_file}"
  optimize "$_variant" "$_context" "$_file"
  exit 0
fi

# Queue individual files so workers can share the load across contexts.
if [[ -n ${_context} ]]; then
  contexts=("$_context")
elif [[ $_all != 1 ]]; then
  fatal "no command given!"
fi

queue_icons() {
  local context input
  shopt -s nullglob
  for context in "${contexts[@]}"; do
    if [[ ! -d ${_variant}/${context} ]]; then
      [[ -z ${_context} ]] && continue
      fatal "could not find context: ${_variant}/${context}" >&2
    fi
    for input in "${_variant}/${context}/"*; do
      [[ -f $input ]] || continue
      printf '%s\0' "$context" "${input##*/}"
    done
  done
}

workers=$(nproc) || fatal "could not determine available CPU count"
export -f optimize fatal
set -o pipefail
queue_icons | xargs -0 -r -n 2 -P "$workers" bash -c '
  printf "[+] rendering %s/%s/%s\n" "$1" "$2" "$3"
  optimize "$1" "$2" "$3"
' render-icon "$_variant"
