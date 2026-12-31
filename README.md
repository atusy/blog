[![Netlify Status](https://api.netlify.com/api/v1/badges/5bc59fcc-ee91-48bf-b36e-ba1bf8fba699/deploy-status)](https://app.netlify.com/sites/atusy-blog/deploys)

Atusy's blog

## 記事の更新

初回と [`.hugo-version`](.hugo-version) の変更後は、リポジトリルートで R を起動し直し、
手元にも Pages と同じ版の Hugo を導入する。macOS では `.pkg` に対応した
blogdown（例: 1.23）を使う。

```r
blogdown::install_hugo(version = getOption("blogdown.hugo.version"), extended = FALSE)
```

普段はリポジトリルートで `blogdown::serve_site()` で記事を生成・確認し、`.Rmd` と生成された記事 HTML、
画像などの依存ファイルをまとめて commit・push する。Pages は R を実行せず、
その HTML を使ってサイトをビルドする。`public/` はコミット不要。

## Cloudflare Pages

本番・preview 共通で、リポジトリルートから `bash scripts/build-pages.sh` を実行する。
出力は `public`（`hugo --minify`）。Pages の Linux x86_64 とローカルの
macOS arm64 に対応。公式配布物を毎回取得するためネット接続が必要。
[版をブログ側で固定する理由](docs/adr/pages-build.md)

**切替前に**、本番とビルド対象の preview ブランチに
スクリプトと `.hugo-version` を取り込む。
未対応の過去のコミットは共通コマンドでは再ビルドできない。
Pages 側で古い `HUGO_VERSION` 等を指定している場合は解除する
（コマンド開始前のツール導入にはスクリプトが介入できない）。

**更新時**は `.hugo-version` と `scripts/build-pages.sh` 内の両 OS の SHA-256 をセットで変更する。
[Hugo のリリース](https://github.com/gohugoio/hugo/releases)の `*_checksums.txt` でファイル名と値を照合する。
`bash scripts/test-build-pages.sh` でオフライン試験後（要 Rscript）、クリーンな作業ツリーで
上記ビルドを実行し、`public/index.html` と `public/css/sakura.*.css` を確認する。
