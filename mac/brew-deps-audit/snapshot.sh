#!/usr/bin/env bash
# 抓取本机 Homebrew 现状，落到 run/ 供 build.py 渲染。
#
#   snapshot.sh [--run-dir DIR]
#
# 产出（都在 run/ 下，已 gitignore）：
#   brew_info.json     brew info --json=v2 --installed（formula 全量元数据 + 每个 keg 的安装记录）
#   brew_casks.json    brew info --json=v2 --cask --installed（cask → formula 依赖藏在这里）
#   installed.txt      brew list --formula --versions（人眼核对用）
#
# 只读，不装不删。抓完再跑 build.py。
set -uo pipefail

RUN_DIR=""
if [[ "${1:-}" == "--run-dir" && -n "${2:-}" ]]; then
  RUN_DIR="$2"
fi
if [[ -z "$RUN_DIR" ]]; then
  RUN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/run"
fi

command -v brew >/dev/null || { echo "snapshot: brew 不在 PATH 上" >&2; exit 2; }
CELLAR="$(brew --cellar)"
mkdir -p "$RUN_DIR"

# 不在抓快照时触发自动更新：要的是本机现状，不是上游最新元数据。
export HOMEBREW_NO_AUTO_UPDATE=1

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

brew info --json=v2 --installed >"$tmp/info.json" 2>"$tmp/err" || {
  echo "snapshot: brew info 失败" >&2
  sed 's/^/  /' "$tmp/err" >&2
  exit 3
}
brew info --json=v2 --cask --installed >"$tmp/casks.json" 2>/dev/null || echo '{"casks":[]}' >"$tmp/casks.json"
brew list --formula --versions >"$tmp/installed.txt" 2>/dev/null

# 校验通过才覆盖，避免半截文件把上一次的好快照顶掉。
python3 - "$tmp/info.json" <<'PY' || { echo "snapshot: brew_info.json 结构异常，未覆盖" >&2; exit 4; }
import json, sys
d = json.load(open(sys.argv[1]))
assert d.get('formulae'), 'formulae 为空'
PY

mv "$tmp/info.json" "$RUN_DIR/brew_info.json"
mv "$tmp/casks.json" "$RUN_DIR/brew_casks.json"
mv "$tmp/installed.txt" "$RUN_DIR/installed.txt"

# 报数量时要把 Cellar 里的旧名符号链接点出来：huggingface-cli -> hf 这种
# 会让 brew list 多算，而 brew info 只认新名。
python3 - "$RUN_DIR" "$CELLAR" <<'PY'
import json, os, sys
run, cellar = sys.argv[1], sys.argv[2]
fs = json.load(open(os.path.join(run, "brew_info.json")))["formulae"]
names = {f["name"] for f in fs}
links = []
try:
    for d in sorted(os.listdir(cellar)):
        p = os.path.join(cellar, d)
        if d not in names and os.path.islink(p):
            links.append(f"{d} -> {os.path.basename(os.readlink(p))}")
except FileNotFoundError:
    pass
note = f"（另有旧名符号链接不计入：{', '.join(links)}）" if links else ""
print(f"snapshot: {len(names)} 个 formula{note} → {run}/brew_info.json")
PY
