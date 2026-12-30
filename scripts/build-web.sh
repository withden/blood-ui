#!/usr/bin/env bash
# Build the zero-import WebAssembly demo into web/app.wasm.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
python3 "$root/scripts/build-seo.py"
mkdir -p web
cp "$root/AGENT_GUIDE.md" "$root/web/AGENT_GUIDE.md"
cp "$root/AGENT_GUIDE.md" "$root/web/agent-guide.md"
cp "$root/public/AGENT.md" "$root/web/AGENT.md"
cp "$root/public/og.png" "$root/web/og.png"

# Generate finalized component and demo registries in public/r/.
sh "$root/scripts/build-registry.sh"

# Prefer an explicit $BLOOD, then Blood's per-user install, then PATH, and
# finally the local toolchain cache. Ignore snap's unrelated `blood` game
# package (usually /snap/bin/blood -> snapd), which otherwise prints its game
# banner and never compiles the package.
blood=""
for candidate in "${BLOOD:-}" "$HOME/.blood/bin/blood" "$(command -v blood 2>/dev/null || true)" "/tmp/opencode/blood-toolchain/blood"; do
  if [ -n "$candidate" ] && [ -x "$candidate" ]; then
    resolved="$(readlink -f "$candidate" 2>/dev/null || printf '%s' "$candidate")"
    case "$candidate:$resolved" in
      /snap/*:*|*:/snap/*|*:*/snapd|*:*/snapd/*) continue ;;
      *)
        blood="$candidate"
        break
        ;;
    esac
  fi
done

# Mirror web/ (excluding node_modules and package-lock.json) and public/r/ into dist/.
sync_dist() {
  python3 - "$root" <<'PY'
import shutil
import sys
from pathlib import Path

root = Path(sys.argv[1])
web = root / "web"
reg = root / "public" / "r"
dist = root / "dist"
skip_web = {"node_modules", "package-lock.json"}

dist.mkdir(parents=True, exist_ok=True)
expected = {"r"}

for item in web.iterdir():
    if item.name in skip_web:
        continue
    expected.add(item.name)
    dst = dist / item.name
    if item.is_dir():
        if dst.is_dir():
            shutil.rmtree(dst)
        elif dst.exists():
            dst.unlink()
        shutil.copytree(item, dst)
    else:
        if dst.is_dir():
            shutil.rmtree(dst)
        shutil.copy2(item, dst)

if reg.is_dir():
    dst_reg = dist / "r"
    if dst_reg.is_dir():
        shutil.rmtree(dst_reg)
    elif dst_reg.exists():
        dst_reg.unlink()
    shutil.copytree(reg, dst_reg)

for existing in list(dist.iterdir()):
    if existing.name not in expected:
        if existing.is_dir():
            shutil.rmtree(existing)
        else:
            existing.unlink()
PY
}

if [ -z "$blood" ]; then
  if [ -f "$root/web/app.wasm" ]; then
    echo "build-web: Blood compiler not found; using existing web/app.wasm." >&2
    sync_dist
    exit 0
  fi
  echo "build-web: Blood compiler not found. Install Blood 0.0.26 or set BLOOD=/path/to/blood." >&2
  exit 1
fi

# If no system Clang is visible, fall back to a local LLVM toolchain when one exists.
if [ -z "${BLOOD_CC:-}" ] && ! command -v clang >/dev/null 2>&1; then
  for llvm in "${BLOOD_LLVM_HOME:-}" "$HOME/.local/opt/blood-native/llvm23" "$HOME/.local/opt/llvm23" "/tmp/opencode/llvm23" "/tmp/opencode/llvm18/usr/lib/llvm-18"; do
    if [ -n "$llvm" ] && [ -x "$llvm/bin/clang" ]; then
      BLOOD_CC="$llvm/bin/clang"
      BLOOD_WASM_LD="${BLOOD_WASM_LD:-$llvm/bin/wasm-ld}"
      export BLOOD_CC BLOOD_WASM_LD
      break
    fi
  done
fi

# `blood_ui.web` (src/web.blood) is the cdylib surface bridge: it exports
# open_surface / step_surface / edit_surface / read_surface_* and links in the preview app.
# Building `src/main.blood` directly is rejected by Blood 0.0.23 ("expected exactly one build
# entry") because the file contains multiple top-level declarations; the package cdylib target
# produces the same zero-import Wasm binary.
"$blood" build blood_ui.web --cdylib --target wasm32-unknown-unknown -o web/app.wasm
sync_dist
