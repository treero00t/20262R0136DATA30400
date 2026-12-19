#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
repo=treero00t/20262R0136DATA30400
mkdir -p outputs_14
fetch() (
  name=$1
  dst="outputs_14/$name"
  if [[ -e "$dst" ]]; then
    echo "$2  $dst" | sha256sum -c -
    exit 0
  fi
  tmp=$(mktemp "$dst.XXXXXX")
  trap 'rm -f "$tmp"' EXIT
  if ! command -v gh >/dev/null || ! gh release download v1 -R "$repo" -p "$name" -O - > "$tmp"; then
    curl -fL --retry 3 "https://github.com/$repo/releases/download/v1/$name" -o "$tmp"
  fi
  echo "$2  $tmp" | sha256sum -c -
  mv -n "$tmp" "$dst"
  echo "$2  $dst" | sha256sum -c -
)
fetch bi.pt 857f7196033cc2881fd5df78aea79e3d831e6737c23e39023fc49d756d31a618
fetch cross.pt a71fb495f702520d0bd19a1ff18816f54771c95048046d58118cf0f7894fd366
if [[ ${1:-} == --weights-only ]]; then exit 0; fi
jupyter nbconvert --to notebook --execute DATA304_Replay.ipynb \
  --ExecutePreprocessor.timeout=-1 --ExecutePreprocessor.kernel_name=python3 \
  --output "executed_$(date +%Y%m%d_%H%M%S).ipynb"
