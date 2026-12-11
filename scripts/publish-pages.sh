#!/usr/bin/env bash
# 把 XHBlogs 构建成纯静态站点并发布到 GitHub Pages 的 gh-pages 分支。
# 用法：
#   bash scripts/publish-pages.sh              # 默认发布到根路径（仓库名 ggcrysatl.github.io）
#   PAGES_BASE_PATH=ggcrystal bash scripts/publish-pages.sh  # 挂到 /ggcrystal/ 子路径时使用
# 注意：PAGES_BASE_PATH 填不带前导斜杠的路径（Windows 的 Git Bash 会改写以 / 开头的值）
set -euo pipefail

BASE_PATH="${PAGES_BASE_PATH-}"
REPO_URL="${PAGES_REPO_URL:-git@github.com:ggcrysatl/ggcrysatl.github.io.git}"
GIT_NAME="${PAGES_GIT_NAME:-ggcrystal}"
GIT_EMAIL="${PAGES_GIT_EMAIL:-1226593019@qq.com}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APIDIR="app/api"
STASH=".static-excluded/api"

cleanup() {
  if [ -d "$STASH" ]; then
    rm -rf "$APIDIR"
    mv "$STASH" "$APIDIR"
    rmdir .static-excluded 2>/dev/null || true
  fi
}
trap cleanup EXIT

# 静态导出无法包含服务端接口，构建期间临时移出 app/api，结束后自动还原
if [ -d "$APIDIR" ]; then
  mkdir -p .static-excluded
  mv "$APIDIR" "$STASH"
  echo "== 已临时移出 app/api（构建结束后自动还原）"
fi

rm -rf out
echo "== 构建静态站点 (basePath=${BASE_PATH:-/})"
STATIC_EXPORT=1 PAGES_BASE_PATH="$BASE_PATH" npx next build

[ -f out/index.html ] || { echo "!! 构建产物缺少 index.html，中止"; exit 1; }
touch out/.nojekyll   # 必须有，否则 GitHub Pages 的 Jekyll 会吞掉 _next 目录
rm -f out/CNAME       # 上游模板自带 CNAME（原作者域名），会抢注自定义域名，必须剔除

echo "== 推送到 gh-pages"
cd out
git init -q -b gh-pages
git add -A
git -c user.name="$GIT_NAME" -c user.email="$GIT_EMAIL" commit -q -m "deploy: $(date '+%Y-%m-%d %H:%M')"
git push -f "$REPO_URL" gh-pages
cd ..
rm -rf out/.git

echo "== 完成。若仓库 Pages 已开启（Settings → Pages → 分支 gh-pages），稍等片刻即可访问"
