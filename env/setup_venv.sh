#!/bin/bash
#
# setup_venv.sh: create or update a Python virtual environment in env/.
#
# Usage: env/setup_venv.sh <name>
#
# Builds env/<name>_venv from env/requirements/<name>.txt. The Python
# interpreter is taken from a "# python: <interpreter>" line in that file
# (e.g. "# python: python3.12"); python3 is used if there is none.
# If the venv already exists, its packages are updated in place.
# Can be run from any directory.

set -e
set -o pipefail

env_dir=$(cd "$(dirname "$0")" && pwd)
req_dir=$env_dir/requirements

usage() {
    cat <<EOF
Usage: $(basename "$0") <name>

Create or update $env_dir/<name>_venv from $req_dir/<name>.txt.

Available names:
EOF
    for f in "$req_dir"/*.txt; do
        [[ -e $f ]] && echo "  $(basename "$f" .txt)"
    done
}

if [[ $# -ne 1 || $1 == -h || $1 == --help ]]; then
    usage
    [[ $# -eq 1 ]] && exit 0 || exit 2
fi

name=$1
req_file=$req_dir/$name.txt
venv_dir=$env_dir/${name}_venv

if [[ ! -f $req_file ]]; then
    echo "ERROR: no requirements file $req_file" >&2
    echo >&2
    usage >&2
    exit 2
fi

python=$(sed -n 's/^#[[:space:]]*python:[[:space:]]*\([^[:space:]]*\).*/\1/p' "$req_file" | head -1)
python=${python:-python3}

if ! command -v "$python" >/dev/null; then
    echo "ERROR: $python (from $req_file) not found in PATH" >&2
    exit 2
fi

if [[ -d $venv_dir ]]; then
    echo "Updating existing venv: $venv_dir"
else
    echo "Creating venv with $python ($("$python" --version 2>&1)): $venv_dir"
    "$python" -m venv "$venv_dir"
fi

"$venv_dir/bin/python" -m pip install --upgrade pip
"$venv_dir/bin/python" -m pip install -r "$req_file"

echo "========================================"
echo "Done. To activate the environment, run:"
echo "  source $venv_dir/bin/activate"
