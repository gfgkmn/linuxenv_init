#!/usr/bin/env bash
# Build local docs from linuxenv_init/docs:
#   man/<cmd>.1.md  -> ~/.local/share/man/man1/<cmd>.1  (already on the default manpath)
#   tldr/*.md are read directly by tealdeer (custom_pages_dir in ~/.config/tealdeer/config.toml)
# Stage 2 (Dash docset, search index) is not built yet.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="${MAN_OUT:-$HOME/.local/share/man/man1}"
mkdir -p "$out"
n=0
for md in "$here"/man/*.1.md; do
  name="$(basename "$md" .md)"
  python "$here/md2man.py" "$md" "$out/$name"
  n=$((n+1))
done
echo "man: $n pages -> $out"
echo "tldr: $(ls "$here"/tldr/*.md | wc -l | tr -d ' ') custom pages in $here/tldr"
