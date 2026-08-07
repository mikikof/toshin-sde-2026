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

# --- シリーズをまたぐリンクの付け替え -------------------------------------
# 開発側のフォルダ名は日本語、公開側は l1 / l2。開発側で正しく動くリンク
#   ../2日目後半_確率微分方程式/index.html
# は、公開側ではそのまま 404 になる。2026-08-07 に先方から指摘を受けた
# （前半一覧の「→ 2日目後半へ」・後半一覧の「前半へ戻る」、加えてページ送りの
#   prev/next も同じ理由で切れていた。計 4 本）。
# 開発側は日本語名のままでよい（ローカルで開いても動く）。公開側だけ付け替える。
python3 - "$ROOT" <<'PY'
import pathlib, re, sys
root = pathlib.Path(sys.argv[1])
SUB = {"2日目前半_ランダムウォーク": "l1", "2日目後半_確率微分方程式": "l2"}
n = 0
for f in sorted(root.glob("l[12]/*.html")):
    s = t = f.read_text(encoding="utf-8")
    for ja, en in SUB.items():
        t = t.replace(f'href="../{ja}/', f'href="../{en}/')
    if t != s:
        f.write_text(t, encoding="utf-8")
        n += t.count('href="../l')
print(f"  シリーズ間リンクを付け替え: {n} 本")
PY

# --- 公開ツリーそのものでリンク切れを検査 ---------------------------------
# 開発側だけを見ていると、フォルダ名の違いで切れるリンクは原理的に見つからない。
python3 - "$ROOT" <<'PY'
import pathlib, re, sys, urllib.parse
root = pathlib.Path(sys.argv[1])
bad = []
for f in sorted(root.rglob("*.html")):
    html = f.read_text(encoding="utf-8")
    for m in re.finditer(r'href="([^"#?:]+\.html)(?:[#?][^"]*)?"', html):
        target = (f.parent / urllib.parse.unquote(m.group(1))).resolve()
        if not target.is_file():
            bad.append(f"    {f.relative_to(root)} -> {m.group(1)}")
if bad:
    print(f"  ★ リンク切れ {len(bad)} 本:")
    print("\n".join(bad))
    sys.exit(1)
print("  リンク切れ 0（公開ツリー実測）")
PY

echo "OK. 内部設計ドキュメント(specs/_design/_BUILD_SPEC)は公開しない。差分:"
( cd "$ROOT" && git status --short )
