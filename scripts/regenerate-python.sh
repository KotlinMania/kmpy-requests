#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source_root="$root/tmp/requests-2.34.2/src/requests"
output_root="$root/src/common/commonMain/kotlin"
provenance_prefix="upstream-python: requests v2.34.2 requests-2.34.2/src/requests/"
modules=(
    __init__.py
    __version__.py
    _internal_utils.py
    _types.py
    adapters.py
    api.py
    auth.py
    certs.py
    compat.py
    cookies.py
    exceptions.py
    help.py
    hooks.py
    models.py
    packages.py
    sessions.py
    status_codes.py
    structures.py
    utils.py
)
module=
check=false
while (($#)); do
    case $1 in
        --check) check=true; shift ;;
        --module)
            if [[ -z ${2:-} ]]; then
                echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2
                exit 2
            fi
            found=false
            for m in "${modules[@]}"; do
                if [[ $m == "$2" ]]; then found=true; break; fi
            done
            $found || { echo "Unknown requests module: $2" >&2; exit 2; }
            module=$2; shift 2 ;;
        *) echo 'Usage: regenerate-python.sh [--check] [--module <Python module>]' >&2; exit 2 ;;
    esac
done
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/regenerate-python.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
"$cli" plan-modules io.github.kotlinmania.requests "${modules[@]}" > "$scratch/layout"
selected_outputs=()
while IFS=$'\t' read -r input package output kind; do
    [[ "$kind" == source ]] || { echo "Stub emission is not supported: $input" >&2; exit 2; }
    mkdir -p "$scratch/${output%/*}"
    if [[ -z $module || $module == "$input" ]]; then
        selected_outputs+=("$input"$'\t'"$output")
    fi
done < "$scratch/layout"
(("${#selected_outputs[@]}" > 0))
"$cli" translate-batch \
    --package-prefix io.github.kotlinmania.requests \
    --source-root "$source_root" \
    --external-root "certifi:io.github.kotlinmania.certifi=$root/../kmpy-certifi/tmp/certifi-2026.11.20/certifi" \
    --external-root "charset_normalizer:io.github.kotlinmania.charsetnormalizer=$root/../kmpy-charset-normalizer/tmp/charset_normalizer-3.5.3/src/charset_normalizer" \
    --external-root "idna:io.github.kotlinmania.idna=$root/../kmpy-idna/tmp/idna-3.21/idna" \
    --external-root "urllib3:io.github.kotlinmania.urllib3=$root/../kmpy-urllib3/tmp/urllib3-2.8.0/src/urllib3" \
    --output-root "$scratch" \
    --provenance-prefix "$provenance_prefix" \
    "${modules[@]}"
for entry in "${selected_outputs[@]}"; do
    input=${entry%%$'\t'*}
    output=${entry#*$'\t'}
    dest="$output_root/$output"
    provenance="// $provenance_prefix$input"
    if [[ -e $dest || -L $dest ]]; then
        if [[ ! -f $dest || -L $dest ]] || [[ $(head -n 1 -- "$dest") != "$provenance" ]]; then
            echo "Refusing to replace a file without matching provenance: $dest" >&2
            exit 2
        fi
    fi
    if $check; then
        cmp "$scratch/$output" "$dest"
    else
        mkdir -p "$output_root/${output%/*}"
        mv -f -- "$scratch/$output" "$dest"
    fi
done
