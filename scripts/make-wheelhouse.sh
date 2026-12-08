#!/usr/bin/env bash
# shellcheck disable=SC2034
SCRIPT="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT")" && pwd -P)"
set -euo pipefail

# Display help message with -h
print_help() {
    cat <<EOF

usage: $SCRIPT [options] <REQUIREMENTS_FILE> [PYTHON_VERSIONS...]

options:
    -h (Print this help text)
    -t (Make tarball of directory)
    -p <OUTPATH> (Path to output directory)

EOF
}

# Defaults
OUTPATH="./wheelhouse"
TARBALL=false

# Set Options/Arguments
while getopts ':htp:' opt; do
    case "$opt" in
        h) print_help && exit 0 ;;
        t) TARBALL=true ;;
        p) OUTPATH="${OPTARG%/}";;
        :) printf 'Missing argument -%s\n' "$OPTARG" && exit 1 ;;
        \?) printf 'Invalid argument -%s\n' "$OPTARG" && exit 1 ;;
    esac
done

shift "$(( OPTIND - 1 ))"

REQUIREMENTS_FILE="${1:-}"

if [[ ! -f "$REQUIREMENTS_FILE" ]]; then
    echo "Error: missing requirements file"
    echo
    print_help && exit 1
fi

shift

if [[ "$#" -gt 0 ]]; then
    PYTHON_VERSIONS=("$@")
else
    PYTHON_VERSIONS=('3.9' '3.12' '3.14')
fi

### Main ###

main() {
    mkdir -p "$OUTPATH" 
    
    for n in "${PYTHON_VERSIONS[@]}"; do
        python3 -m pip download \
            -r "$REQUIREMENTS_FILE" \
            --dest "$OUTPATH" \
            --platform linux_x86_64 \
            --platform manylinux2014_x86_64 \
            --platform manylinux_2_17_x86_64 \
            --platform manylinux_2_28_x86_64 \
            --platform manylinux_2_34_x86_64 \
            --platform manylinux_2_39_x86_64 \
            --only-binary=:all: \
            --python-version "$n" ||
            echo "Failed to dowload some packages for python$n"
    done
    
    if [[ "$TARBALL" == 'true' ]]; then
        tar -czf "${OUTPATH}.tar.gz" "$OUTPATH" && rm -rf "$OUTPATH"
    fi 

    return 0
}

main

