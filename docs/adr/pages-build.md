---
title: Pages で使う Hugo の版をブログ側で固定する
status: accepted
---

## 背景

手元の blogdown と Pages の本番・preview が別々に Hugo の版を決めると、同じ記事でも出力が変わりうる。
また、テーマだけのために Sass を使うと、ビルド環境ごとに互換性のある
コンパイラも用意しなければならない。

## 決定

テーマは通常の CSS で管理し、Hugo 標準の処理で配信用 CSS を作る。
Hugo の版は [`.hugo-version`](../../.hugo-version) だけに記録し、
手元の [`.Rprofile`](../../.Rprofile) と Pages の[ビルドスクリプト](../../scripts/build-pages.sh)から読む。

記事 HTML と依存ファイルは手元で生成してコミットし、Pages では R を実行しない。
本番と preview は同じスクリプトを実行し、公式配布物の SHA-256 を展開前に
スクリプト内の値と照合する。
ビルドごとに取得が必要になるが、Pages の既定版や環境別設定には左右されない。
[確認と更新の手順](../../README.md#cloudflare-pages)もブログ側で管理する。
