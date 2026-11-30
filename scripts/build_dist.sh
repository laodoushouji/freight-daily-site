#!/bin/bash
# 构建 ESA 部署用 dist 目录（静态站点产物，~370 个文件，避开 ESA 文件数上限）
# 用法: bash scripts/build_dist.sh
# 之后: cd dist && esa commit -d "daily $(date +%F)" -n freight-daily
#       cd dist && esa deploy -n freight-daily --environment production -d "daily $(date +%F)"
set -e
cd "$(dirname "$0")/.."

mkdir -p dist/articles
# 根目录静态文件
for f in index.html about.html archive.html rss.xml sitemap.xml robots.txt; do
  [ -f "$f" ] && cp -f "$f" dist/
done
# ESA 项目配置（assets 指向当前目录）
cat > dist/esa.jsonc <<'EOF'
{
  "name": "freight-daily",
  "assets": {
    "directory": "."
  }
}
EOF
# 资源目录
cp -rf assets dist/ 2>/dev/null || true
# 文章页（只复制 HTML，不复制 JSON）
find articles -name '*.html' -exec cp -f {} dist/articles/ \;

echo "dist 构建完成: $(find dist -type f | wc -l | tr -d ' ') 个文件"
