# セットアップ詳細とトラブルシュート

## 1. 前提
- Windows 11 + Docker Desktop（WSL2 バックエンドを有効化）
- Docker Desktop の Settings → Resources → File Sharing で `C:\Users\noda_yuki` を共有対象に含めること

## 2. 初回セットアップ手順

### 2.1 Docker Desktop のインストール
1. https://www.docker.com/products/docker-desktop/ からインストーラを取得
2. インストール時に「Use WSL 2 instead of Hyper-V」を有効化
3. インストール後、Docker Desktop を起動して右下が "running" になるまで待機

### 2.2 環境変数ファイル
`.env.example` を `.env` にコピー。デモ用途なので既定パスワードのままで OK。

```powershell
Copy-Item .env.example .env
```

### 2.3 コンテナ起動
```powershell
docker compose up -d
docker compose ps   # 5 サービスが Up になっていることを確認
```

初回は `wordpress` / `mysql` / `wpcli` イメージのプルで 3 〜 10 分かかります。

### 2.4 シード投入
```powershell
docker compose exec wpcli bash /scripts/seed.sh
```

スクリプトは冪等（再実行可能）に書かれており、すでに WordPress がインストール済みの場合は途中ステップをスキップします。

### 2.5 動作確認
| URL | 用途 |
| --- | --- |
| http://localhost:8080 | サイトトップ |
| http://localhost:8080/wp-admin/ | 管理画面（`admin` / `.env` のパスワード） |
| http://localhost:8081 | phpMyAdmin |
| http://localhost:8025 | Mailpit（CF7 のメール確認用） |

## 3. 完全クリーンビルド
DB ボリュームごと削除してまっさらにする手順:
```powershell
docker compose down -v
docker compose up -d
docker compose exec wpcli bash /scripts/seed.sh
```

## 4. トラブルシュート

### 4.1 `wp-admin` で「データベース接続確立エラー」
- `docker compose ps` で `db` サービスが起動しているか確認
- 初回起動時は MySQL の初期化に 30 秒ほどかかるので、少し待ってから再アクセス

### 4.2 テーマファイルを編集しても反映されない
- Docker Desktop の Settings → Resources → File Sharing に `C:\Users\noda_yuki` を追加しているか確認
- ブラウザのキャッシュを無効化してリロード（DevTools の Network タブで Disable cache）

### 4.3 ファイル更新が極端に遅い
Windows ファイルシステム（`C:\Users\...`）への bind mount は WSL2 経由で I/O ペナルティがあります。
推奨対処: プロジェクトを WSL2 ファイルシステム側（例: `\\wsl$\Ubuntu\home\<user>\hp-demo`）に移し、VS Code を Remote-WSL で開く。

### 4.4 CF7 でメールが送信できない
- Mailpit が起動しているか確認 (`docker compose ps mailpit`)
- WP 管理画面 → 設定 → 一般 で管理者メールが設定されているか確認
- メール内容は http://localhost:8025 で確認できます（外部には送信されません）

### 4.5 改行コード起因のエラー
Windows でクローンすると `seed.sh` などに CRLF が混入することがあります。
`.gitattributes` で `eol=lf` を強制していますが、もし `bad interpreter` 等のエラーが出たら:
```powershell
docker compose exec wpcli sed -i 's/\r$//' /scripts/seed.sh
```

### 4.6 プラグインのインストールで permission denied
`docker-compose.yml` で `FS_METHOD='direct'` を指定済みですが、それでも失敗する場合:
```powershell
docker compose exec wordpress chown -R www-data:www-data /var/www/html/wp-content
```

### 4.7 ポートの競合
8080 / 8081 / 8025 / 1025 が他のサービスに使われている場合、`docker-compose.yml` の `ports` セクションでホスト側ポートを変更してください。

## 5. 本番デプロイ時の引き渡し（参考）
本デモは提案承認後にクライアントのサーバーへ移行する想定です。引き渡し手順の概要:
1. WordPress 管理画面で「All-in-One WP Migration」プラグインを使ってエクスポート
2. クライアント側 WordPress に同プラグインをインストールしてインポート
3. テーマファイル `wp-content/themes/hp-demo-theme/` を FTP / SSH でアップロード
4. `WP_HOME` / `WP_SITEURL` を本番ドメインに変更（wp-config.php または DB の `wp_options`）
