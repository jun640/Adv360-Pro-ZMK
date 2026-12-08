#!/bin/bash
# 長尺動画スライド用の画像を、ChatGPTサブスク枠（Codex CLI の image_gen）で一括生成する。
# Mac で実行する（ChatGPTアプリ同梱の codex にログイン済みであること）。APIキー不要。
#   使い方: bash generate_images.sh            … 全部
#           bash generate_images.sh IMG-05     … 1枚だけ作り直し
set -u
cd "$(dirname "$0")"
mkdir -p images
STYLE="$(cat style.txt)"
while IFS=$'\t' read -r id slide prompt; do
  [ -z "$id" ] && continue
  if [ $# -gt 0 ] && [ "$1" != "$id" ]; then continue; fi
  if [ -f "images/$id.png" ] && [ $# -eq 0 ]; then echo "skip $id (already exists)"; continue; fi
  echo "== $id ($slide) =="
  ( cd images && codex exec --skip-git-repo-check --full-auto \
    "画像生成ツール(image_gen)で次の画像を1枚生成し、このフォルダに $id.png という名前で保存してください。文章での返答は不要です。
$prompt
$STYLE" < /dev/null )   # 標準入力を閉じないとハングするので必ず < /dev/null
  [ -f "images/$id.png" ] && echo "ok  $id" || echo "NG  $id（images/ を確認）"
done < image_prompts.tsv
