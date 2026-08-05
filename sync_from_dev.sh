#!/usr/bin/env bash
# 開発リポ(my-company の edu-explainer-kit/dist)から配布リポへ Web ツールを再同期する。
# 使い方: ./sync_from_dev.sh  → git add/commit/push で GitHub Pages に反映。
#
# 正本は「実際に配った最終版スライド(_source/2026_3.pdf / 2026_4.pdf)」から起こした
# 2日目前半_ランダムウォーク / 2日目後半_確率微分方程式 の 2 フォルダ。
# 2026-07-18 版の「ランダムウォークとブラウン運動」「伊藤の公式とブラックショールズ」は
# 講習前の旧版なので、もう配備しない。
#
# rsync --delete を使う理由: 新旧でページ名が変わっており(covariance -> covariance_min /
# scaling_sqrt_dt -> scaling_alpha / bridge_to_ito・variance_additivity は廃止)、
# cp だと配布側に旧ページが孤児として残り、リンクされないまま公開され続ける。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
DIST="/Users/mikiokofune/my-company/.company/media/webツール/数学/edu-explainer-kit/dist"

rsync -a --delete --include='*.html' --exclude='*' \
  "$DIST/2日目前半_ランダムウォーク/" "$ROOT/l1/"
rsync -a --delete --include='*.html' --exclude='*' \
  "$DIST/2日目後半_確率微分方程式/" "$ROOT/l2/"

find "$ROOT/l1" "$ROOT/l2" -name ".DS_Store" -delete 2>/dev/null || true
echo "OK. 内部設計ドキュメント(specs/_design/_BUILD_SPEC)は公開しない。差分:"
( cd "$ROOT" && git status --short )
