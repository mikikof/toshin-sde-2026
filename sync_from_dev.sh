#!/usr/bin/env bash
# 開発リポ(my-company の edu-explainer-kit/dist)から配布リポへ Web ツールを再同期する。
# 使い方: ./sync_from_dev.sh  → git add/commit/push で GitHub Pages に反映。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
DIST="/Users/mikiokofune/my-company/.company/media/webツール/数学/edu-explainer-kit/dist"
cp "$DIST/ランダムウォークとブラウン運動/"*.html "$ROOT/l1/"
cp "$DIST/伊藤の公式とブラックショールズ/"*.html "$ROOT/l2/"
find "$ROOT/l1" "$ROOT/l2" -name ".DS_Store" -delete
echo "OK. 内部設計ドキュメント(_design/_BUILD_SPEC)は公開しない。差分:"
( cd "$ROOT" && git status --short )
